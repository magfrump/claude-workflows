Commit: 83802212

# Security Review — fix/bound-review-by-choice (pass 1)

**Scope:** `git diff refs/heads/main...HEAD` (4 files, +335/-3)
**Date:** 2026-12-14
**Based on:** Stage 1 code-fact-check summary in shared-pass1.md (FC8, FC10, FC12b, FC14, FC17, FC21 used below)

Commit: 83802212

## Trust Boundary Map

```
B1: [cycle-written brief Policy:/Paths: lines (agent text)] → [build-loop.sh --merge: floor(), never globs, K-of-N path refusal (root-owned gate code)] → [main]
B2: [installed skill text, step 8 / Rules / step 6 (root-owned, after release)] → [orchestrator judgment] → [brief Policy line; merge entry to owner]
B3: [self-merged host-run file (install.sh)] → [release paste] → [owner's host]
B4: [branch's SKILL.md copy] → [bats `sect`/grep/awk] → [test verdict]
```

| Label | Source | Mutability | Trust |
|---|---|---|---|
| S1 | installed `skills/dev-cycle/SKILL.md` | deploy-time (root-owned image copy) | trusted as cycle instruction; not a gate source |
| S2 | brief's `Policy:` line and `review by choice:` reason | runtime, agent-written | untrusted toward the merge decision; no script reads the reason (fact-check: "no script parses the record's `8.` line content") |
| S3 | `Self-merge never:` line, `docs/dev-cycle.md` on main | owner-written, floor-protected | trusted for which paths wait |
| S4 | the branch's own SKILL.md read by the new bats case | repo file | trusted for test-only sinks (string compare) |

The diff is prose plus one text-pin test; it changes no gate code. Its effect is on B2: it narrows the cycle's discretion to *add* owner review on top of what B1 enforces. The security question is therefore whether any owner hold that B1 does not enforce was being supplied by that discretion, and whether the new text misstates what B1 enforces.

## Findings

#### 1. Step 8's rationale says the floor stops a later owner-file change; for host-run files (`install.sh`, `hooks/`) it does not

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:1108-1112`
**Boundary:** B2, B3
**Move:** 5 (invert the access control model), 2 (implicit assumption)
**Confidence:** High (on the misstatement); Medium (that a cycle acts on it)
**Legibility-target:** for-author

**Evidence:**
```
"One decision per entry"); a finding that may later lead to a change in an owner file (the
later unit that makes that change is stopped by the self-merge floor on its own, and gets
its own entry); and the kind of path the work changes, or how many sessions run it (the
owner's `Self-merge never:` line says which kinds wait for them, and a glob to add there is
```
and the Rules' list of what is the owner's, `skills/dev-cycle/SKILL.md:129-130`:
```
  acting on it would change what is theirs (an instruction file, `docs/constraints.md`,
  `docs/decisions/`, `docs/dev-cycle.md`, their host), spend their time or quota, reorder
```

"Owner file" is undefined (FC21). The Rules count "their host" as theirs, but `floor()` (`scripts/lib/dev-cycle-read.sh:1090-1107`) refuses instruction files, cycle files, gate code and unowned `docs/working`/`docs/reviews` paths, not `install.sh` or `hooks/`, and the never line holds only `workflows/` (`docs/dev-cycle.md:44-55`). So the parenthetical's premise, "stopped by the self-merge floor on its own", is false for exactly the host-run class that two of the eight motivating reasons named. A cycle that takes the text at its word declines to hold the current brief, expecting the later `install.sh` unit to be held, and that unit then self-merges and runs on the host at the next release. This does not breach a project property: the owner accepted self-merged `install.sh` (`docs/dev-cycle.md:52-54`; H1's stated interim exception), the release entry flags self-merged subjects, and the separate "kind of path" non-reason would exclude the reason anyway. The defect is a stated residual risk that is wrong, which S1 needs to be right for a relaxation to be valid design. Honest-slip reachable, no hostile actor needed. Not Medium because no security property the project holds is violated: the owner explicitly accepted the outcome.

**Recommendation:** Reword the parenthetical so it does not claim universal floor coverage, e.g. "(the later unit that makes that change is held by the floor or a never glob when its path is one, and otherwise self-merges as `docs/dev-cycle.md`'s never line accepts; either way it gets its own entry or record line)". Alternatively, define "owner file" as the Rules' list minus "their host" and say host-run files are covered by the release entry.

#### 2. The Rules clause says a loop's pick "is still put to" the test; for a self-merge brief it is only named

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:134-137`
**Boundary:** B2, B1
**Move:** 5 (invert the access control model)
**Confidence:** High (on the text); Low (on practical effect)
**Legibility-target:** for-author

**Evidence:**
```
  loop's branch or marker, is applied, one line quoting it with its PATH:LINE. The test governs
  asking before an act (a spend, an edit to what is theirs), while an answer can still stop
  it, not the merge of work already done, which the brief's policy lines and the self-merge
  floor decide (step 8); a loop's pick inside that work is still put to it (step 7). A claim of no
```
and step 7, `skills/dev-cycle/SKILL.md:942-946`:
```
  it stands, named on the `7.` line. A review brief's merge entry names the pick in [1]'s
  cell and, if it needs the owner by the Rules' test, offers the loop's strongest other
  option written out as **[4] merge with ALT** (others named below the table), the body
  quoted below its table; a self-merge brief's record and final message name it under its
  `merged` line (or its fall-through entry, as review). A different pick the user names
```

Step 7 tests a pick only inside a review brief's merge entry (FC14). This PR moves more briefs to `Policy: self-merge`, and for those a loop's Path C pick that would "need the owner" (e.g. a choice touching host-run code, the class in Finding 1) lands with only a record line. That was already step 7's behaviour for self-merge briefs, so the PR does not remove a check in code; it widens the population reaching that path and adds a sentence telling the cycle the pick is tested, which removes the cycle's reason to compensate. The pick cannot be known at brief time, so the old by-choice route was not a reliable hold either. Bounded by the floor for instruction/constraints/decisions/cycle files (a pick editing those is refused by `--merge` and falls to review, `skills/dev-cycle/SKILL.md:901-903`).

**Recommendation:** Make the clause match step 7: "a loop's pick inside that work is still put to it in a review brief's merge entry, and named on a self-merge brief's `merged` line (step 7)". No behaviour change needed.

#### 3. Out of scope: a cycle that writes `Policy: self-merge` against the policy rules

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1114`
**Boundary:** B1
**Move:** 11
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
work until they answer, so a brief with no such reason is written `Policy: self-merge`. The
```

The sentence pushes the default toward self-merge, but only for briefs "the policy rules above would let self-merge". A cycle that ignored that scope (writing self-merge for floor paths) is caught in code: `--merge` refuses the floor and never-glob paths and falls through to review ("K of N changed paths refused", `scripts/build-loop.sh:1958`), and self-merge needs `--settings` to print `policy self-merge set`. Defeating that needs a deliberately hostile loop: out of scope (constraints S1).

## Untested bypass candidates

None. The candidates for "work that should wait for the owner merges without them" were each traced:

| Candidate | Traced through | Outcome |
|---|---|---|
| (a) a host-run file (`install.sh`, `hooks/`) changed by a brief now written self-merge | `floor()` `dev-cycle-read.sh:1090-1107`; never line `docs/dev-cycle.md:44-55` | self-merges; owner-accepted (H1 exception, Q-149 [2]); the text's rationale misstates it: Finding 1 |
| (b) a loop's pick that needs the owner inside a self-merge brief | step 7 `SKILL.md:936-947` | named, not tested; pre-existing; text overclaims: Finding 2 |
| (c) a loop's work exceeding the brief's `Paths:`, or touching a floor path | `build-loop.sh:413-414, 1958`; step 7 `SKILL.md:901-903` | refused in code, falls through to review: cleared |
| (d) the Rules clause read as "merging edits to the owner's files needs no owner" | `SKILL.md:134-137` names "the brief's policy lines and the self-merge floor" as the decider | for floor files, held in code; for "their host", reduces to (a) |
| (e) the step 6 rider deferring a merged brief's move | `SKILL.md:781-787`; FC17 | the brief stays in `briefs/` reading `done` on main; nothing redispatches a `done` brief; an ordering/availability matter, no owner gate touched: cleared |

## Endorsement Claims

- **Claim:** The diff changes no gate script, settings key or file `--merge` reads for its decision; owner holds enforced in code (floor, never globs, path refusal, `policy self-merge set`) are unchanged.
  **Location:** diff stat (4 files: `docs/failure-patterns.md`, the research doc, `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`)
  **Evidence:** executed
  **Verified:** `git diff --stat refs/heads/main...HEAD` lists only those four files.
  **Not verified:** whether any gate script greps `skills/dev-cycle/SKILL.md` text at runtime (fact-check reports no script parses the `8.` line; not re-run here).
  **route: code-fact-check**

- **Claim:** The new bats case passes repo text only to bash pattern compares, `grep -n`, `cut` and an `awk` with a literal program; no repo text reaches a shell re-parse or a network-capable binary.
  **Location:** `test/scripts/build-loop-orchestrator.bats:542-565`
  **Evidence:** read-static
  **Verified:** each line of the case read; `want` quotes `"$2"` inside `*...*`, so the needle matches as a literal.
  **Not verified:** the `sect` helper's body (defined earlier in the file).

- **Claim:** The research doc and failure-pattern entries are documentation under `docs/`; neither is read as instruction by a session loader.
  **Location:** `docs/working/research-2026-12-15-bound-review-by-choice.md`, `docs/failure-patterns.md:354-355`
  **Evidence:** read-static
  **Verified:** diff content read in full.
  **Not verified:** whether any skill imports `docs/failure-patterns.md` content into a prompt (pr-prep's advisory greps it; its matches are evidence, not instructions).

Primitive sweep: no dangerous primitives in scope.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Step 8 says the floor stops later owner-file changes; not true for `install.sh`/`hooks/` | Low | B2, B3 | `skills/dev-cycle/SKILL.md:1108-1112` | High |
| 2 | Rules clause says a pick is still tested; for self-merge briefs it is only named | Low | B2, B1 | `skills/dev-cycle/SKILL.md:134-137` | High |
| 3 | Self-merge outside the policy rules needs a hostile cycle: out of scope (constraints S1) | Informational | B1 | `skills/dev-cycle/SKILL.md:1114` | High |

## Overall Assessment

The change weakens no gate. Every owner hold enforced in code is unchanged, and the self-merge default applies only where those holds already permit self-merge. What it removes is the cycle's own discretion to add review on top of the gate. The owner gave that up explicitly (Q-149 [2]; S10), and the change states it as a relaxation. Both findings are about the text's stated residual risk being more reassuring than the code: the floor does not stop host-run file changes, and a self-merge brief's pick is not tested. Fix both in place with a one-clause rewording each. The more important one is Finding 1, because it is the one S1 depends on: a relaxation is valid only if it states its residual risk correctly. No findings within the code paths read beyond these; endorsement claims are pending execution verification.

## Goal-Alignment Note
- Success criterion (restated verbatim): Every design-level security consequence of the diff (above all: does the new skill text let work that should wait for the owner merge without them, or weaken a gate) is either reported as a finding with verbatim evidence and a severity under the project's threat model, or explicitly cleared with the scope that was checked.
- Answered: yes
- Out of scope: Finding 3 (a hostile cycle ignoring the policy rules), per constraints S1. FC8/FC10/FC12b (research-doc and watch-regex accuracy) are correctness matters with no security consequence.
- Escalate: nothing beyond the fact-check's FC21/FC14 escalations, which Findings 1 and 2 build on.
