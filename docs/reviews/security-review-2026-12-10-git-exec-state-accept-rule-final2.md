Commit: 35f2a398

# Security Review — feat/git-exec-state-accept-rule (final confirming pass 2)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 35f2a398; focus on b1ac2e78's fixes (Status check, heading compared, quoted rule) and how the accept rule decides (scripts/lib/git-exec-state.sh:109-245, scripts/dev-cycle.sh:145-239)
**Date:** 2026-12-10
**Based on:** code-fact-check-report-2026-12-10-git-exec-state-accept-rule-final2.md (Stage 1, k=3); prior rubric code-review-rubric-2026-12-10-feat-git-exec-state-accept-rule.md
**Threat model:** `git show main:docs/constraints.md` S1: gates defend against honest slips by a same-uid loop, not a hostile one; planted text crafted to fool the parser is out of scope.

Probes: /tmp/claude-1000/s/290376037073/scratchpad/2026-12-09-git-exec-state-accept-rule/final2/sec/probe.txt, run under `timeout 300` against throwaway repos in that directory (never /workspace), the worktree's dev-cycle.sh at 35f2a398. No process left running.

## Trust Boundary Map

```
B1: owner text in questions entry Q-NNN (main)       → GES_ENTRY_AWK / Status grep / GES_ADDED_AWK reads_ok → baseline write decision
B2: owner answers files docs/human-author/ (main)    → ges_files / GES_FILE_AWK ges_names + reads_ok          → baseline write decision
B3: git history of the questions files (main)        → ges_filed (git log -G, parent test)                    → "entry as filed" copy
B4: check_answer's reading (dev-cycle-read.sh)       → ges_baseline case table (rows 17-19 pass through)      → baseline write decision
B5: CLI argument Q-NNN                               → dev-cycle.sh regex ^Q-[0-9]+$                          → awk program text, git -G regex
B6: working tree / git config (snapshot)             → GES_PERL hashing, hash compare against entry           → cw-git-exec-state in the common git dir
```

| Label | Source | Mutability | Trust per sink class |
|---|---|---|---|
| S1 | questions entry lines on main | runtime-mutable (agents and owner commit) | UNTRUSTED as an approval signal: only lines that read seen/[1]/keep may count; never reaches exec/eval sinks (awk data only) |
| S2 | answers files on main | runtime-mutable (owner) | UNTRUSTED for the approval decision; data only |
| S3 | questions-file history (commits) | runtime-mutable | trusted for "which commit filed it" only against honest slips (S1 constraint); forged history out of scope |
| S4 | CLI argument ID | request-time | UNTRUSTED for code construction; validated `^Q-[0-9]+$` before use (dev-cycle.sh:146) |
| S5 | snapshot of git exec state | runtime-mutable | UNTRUSTED; hashed values only, compared not executed |
| S6 | GES_* awk/perl programs | code-constant | trusted |

Owner and agent text (S1, S2) decides whether a security baseline is written; the diff's design is an allowlist over added lines plus a Status gate and a check_answer gate. The assumption under review is that each gate reads the same lines check_answer reads, and that every owner objection naming the ID is seen.

## Findings

#### 1. Status gate reads any Needs line in the entry, fenced or not, so an OPEN entry passes via check_answer row 17 (R1 fix partial)

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:224-226` (also `:144`, GES_ADDED_AWK's ANSWERED->OPEN rewrite, same breadth)
**Boundary:** B1, B4
**Move:** 5 (invert the access control model), 11
**Confidence:** High on the mechanism; Medium on reachability by honest slip

The grep matches every `L` record of the entry, so a second `**Needs:** ... **Status:** ANSWERED` line anywhere in the entry satisfies it while the header line (the one check_answer reads) says OPEN. check_answer's row 17 (two answers files reading differently, e.g. one `Q-001: [1]`, another `Q-001: seen`, which reads unrecognized — an ordinary owner pattern) skips before its open test, so nothing else enforces ANSWERED. Executed: P1 (fenced Needs ANSWERED line, `Q-001: seen` added, row 17) -> `baseline written:`; P2 extends Stage 1's finding: the second Needs line need not be fenced — an unfenced one lower in the entry also passes. Control P1b (no row 17) -> `open Q-001` -> refused. Impact is bounded: every added entry line and every answers-file line naming the ID still had to read seen/[1]/keep, so this writes a baseline the owner likely meant to accept, but the documented invariant ("ANSWERED on main", research rule 1, lib :199, the reader comment at dev-cycle-read.sh:1163-1165 calling it "narrower") does not hold.

**Recommendation:** Read the Status from the first unfenced Needs line only — the line check_answer reads (e.g. have GES_ENTRY_AWK emit an `S` record for the first `!f` Needs line and grep that), and restrict GES_ADDED_AWK's rewrite to that same line. Add P1/P2 as bats cases.

#### 2. An answers-file objection whose ID is spelled without the hyphen (`Q001`, `Q 001`) is not read

**Severity:** Medium
**Location:** `scripts/lib/git-exec-state.sh:119-120` (ges_ids / ges_names), `:157`
**Boundary:** B2
**Move:** 11 (enumerate bypasses), 2
**Confidence:** Low (needs an owner who accepted in the entry and then objected in a file with a mistyped ID)

ges_names folds hyphen runs and non-ASCII bytes but requires a separator, so `Q001: [2]` and `Q 001: [2]` name nothing; check_answer reads them as unrecognized too, so no gate sees them. Executed P5: entry ANSWERED with `Q-001: seen`, answers file `Q001: [2]` or `Q 001: [2]` -> `baseline written:`; `Q–001 [2]` (en dash) and `**Q-001** [2]` -> declined, as designed. An owner typo is an honest slip in scope; the rule's own design aim (any line naming the ID declines unless ok) is what is missed. This mirrors check_answer's grammar, so it is consistent with the rest of the reader and close to residual A11.

**Recommendation:** Fold `Q[ \t]*-?[ \t]*NNN` (optional separator) in ges_ids, since a false name only declines (fail closed); or record it beside A11 as an acknowledged residual with a revisit trigger.

#### 3. The close-line suffix strip accepts any text inside the parentheses (out of scope, constraints S1)

**Severity:** Informational
**Location:** `scripts/lib/git-exec-state.sh:117`
**Boundary:** B1
**Move:** 11
**Confidence:** High

`[^)]*` lets `keep (from docs/human-author/answers-[2] revert:9)` and `seen (from docs/human-author/answers-but revert it, x:3)` read ok (P7, P8 executed: `baseline written:`), and the path is not checked against an existing answers-file line for `seen`/`keep` closes (check_answer row 20 checks only `[N] (from`). No honest writer produces this shape; it needs text crafted to look like the cycle's close. out of scope (constraints S1). Tightening to `answers-[^ )]*:[0-9]+\)` would cost nothing if wanted.

**Recommendation:** None required; optional tightening above.

## Untested bypass candidates

- An objection whose text equals a line already present in the filed copy (GES_ADDED_AWK subtracts a multiset of filed lines). P3/P4 tried `No.` and a moved Interim line and both declined (the `Q-001: seen` / order still surfaced a non-ok line), but a filed entry that already holds a bare ok-shaped line plus a filed objection-shaped line was not constructed; needs a filed entry containing the owner's later objection verbatim, which is unlikely by honest slip.
- Entry filed only through a merge commit's own conflict resolution (documented at lib :174: refuses or counts from an older filing). Not probed.
- check_answer rows 18/19 (entry vs file disagreement) combined with a non-header ANSWERED line: per Stage 1 those rows run after the open test, so Finding 1 should not reach them; not executed here.

## Endorsement Claims

- **Claim:** The heading line is compared: a heading edited after filing declines.
  **Location:** `scripts/lib/git-exec-state.sh:132`
  **Evidence:** read-static (and the bats case at test/scripts/git-exec-state.bats:151-152 asserts it)
  **Verified:** GES_ENTRY_AWK emits an `L` record for the heading line, which GES_ADDED_AWK compares like any other line.
  **Not verified:** a heading rename that check_answer still matches while GES_ENTRY_AWK's `inside` test (`id`, `id `, `id\t`) does not.
- **Claim:** The quoted refusal fires on a fenced question heading anywhere in the file, before entry selection.
  **Location:** `scripts/lib/git-exec-state.sh:130,137`
  **Evidence:** read-static; bats :153-158 asserts the refuse at the filing commit
  **Verified:** the `infence` test precedes `fence()` on each line and is file-wide; END reports `quoted` ahead of `dup`/entry output.
  **Not verified:** that ANSWER_AWK's current rule in dev-cycle-read.sh is identical (Stage 1: this copy refuses more).
- **Claim:** The ID reaching awk program text and `git log -G` is constrained to `Q-[0-9]+`.
  **Location:** `scripts/dev-cycle.sh:145-146`, `scripts/lib/git-exec-state.sh:177,194`
  **Evidence:** read-static
  **Verified:** the option parser rejects any other argument before ges_baseline runs; ges_files is called only from ges_baseline.
  **Not verified:** a future caller sourcing the lib and calling ges_files directly.
- **Claim:** A side-branch-only answer does not write a baseline.
  **Location:** `scripts/lib/git-exec-state.sh:209-226`
  **Evidence:** executed (P6: `refuse baseline: Q-001 is not marked ANSWERED`)
  **Verified:** the entry ANSWERED with `seen` on a branch other than main.
  **Not verified:** origin/HEAD naming a branch other than main.

## Primitive sweep

Primitive: program text built from input (awk/perl code)
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/git-exec-state.sh:194` printf into awk `BEGIN { id = "%s" }` | S4 | `^Q-[0-9]+$` at dev-cycle.sh:146 | cleared — validated before use |
| `scripts/lib/git-exec-state.sh:166,229` `awk -v id=` | S4 | -v (data) | cleared |
| `scripts/lib/git-exec-state.sh:66` `perl -e "$GES_PERL"` | S6 | code constant; DATA as argv | cleared |

Primitive: regex built from input
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/git-exec-state.sh:177` `git log -G"^### $GES_ID..."` | S4 | `^Q-[0-9]+$` | cleared |

Primitive: file write
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/lib/git-exec-state.sh:242-243` mktemp + `mv -f` to `$b` | S5 (contents), common git dir path | `! -d "$b"`, temp beside target, rm on failure | cleared — rename replaces a link rather than following it |
| `scripts/lib/git-exec-state.sh:228` `$2/filed`, `$2/cur` | S1, S3 | ges_run's private mktemp -d | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Status gate reads any Needs line; OPEN entry passes via row 17 | Medium | B1, B4 | `scripts/lib/git-exec-state.sh:224-226` | High |
| 2 | `Q001` / `Q 001` objection in an answers file not read | Medium | B2 | `scripts/lib/git-exec-state.sh:119-120` | Low |
| 3 | Close-suffix strip accepts any parenthesised text (out of scope, constraints S1) | Informational | B1 | `scripts/lib/git-exec-state.sh:117` | High |

## Overall Assessment

b1ac2e78's heading and quoted-rule fixes hold within the paths read and tested. The R1 fix does not: the Status grep is broader than check_answer's reading (any Needs line in the entry, fenced or not), so an OPEN entry still reaches `baseline written:` through check_answer's row 17 — a small, in-place fix (read only the first unfenced Needs line, and narrow GES_ADDED_AWK's rewrite to it). Impact is bounded by the added-lines allowlist, which held against every in-scope objection shape tried except a hyphenless ID in an answers file (Finding 2, low confidence, fixable by widening the fold, which only declines more). No architectural problem; no findings within the code paths read beyond these, and endorsement claims marked read-static are pending execution verification.

## Goal-Alignment Note

The goal is a merge-readiness review of feat/git-exec-state-accept-rule at 35f2a398, with this critic checking b1ac2e78's fixes and the accept rule's decisions. The heading and quoted fixes hold; the Status fix is partial (Finding 1, reproduced and widened to unfenced lines), which by itself keeps this pass from being clean. Finding 2 is a new, low-confidence gap in the answers-file reading. Finding 3 is out of scope under constraints S1.
