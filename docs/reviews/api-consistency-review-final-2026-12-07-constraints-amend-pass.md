# API Consistency Review — branch docs/constraints-amend-pass (final confirming pass)

**Scope:** `git diff main...HEAD` at ce133901; under review `docs/working/research-2026-12-07-constraints-amend-pass.md` (read whole); `docs/reviews/*-2026-12-07-constraints-amend-pass.md` read as the loop's records (context only)
**Date:** 2026-12-07
**Based on:** merged fact-check, k=3, non-Verified findings as given in the dispatch; pass-1 and pass-2 API reviews (`docs/reviews/api-consistency-review-pass{1,2}-2026-12-07-constraints-amend-pass.md`)

## Baseline Conventions

The contracts this doc's consumers read:

1. **Constraints grammar** (`~/.claude/scripts/build-loop.sh --check-constraints`): `H<n>:`/`S<n>:` lines at column 0, a `success:` line under each hard line, fenced lines skipped, no other line starting with an ID.
2. **Owner-question entry grammar** (`~/.claude/CLAUDE.md`, "Running questions document"): a one-line question; `Why it's yours` (omit if obvious) and `Read` bullets; the four-column options table with bold `[n] name`; `Blocks` (omit if nothing), `Interim`, `If the answer differs:`; everything needed to act sits in the entry; every internal reference glossed.
3. **The brief** (`git show e9e38cce:docs/working/briefs/2026-12-07-constraints-amend-pass.md`): one research doc; a column-0 ```diff fence; one evidence line per changed line; the parser output quoted; one decision per owner question, each with the four-column table; no other file changed; the brief's status flipped in the merging change.
4. **Verdict vocabulary**: the 2026-11-11 drift audit's terms (`docs/working/research-2026-11-11-constraint-drift-audit.md:27`).
5. **Review-file naming**: the gate's `ownfile` (`scripts/lib/dev-cycle-read.sh:1049-1054`) counts an added review as the brief's own only as `docs/reviews/STEM.md` or `docs/reviews/NAME-STEM.md`.

Checks run at ce133901:

- Parser: `timeout 60 ~/.claude/scripts/build-loop.sh --check-constraints docs/working/research-2026-12-07-constraints-amend-pass.md` printed `constraints ok 4-hard 10-soft: docs/working/research-2026-12-07-constraints-amend-pass.md (draft)`, exit 0. This matches the quote at `:62`.
- `rg -n '^[-*> ]*[*_]*[HS][0-9]'` on the doc returns 15 lines: the block's fourteen plus the fenced `-S3:`. This matches `:62`.
- Word counts (python3 `split()`): the S3 sentence is 39 words and the option [2] sentence is 10. Both match `:13`, `:177`, `:187` and `:188`.
- `hooks/live-verify-gate.sh:25,242` accepts `Host-tool-tested: no — <reason>`, which supports the C11 rewrite at `:181`.

## Name-Pattern Audit

The diff adds no new public names since pass 2. The only machine-read surface is the S3 line, which keeps its ID. The table re-confirms the names the doc exposes to its consumers.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `S3:` (amended line) | constraint ID | `S3:`…`S11:` | `docs/constraints.md` | Consistent: ID and position kept; parses |
| `**[1] Reuse ranks higher, costs named**` … `**[4] No change**` | option labels | `**[1] <name>**` rows | `~/.claude/CLAUDE.md` grammar; `docs/working/questions.md` | Consistent |
| `- **Read:**`, `- **Interim:**`, `- **If the answer differs:**` | entry field labels | the same labels | `~/.claude/CLAUDE.md`; `docs/working/watching.md:81,91` | Consistent: verbatim |
| "changed the pick" | verdict term | "acted as hard", "label only", "false alarm" | `docs/working/research-2026-11-11-constraint-drift-audit.md:27` | Consistent: declared as new and mapped to the nearest old term (`:66`) |
| `api-consistency-review-pass1-2026-12-07-constraints-amend-pass.md` (and the siblings in this diff) | review file name | `code-fact-check-report-final-2026-12-06-removal-stale-comments.md`, `q093-api-consistency-review-pass2-2026-09-28.md`, `api-consistency-review-2026-12-01-one-decision-pass1.md` | `docs/reviews/` | Consistent enough: see Finding 5 |

## Findings

#### 1. The "promote to hard lines" left-out row cites owner answers that cover only one of its three lines

**Severity:** Minor
**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:122`
**Move:** 3 (consumer contract: a cited source's content)
**Confidence:** High (merged fact-check: Incorrect; Q-281 to Q-284 checked directly)
**Legibility-target:** for-author

Evidence: `:122` "promote the prohibition-shaped clauses of the S1, S2 and S10 lines to hard lines | no outcome changed since the owner kept them (Q-282, Q-283, 2026-11-13)". `docs/working/questions-archive.md:7027` is "### Q-282 · constraint-s8-no-growth-clause" and `:7050` is "### Q-283 · constraint-s10-owner-wait-clause".

Q-282 was about S8, not S1 or S2. Only the S10 clause (Q-283 [1]) has ever gone to the owner. The doc's own `:85` cites the pair correctly ("kept the S10 and S8 clauses"), so `:122` contradicts `:85`. An owner reading the left-out table would believe they had already declined promotion for S1 and S2. The row's other reason, "no outcome changed", is independent and still holds.

**Recommendation:** Rewrite the reason as: "no outcome changed; the owner kept the S10 clause (Q-283 [1], 2026-11-13), and the S1 and S2 clauses have not been asked about. With no outcome changed, there is no new evidence to ask on."

#### 2. "Eight residuals" counts a bullet that says none were found

**Severity:** Minor
**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:167`
**Move:** 3 (consumer contract: a cited source's content)
**Confidence:** High (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:45-55` read directly)
**Legibility-target:** for-author

Evidence: `:167` "states eight residuals that are left, among them filters in the three write calls and relocated submodule work trees". Source `:55`: "Other config families (brief's out-of-scope note): none found that the gate's work-tree calls would run".

The "Residuals" section has eight bullets, and the eighth records that nothing was found, so seven residuals are left. The ce133901 fix took this number from my pass-2 recommendation, so the error is this reviewer's. The line's conclusion ("nothing remains for this doc") is unaffected.

**Recommendation:** Change "eight residuals" to "seven residuals", or to "a list of residuals".

#### 3. Two drift-table verdicts leave out part of what they summarise

**Severity:** Minor
**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:73`, `:77`
**Move:** 3 (consumer contract: a cited source's content)
**Confidence:** Medium (merged fact-check: Mostly accurate on both; sources read)
**Legibility-target:** for-author

Evidence:
- `:73` "[6] would stop every loop commit, which no pick could accept". The source (`docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:122`) says "it would ask for a trailer on all of them or stop them (S1)".
- `:77` "option 4 pruned on the S10 line in two design choices … label only: in the first, option 5 'the loop cannot answer it anyway' (`:44`)". The source's first choice prunes option 4 on S10 alone ("4 makes a finished merge wait on the user when a fail-closed alternative exists (S10)"), and nothing in the row explains why that prune is label only.

At `:73`, the verdict drops the "ask for a trailer" branch, which is a restriction an S1 proportionality reading could weigh. "Stop every loop commit" is the strongest form of the claim, not the source's claim. At `:77`, the label-only verdict for the first choice's option 4 has no supporting reason. Neither gap changes the summary at `:82`, since no pick changed on either. Both are verdicts the owner could rely on when judging that "none had its outcome changed".

**Recommendation:** At `:73`, write "[6] would ask for a trailer on every loop commit or stop them". At `:77`, add one clause on why the first choice's option 4 could not have won, for example that option 1 failed the goal and options 2 and 3 survived. If no such reason exists, mark that half of the row with the evidence it has.

#### 4. Brief status flip still pending

**Severity:** Informational
**Location:** brief `docs/working/briefs/2026-12-07-constraints-amend-pass.md`, last acceptance bullet
**Move:** 3 (brief contract)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence: the brief says "In the change that merges this work, change this brief's status line from open to done." `git diff main...HEAD --name-only` lists no brief file.

This carries over from pass 1 (#6) and pass 2 (#2). It belongs to the merging change, not to this branch's commits.

**Recommendation:** Flip `Status: open` to `done` in the merging change.

#### 5. Review files named NAME-[passN-]STEM rather than the code-review skill's date form

**Severity:** Informational
**Location:** `docs/reviews/*-2026-12-07-constraints-amend-pass.md` (7 files in the diff)
**Move:** 2 (naming against the grain)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Precedent: `NAME-final-STEM.md` / `NAME-passN-STEM.md` used in `docs/reviews/code-fact-check-report-final-2026-12-06-removal-stale-comments.md`, `docs/reviews/q093-api-consistency-review-pass2-2026-09-28.md`, `docs/reviews/code-fact-check-report-q092a-pass2-2026-10-15.md`

Evidence: `scripts/lib/dev-cycle-read.sh:1053` `( "$b" == "$2.md" || "$b" == *"-$2.md" )`. `skills/code-review/SKILL.md:912` gives "`docs/reviews/{critic-name}-review-{date}.md`".

The code-review skill's form, and the stem-then-pass form of the 2026-12-01 siblings (`api-consistency-review-2026-12-01-one-decision-pass1.md`), would end in `-passN.md`. The gate's `ownfile` would not count those files as the brief's own, and the self-merge floor would then refuse them. Putting the pass marker before the stem is the only form the gate accepts, and `docs/reviews/` already holds names with the pass marker before the date. `docs/reviews/` has no single naming convention (q-prefixed, critic-prefixed and date-first names all coexist), and the gate is the one machine consumer of these names. The branch therefore matches the contract that is actually enforced, and I judge it consistent enough. The gap is that the code-review skill's naming line does not mention the gate's constraint, so the next loop has to rediscover it.

**Recommendation:** No change on this branch. Optionally, add a roadmap item to note the `NAME-STEM.md` requirement next to the code-review skill's naming line.

## What Looks Good

- The machine-read contract holds. The whole doc parses `4-hard 10-soft` with exit 0, the quote at `:62` matches the live output, and the fenced `-S3:` line is skipped as claimed.
- The S3 sentence is byte-identical in three places: the block (`:36`), the `+` line (`:51`) and the entry's blockquote (`:179`). Its word counts (39 and 10) are correct everywhere they appear.
- The drafted entry follows the questions grammar field for field: a one-line question with S3 and S8 glossed in place, context, a `Read:` bullet, the four exact column names, bold `[n] name` options, `Interim:`, and `If the answer differs:`. `Blocks` is correctly omitted ("nothing waits on this"), and the `Interim:` line does not open with a Q-ID.
- The C11 rewrite at `:181` is accurate against `hooks/live-verify-gate.sh:25,242`. It names both trailers and the `no — <reason>` escape, so the option no longer overstates the safeguard.
- The brief's scope is kept. Only the research doc and review records change. There is no S1 wording for other authors, and `docs/constraints.md`, the roadmap and the questions files are untouched.
- `:83` and `:154` can both hold for the approval-carries doc. Its S8 tiebreak (`:109`) and its S3 code-location choice (`:127`, "a separate `scripts/lib/` file would split the approval rule across two files (S3)") are different choices.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Left-out row cites Q-282 (an S8 question) as the owner keeping the S1 and S2 clauses; contradicts `:85` | Minor | `research-…:122` | High |
| 2 | "Eight residuals": the eighth bullet says none found, so seven | Minor | `research-…:167` | High |
| 3 | Drift verdicts: [6] "would stop every loop commit" drops the trailer branch; e4977f85's first-choice option 4 has no supporting reason | Minor | `research-…:73`, `:77` | Medium |
| 4 | Brief status flip still pending (belongs to the merging change) | Informational | brief, last acceptance bullet | High |
| 5 | Review-file naming follows the gate's `ownfile` rather than the code-review skill's form; consistent enough | Informational | `docs/reviews/*-2026-12-07-constraints-amend-pass.md` | High |

## Overall Assessment

The branch is consistent with every contract a consumer reads mechanically. The constraints block parses, its ID set is unchanged, the proposed diff sits in a column-0 fence with one evidence line, and the drafted owner entry matches the questions grammar and can be filed as it stands. What remains are three Minor citation-accuracy items in the doc's supporting prose. The most consequential is `:122`, which tells the owner they declined something for S1 and S2 that they were never asked. Each is a one-phrase fix in place, and none changes the proposal, the option table or the parsed block. The review-file naming departs from the code-review skill's suggested form only where the gate's `ownfile` rule requires it, and has precedent in `docs/reviews/`. Consumer impact is low: fixing #1 before the merge is worth one edit, and #2 and #3 could merge as they are.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to /workspace/.worktrees/wt-2026-12-07-constraints-amend-pass/docs/reviews/api-consistency-review-final-2026-12-07-constraints-amend-pass.md, structured per the api-consistency-reviewer skill.
- Answered: yes. I read the whole research doc, ran the parser and the ID rg, checked the entry grammar and the brief, checked each non-Verified fact-check item against its source, and judged the review-file naming.
- Out of scope: the merit of the S3-over-S8 proposal; reader B's tallies at `:140-155` (the doc labels them the reader's own count and does not re-count them, so they are unverifiable and the label is honest).
- Escalate: the brief status flip (#4) for the merging change; the optional skill-text note on `NAME-STEM.md` naming (#5).
- Decisions I made: rated #1 Minor rather than Inconsistent, because the row's main reason ("no outcome changed") stands without the citation; folded the `:73` and `:77` fact-check items into one finding rather than two Informationals.
