# API Consistency Review — branch docs/constraints-amend-pass (loop pass 2)

**Scope:** `git diff 4b3512c0..a630b8fd -- docs/working/research-2026-12-07-constraints-amend-pass.md` (the fix commit for pass 1); rest of the file read as context
**Date:** 2026-12-07
**Based on:** `docs/reviews/code-fact-check-report-pass2-2026-12-07-constraints-amend-pass.md` (k=1: 13 Verified, 1 Mostly accurate, claim 10); pass 1 review `docs/reviews/api-consistency-review-pass1-2026-12-07-constraints-amend-pass.md`

## Baseline Conventions

Unchanged from pass 1. The contracts this doc's consumers read:

1. **Constraints grammar** (`~/.claude/scripts/build-loop.sh --check-constraints`): `H<n>:`/`S<n>:` at column 0, `success:` under each hard line, fences skipped, no other line or cell starting with an ID.
2. **Owner-question entry grammar** (`~/.claude/CLAUDE.md`, "Running questions document"): one-line question, `Why it's yours` (omit if obvious) / `Read` bullets, the four-column options table with bold `[n] name`, then `Blocks` / `Interim` / `If the answer differs:`; everything needed to act must be in the entry; every numbered label glossed.
3. **The brief** (`git show e9e38cce:docs/working/briefs/2026-12-07-constraints-amend-pass.md`) and the verdict vocabulary of the closest sibling, `docs/working/research-2026-11-11-constraint-drift-audit.md:27` (**acted as hard**, **label only**, **unwritten rule decided**, **false alarm**).

Checks run on the fixed file:

- Parser: `timeout 60 ~/.claude/scripts/build-loop.sh --check-constraints docs/working/research-2026-12-07-constraints-amend-pass.md` prints `constraints ok 4-hard 10-soft: docs/working/research-2026-12-07-constraints-amend-pass.md (draft)`, exit 0, matching the quote at `:62`.
- `rg -n '^[-*> ]*[*_]*[HS][0-9]'` still gives 15 lines (block `:22-43` plus the fenced `-S3:` at `:50`), matching `:62`. The new `>` quote at `:179` starts `> Where reuse`, so it does not read as an ID.
- Word counts (python3 `split()`): the S3 sentence is 39 words, the option [2] sentence 10. They match `:13`, `:179` lead-in, `:187` and `:188`.
- The quoted sentence at `:179` is byte-identical to the appended text in the block (`:36`) and the `+` line (`:51`).

## Pass-1 findings: status

| Pass-1 # | Finding | Status | Evidence in the fix |
|---|---|---|---|
| 1 | Option [1] not self-contained; `:108` reason false | Fixed | `:177-179` "Option [1] appends this sentence to the S3 line (39 words): > Where reuse …"; `:187` "Append the sentence above to the S3 line"; `:108` "each option of the S3 question quotes its exact text" |
| 2 | Tally miscount; "same split"; `:201` overcount | Fixed | `:82` "five are label only, two false alarms, and one (f6d555d8) was decided by a rule outside the file"; "the same shape … with different counts"; `:209` "seven of eight here, the eighth an unwritten rule". Checked against the 2026-11-11 audit's "What the six add up to" (one unwritten rule, the rest wording), consistent |
| 3 | "use that audit's words" claimed a new term | Fixed | `:66` "plus one of this pass's own, **changed the pick** (the audit's nearest term was "acted as hard")" |
| 4 | Word counts 45/12 | Fixed | `:13` "(39 words)"; `:187` "39 words"; `:188` "10 words" |
| 5 | Entry-grammar drift (label, Read:, bare C2) | Fixed | `:193` "**If the answer differs:**"; `:183` "- **Read:** …"; `:192` "The reuse build of the git exec-state flag (brief …)", with no bare C2 |
| 6 | Brief Status flip at merge | Deferred to the final change, per the dispatch | Not in this diff |

## Name-Pattern Audit

The fix commit introduces no new public names: no IDs, no section headings, no option labels. It renames one field label back to the grammar's form and adds one verdict gloss.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `**If the answer differs:**` (was `… from [1]:`) | entry field label | `If the answer differs:` | `~/.claude/CLAUDE.md` grammar; `docs/working/questions.md` | Consistent: now verbatim |
| `- **Read:**` bullet | entry field label | `- **Read:**` | `docs/working/watching.md:91` (Q-301), `docs/working/watching.md:81` | Consistent |
| "changed the pick" (now marked as this pass's own) | verdict term | "acted as hard", "label only", "false alarm" | `docs/working/research-2026-11-11-constraint-drift-audit.md:27` | Consistent: a new term, declared as new and mapped to the nearest old one |
| "watch Q-301" | cross-reference | `### Q-301 · test-confinement-fallback-reachable`, `**Needs:** trigger` | `docs/working/watching.md:85-86` | Consistent: the reference matches the entry's kind, and `:198` glosses it |

## Findings

#### 1. Filter-driver residuals parenthetical reads as the whole list

**Severity:** Minor
**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:167`
**Move:** 3 (consumer contract: a cited source's content)
**Confidence:** High (fact-check pass 2, claim 10; residuals read directly)
**Legibility-target:** for-author

Evidence: `:167` "its research doc (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md`, "Residuals") states what is left (filters in the three write calls, relocated submodule work trees)."

The cited "Residuals" section (`research-2026-12-03-gate-pin-filter-drivers.md:45-55`) lists eight items. Besides those two, it lists global lfs config ("for the cycle, … it may deserve its own brief"), the enumeration window, cost, failing or hanging filters, false refusal and other config families. "States what is left (X, Y)" reads as a complete list, so a reader who acts on this line without opening the source misses the global-lfs residual. That residual is also gate work under the H1 line. The line's conclusion ("nothing remains for this doc") still holds for all eight.

**Recommendation:** Write "states what is left (eight residuals, among them filters in the three write calls and relocated submodule work trees)", or drop the parenthetical and keep the section pointer.

#### 2. Brief status flip still pending

**Severity:** Informational
**Location:** brief `docs/working/briefs/2026-12-07-constraints-amend-pass.md`, last acceptance bullet
**Move:** 3 (brief contract)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence: brief: "In the change that merges this work, change this brief's status line from open to done." The fix commit touches only the research doc and review files.

This carries over pass 1's finding 6. The dispatch says the final change does it, so it is not a defect of this commit.

**Recommendation:** Flip `Status: open` to `done` in the merging change.

## What Looks Good

- Option [1] now stands alone once filed. The exact sentence sits in the entry as a blockquote, with its word count, and the cell points to "the sentence above". The `:108` justification for skipping a `constraints-ratify` entry is now true for all four options ([3] quotes its removed fragment, [4] needs no text).
- The new security paragraph (`:181`) glosses "hard constraint H1" in place. It matches the H1 line's own interim exception (`:22`, "a self-merged `install.sh` reaches the host at the next release"). It also keeps the `Live-verified:` obligation, so the option does not read as waiving a coding rule.
- The entry now follows the grammar's order: question, `Read:`, table, `Interim:`, `If the answer differs:`. The table keeps the four exact column names and bold `[n] name` options. `Why it's yours` is omitted, which the grammar allows when the reason is obvious, and the body covers it ("Ratifying means you commit `docs/constraints.md` yourself").
- Q-278 is updated consistently in both places, `:132` and `:198`: rewritten as fyi Q-300 and watch Q-301, which matches `docs/working/watching.md:85` (`**Needs:** trigger`).
- The e4977f85 row (`:77`) now separates the two design choices and records where the roadmap record merges them, so the summary at `:82` matches its table.
- No change touched the copy-ready block or the diff fence. The machine-read contract is unchanged and still parses.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Filter-driver "Residuals" parenthetical names 2 of 8 as if complete | Minor | `research-…:167` | High |
| 2 | Brief status flip open→done still pending (deferred to final change) | Informational | brief, last acceptance bullet | High |

## Overall Assessment

The fix commit closes pass-1 findings 1-5 in place. It introduces no new names and no parser regression: the whole doc still parses `4-hard 10-soft`, and the new blockquote and lines do not read as IDs. The drafted owner entry now matches the questions grammar field for field and can be filed as it stands. One Minor item remains, in a line the fix rewrote: the filter-driver parenthetical understates the source's residuals list. It is a one-phrase text fix and does not affect any consumer-facing decision. The brief's status flip stays with the merging change.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to /workspace/.worktrees/wt-2026-12-07-constraints-amend-pass/docs/reviews/api-consistency-review-pass2-2026-12-07-constraints-amend-pass.md, structured per the api-consistency-reviewer skill.
- Answered: yes. Ran the parser and the ID rg, checked every pass-1 finding against the fix, checked the entry grammar and the brief.
- Out of scope: the merit of the S3-over-S8 proposal; re-verifying fact-check claims beyond claim 10.
- Escalate: brief status flip (Finding 2) for the merging change.
- Decisions I made: rated the filter-driver parenthetical Minor (conclusion unaffected) rather than Informational, because it sits in owner-facing text the fix just rewrote.
