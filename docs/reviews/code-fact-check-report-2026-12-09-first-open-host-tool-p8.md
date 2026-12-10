Commit: 6b5d901e

# Code Fact-Check Report

**Repository:** claude-workflows (branch `feat/first-open-host-tool`)
**Scope:** full branch, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'`, commits 5fd11eaa and 6b5d901e, and rubric rows A19, A20, A22, A23, C22, C23. Review-fix loop pass 8, fact-check only by the owner's answer Q-449 [3]. Merged from `code-fact-check-report-2026-12-09-first-open-host-tool-p8-r1.md`, `-p8-r2.md` and `-p8-r3.md` (all `Commit: 6b5d901e`), most severe verdict wins. Only clusters not Verified by every replicate are carried here.
**Checked:** 2026-12-09
**Total claims checked:** 19 (r1), 23 (r2), 27 (r3); 7 merged clusters below are not Verified
**Summary:** 1 incorrect (comment-only), 2 incorrect-or-mostly-accurate records, 3 mostly accurate, 1 unverifiable; the A22 code fix verified by execution in all three replicates
**Commit:** 6b5d901e
**Replication:** k=3

---

## Claim 1: "every file in skills, subagents, commands and workflows, in any case or spelling ... all count"

**Location:** `devcontainer-config/cc-first-open.sh:14-15`
**Type:** Behavioral (comment)
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** The case arms match `.claude` case-sensitively, so an instruction or advisory name (`CLAUDE.md`, `AGENTS.md`, `CLAUDE.local.md`, `.envrc`, `.gitmodules`, `.gitattributes`) under a case-variant tree such as `.Claude/skills/a/` is listed or ignored, not counted. Fails closed whenever the tree holds any other file (a SKILL.md there is counted and refused). Predates 6b5d901e; that commit's "every file" made the clause wrong.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r2+r3: "fix by narrowing the wording, or by routing these paths through the lowercase test the rules arm now uses"

**Evidence:** r2 `run4`, r3 `probe2-out.txt`.

---

## Claim 2: "it reads the checkout (and a linked instruction file's target, for its @ imports)"

**Location:** `devcontainer-config/cc-first-open.sh:8-9`
**Type:** Behavioral (comment)
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** The `.gitattributes`, `.gitmodules` and `.lfsconfig` arms (`:278-281`) also grep a linked target outside the checkout and print matching lines on the screen. Listing only; whether settings load is unaffected.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "rubric C23's 'Fixed' holds only partly for this phrase" · r2: "a security critic may want to see the extra host reads; no critic runs this pass"

**Evidence:** r1 probe (`* -diff` line from an outside target), r2 `run2`.

---

## Claim 3: commit 6b5d901e, "Two launch/narrowed pairs joined"

**Location:** commit 6b5d901e message
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** The diff joins five pairs (two outside the extended case); 404 + 3 - 5 = 402. Immutable.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate
**Replicate annotations:** none

**Evidence:** `git show 6b5d901e -- test/cc-first-open.bats`.

---

## Claim 4: research doc "two of them by running the mutant"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:95`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** All three pass-7 replicates ran it.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=—
**Replicate annotations:** none

**Evidence:** the three `-p7-r*.md` reports.

---

## Claim 5: "the tree arm ... refuses case variants" (commit 6b5d901e A22 bullet; research doc `:96`)

**Location:** `devcontainer-config/cc-first-open.sh:268-269`
**Type:** Behavioral (record)
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Only the leftmost gated segment is tested, so `.Claude/skills/t/.claude/skills/x/.claude/CLAUDE.md` is counted and digested but not refused: the residual class pass 2 already recorded (R3's note). Fails toward acknowledgeable, not toward on.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** single-replicate detection

**Evidence:** r1 probe.

---

## Claim 6: the instruction-file clause "under .claude other than its rules and CLAUDE.md"

**Location:** `devcontainer-config/cc-first-open.sh:18`
**Type:** Behavioral (comment)
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Does not name the new exception: a rules file or CLAUDE.md inside a skill tree is counted.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** single-replicate detection

**Evidence:** `cc-first-open.sh:264-265`.

---

## Claim 7: "probed on Claude Code 2.1.336"

**Location:** `devcontainer-config/cc-first-open.sh:10-12`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Needs a live Claude Code session.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** r1: "case 12 (`FO_TIMEOUT=1`) failed once in four runs under LANG=C.UTF-8 at load 4.2, then passed three reruns; load-sensitive timing case (noted since pass 1)"

**Evidence:** none.

---

## Claims Requiring Attention

- Incorrect, comment-only: Claims 1 and 2 (header wording; both fail closed or affect listing only). Claim 3 is an immutable commit message.
- Mostly accurate: Claims 4, 5, 6.
- Verified by execution in all three replicates: the A22 rules-arm fix (extglob off, `;&` and `continue` under `set -euo pipefail`), both new test assertions fail on 5fd11eaa's tool and pass at HEAD, 25/25 under the locale settings, 800 = 398 + 402, "NOT YET WIRED".

## Escalations

- `cc-first-open.sh:278-281` (r2), addressee security-reviewer: the advisory arms read linked targets outside the checkout. Unrouted: no critic runs by Q-449 [3]; surfaced in the rubric as A25.

## Verdict stability

Clusters carried: 7. Agreed: Claim 7. Disagreed: Claims 1-6 (verdicts above). About 17 further clusters Verified by every replicate that reported them. Agreement about 18 of 24.
