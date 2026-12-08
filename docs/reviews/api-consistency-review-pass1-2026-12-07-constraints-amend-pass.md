# API Consistency Review — branch docs/constraints-amend-pass (loop pass 1)

**Scope:** `git diff main...HEAD` (one new file, `docs/working/research-2026-12-07-constraints-amend-pass.md`, 208 lines, commit 4b3512c0)
**Date:** 2026-12-07
**Based on:** `docs/reviews/code-fact-check-report-2026-12-07-docs-constraints-amend-pass.md` (k=1)

## Baseline Conventions

The "public surface" of a docs-only unit is the set of contracts its consumers read:

1. **Constraints grammar** (`~/.claude/scripts/build-loop.sh --check-constraints` / `--settings`): `H<n>:`/`S<n>:` at column 0, `success:` directly under each hard line, fenced blocks skipped, and no line, list item or table cell outside the block that starts with an ID (`skills/constraints-builder/references/working-doc-template.md`).
2. **constraints-builder working-doc shape** (same template): a header with Mode / Read / Parsed / Citations / Cost, a copy-ready block, then Findings, Calls, Left out, Notes for the skill. The brief (`git show e9e38cce:docs/working/briefs/2026-12-07-constraints-amend-pass.md`) overrides the path (a research doc) and requires a column-0 ```diff fence, one evidence line per changed line, the quoted parser output, and each owner call as a table (option, what it means, cost to the owner, if it's wrong).
3. **Owner-question entry grammar** (`~/.claude/CLAUDE.md`, "Running questions document"): `### Q-NNN · slug`, `**Needs:**` line, a one-line question, `Why it's yours` / `Read` bullets, the four-column options table with bold `[n] name` options, then `Blocks` / `Interim` / `If the answer differs:`. "Everything needed to act on it must already be in the entry"; every numbered label is glossed. Existing filed entries use the label `If the answer differs` verbatim (`docs/working/questions.md`, 3 occurrences; no `If the answer differs from` anywhere).
4. **Earlier amend docs**: `docs/working/constraints-draft-2026-10-19.md` (template shape) and `docs/working/research-2026-11-11-constraint-drift-audit.md` (the closest sibling: a research doc in amend mode with a ```diff fence and per-call owner tables "for the cycle to file"). The 2026-11-11 audit fixes the verdict vocabulary at its line 27: **acted as hard**, **label only**, **unwritten rule decided**, **false alarm**.

Checks run: the copy-ready block (doc lines 20-43) differs from `docs/constraints.md` only in the S3 line (`diff` of the two; the other difference is the file's missing final newline). The installed parser on the whole doc prints `constraints ok 4-hard 10-soft: docs/working/research-2026-12-07-constraints-amend-pass.md (draft)`, exit 0, matching the doc's quote. `rg -n '^[-*> ]*[*_]*[HS][0-9]'` gives 15 lines (the block's 14 plus the fenced `-S3:`), matching the doc's line 62.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `docs/working/research-2026-12-07-constraints-amend-pass.md` | doc path | `research-2026-11-11-constraint-drift-audit.md`, `constraints-draft-2026-10-19.md` | `docs/working/research-*.md`, `docs/working/constraints-draft-*.md` | Consistent — the path the brief names; the template's `constraints-draft-` path is set aside on purpose and the doc's own "Notes for the skill" (line 203) records the gap |
| S3 line, appended sentence | constraint text (no new ID) | S3, S8 at e9e38cce | `docs/constraints.md` | Consistent — ID kept, no new ID, refers to the other line as "the S8 line" mid-sentence per the template |
| Verdict "changed the pick" | verdict term | "acted as hard", "label only", "false alarm" | `docs/working/research-2026-11-11-constraint-drift-audit.md:27` | Inconsistent — see Finding 3 |
| Section "## For the dev cycle" | section heading | "## Questions for the owner (one per flagged line, for the cycle to file)", "## Calls for the author" | `docs/working/research-2026-11-11-constraint-drift-audit.md:107`, `references/working-doc-template.md` | Consistent — the heading the brief's acceptance criterion 3 names |
| Option labels `[1] Reuse ranks higher, costs named` … `[4] No change`, "(tentative pick)" | entry option names | `[1] Keep soft, unchanged (recommended)` | `docs/working/research-2026-11-11-constraint-drift-audit.md:115-147` | Consistent — bold `[n] name`; "tentative pick" rather than "recommended" fits a divergent-design Path C pick |
| `If the answer differs from [1]:` | entry field label | `If the answer differs:` | `~/.claude/CLAUDE.md` grammar; `docs/working/questions.md` | Minor drift — see Finding 5 |

## Findings

#### 1. Option [1] of the owner question is not self-contained, and the doc says it is

**Severity:** Inconsistent
**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:179`, `:108`
**Move:** 3 (trace the consumer contract)
**Confidence:** High
**Legibility-target:** for-author

Evidence: `:179` "| **[1] Reuse ranks higher, costs named** (tentative pick) | Append the sentence in this doc's "Proposed diff" to the S3 line |"; `:108` "the S3 question's options each carry their exact line, so answering it is the ratification".

The consumer of this table is the dev cycle, which files it as its own entry in `docs/working/questions.md`. Once filed, "this doc" points at the questions file, not the research doc, and the global grammar requires that "everything needed to act on it must already be in the entry". Options [2] and [3] quote their exact text; [1], the tentative pick, quotes nothing. Line 108 then uses the claim that every option carries its line to justify skipping a separate `constraints-ratify` entry, a claim that is false for [1].

**Recommendation:** Quote the sentence in the [1] cell (it is 39 words), or name the research doc by path in the cell ("the sentence under 'Proposed diff' in `docs/working/research-2026-12-07-constraints-amend-pass.md`") and fix `:108` to match.

#### 2. Wrong verdict tally in the summary of the drift table

**Severity:** Inconsistent
**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:82`
**Move:** 7 (asymmetry: summary vs table)
**Confidence:** High
**Legibility-target:** for-author

Evidence: `:82` "Of the eight flagged records, none had its outcome changed by a soft line. Six are label only and two false alarms, the same split the 2026-11-11 audit found in six earlier records."

The table (`:70-77`) gives five label only (58efb632, 42e61464, 8a9f9a84, f0726391, e4977f85), two false alarms (7df8055c, 044545c3) and one unwritten rule decided (f6d555d8), as fact-check claim 19 also found. The next sentence handles f6d555d8 separately, so "six" counts it twice. "The same split" as the 2026-11-11 audit is also loose: that audit sorted six records into one unwritten-rule case, four wording-only flags and two false alarms across cases 4-6 (`research-2026-11-11-constraint-drift-audit.md:66-71`), which is not a six/two split. `:201` ("eight of eight here") repeats the same overcount.

**Recommendation:** "Five are label only, two false alarms and one decided by an unwritten rule", and either drop "the same split" or say "the same pattern (no soft line changed an outcome)". Make `:201` read "seven of eight".

#### 3. Verdict vocabulary claims to reuse the 2026-11-11 audit's terms but renames one

**Severity:** Minor
**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:66`, `:78`
**Move:** 2 (naming against the grain)
**Confidence:** High
**Legibility-target:** for-author

Precedent: verdicts **acted as hard**, **label only**, **unwritten rule decided**, **false alarm** used in `docs/working/research-2026-11-11-constraint-drift-audit.md:27`

Evidence: `:66` "Verdicts use that audit's words: **label only** (...), **unwritten rule decided**, **false alarm**, **changed the pick**."

"Changed the pick" is not one of that audit's words. The audit's matching verdict is "acted as hard". A reader comparing the two audits, or a later deep audit tallying across them, sees two outcome-changing categories where there is one. The Q-424 row also differs in kind: a tiebreak between survivors, not a prune, so it may need its own label. That is a reason to say so, not to claim the old vocabulary.

**Recommendation:** Either use "acted as hard" with a note that the Q-424 case is a tiebreak, or keep "changed the pick" and change "use that audit's words" to "use that audit's words, plus **changed the pick** for a tiebreak (not a prune)".

#### 4. Owner-facing word counts are off in the options table and header

**Severity:** Minor
**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:13`, `:179`, `:180`
**Move:** 3 (consumer contract: the "Cost to you" column)
**Confidence:** High (fact-check claim 4)
**Legibility-target:** for-author

Evidence: `:179` "about 45 words in every loop prompt"; `:180` "about 12 words per prompt"; `:13` "adds one sentence (about 45 words)".

The fact-check counts 39 and 10. "Cost to you" is the column the owner compares, and both figures overstate the cost by about 15-20% in the same direction. That leaves the comparison between [1] and [2] intact but gives the owner inaccurate numbers.

**Recommendation:** Use "about 40" and "about 10" (or the exact 39 and 10) in all three places.

#### 5. Drafted entry departs from the questions grammar in small ways

**Severity:** Minor
**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:175`, `:184-185`
**Move:** 2 / 3 (field labels; gloss rule of the entry consumer)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: field label `**If the answer differs:**` and bullets `**Why it's yours:**` / `**Read:**` used in `~/.claude/CLAUDE.md` ("Running questions document") and `docs/working/questions.md`

Evidence: `:185` "**If the answer differs from [1]:**"; `:175` "Evidence: `docs/working/research-2026-12-07-constraints-amend-pass.md`, "Design choice"." (inline prose, not a `Read:` bullet); `:184` "the C2 build loop (brief `docs/working/briefs/2026-12-07-git-exec-state-c2.md`)".

Three small drifts: the label adds "from [1]"; the evidence link is in prose rather than the `Read:` bullet; and "C2" is a bare numbered label in the Interim, glossed nowhere in the entry (the body says "reusing `devcontainer-config/cc-exit-scan.sh`" but never calls it C2). `questions.sh check` does not enforce these labels, and the cycle may reshape the entry when it files it, which is why this is Minor. Still, the brief asks for an entry the cycle can file as it stands.

**Recommendation:** Use `**If the answer differs:**`, move the evidence path to a `- **Read:**` bullet, and write "the C2 build loop (the reuse of `cc-exit-scan.sh` you chose, brief …)".

#### 6. Brief's status-line criterion is not in this diff

**Severity:** Informational
**Location:** brief `docs/working/briefs/2026-12-07-constraints-amend-pass.md` (on main at e9e38cce); acceptance criteria, last bullet
**Move:** 3 (consumer contract: the brief's acceptance criteria)
**Confidence:** Low
**Legibility-target:** for-orchestrator-synthesis

Evidence: brief: "In the change that merges this work, change this brief's status line from open to done." `git diff --stat main...HEAD` touches only the research doc.

If the merge commit is meant to carry the flip, nothing is wrong yet. If the branch is meant to carry it, it is missing. Brief criterion 4 ("no other file changes") pulls the other way.

**Recommendation:** Make sure the merge step flips `Status: open` to `done`.

## What Looks Good

- The copy-ready block is byte-identical to `docs/constraints.md` except for the one proposed S3 sentence. All IDs are kept, there is no new ID, and the retired S9 is not reused, as the 2026-11-11 audit's gotcha asks.
- The whole doc parses with the installed reader, and the doc quotes the exact output. The ```diff fence is at column 0 with a plain info string, and the reader skips its `-S3:` line, as the doc states and as `rg` confirms (15 ID-like starts).
- Every mid-prose reference uses the template's "the S8 line" form. Table cells (`:144-152`) start with "the H2 line" rather than a bare ID, so no line outside the block reads as an inexact ID.
- The owner table's columns match the global grammar exactly (Option / What it means / Cost to you / If it's wrong), with bold `[n] name` options. It carries Interim and If-the-answer-differs, holds one decision, and keeps S1 wording for other authors out of scope (brief, Q-422 [3]).
- The "Left out" table matches the template's three columns. Its "Findings (not constraints)" section and "Notes for the skill" follow the template's sections and the 2026-11-11 audit's habit.
- The doc records the deliberate departures from the template: the research-doc path and drafting entries for the cycle instead of writing the questions files (`:203`).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Option [1] not self-contained once filed; `:108` claims every option carries its line | Inconsistent | `research-…:179`, `:108` | High |
| 2 | "Six are label only" vs table's five; "same split" loose; `:201` repeats | Inconsistent | `research-…:82`, `:201` | High |
| 3 | "changed the pick" presented as the 11-11 audit's term ("acted as hard") | Minor | `research-…:66`, `:78` | High |
| 4 | Word counts 45/12 vs actual 39/10 in owner cost column | Minor | `research-…:13`, `:179-180` | High |
| 5 | Entry label/gloss drift (`If the answer differs from [1]`, no `Read:` bullet, bare "C2") | Minor | `research-…:175`, `:184-185` | Medium |
| 6 | Brief status flip open→done not in diff | Informational | brief, last acceptance bullet | Low |

## Overall Assessment

The machine-read contracts are sound: the block parses, the diff fence is valid and skipped, and the baseline is preserved except for the one proposed line. The problems are in the human-read contracts. The drafted owner question, the unit's main output for the cycle, has a tentative-pick option that points back at "this doc", and so stops working once the entry is filed. The doc's own reason for skipping a ratify entry rests on that option being self-contained. The summary tally contradicts its table, and one verdict term is presented as inherited when it is new. All are in-place text fixes in one file. None needs a new survey of conventions.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to /workspace/.worktrees/wt-2026-12-07-constraints-amend-pass/docs/reviews/api-consistency-review-2026-12-07-docs-constraints-amend-pass.md, structured per the api-consistency-reviewer skill.
- Answered: yes — all four named contracts checked (parser, working-doc/brief, owner-entry grammar, earlier amend docs).
- Out of scope: the soundness of the S3-over-S8 proposal itself (design merit, not consistency); re-counting reader tallies (fact-check claims 32, 33b).
- Escalate: Finding 6 (brief status flip) belongs to the merge step, not the branch author.
- Decisions I made: treated the drafted question as having to stand alone once filed (the global grammar) rather than as a pointer into the research doc; rated the tally error Inconsistent (it contradicts the doc's own table) rather than Minor.
