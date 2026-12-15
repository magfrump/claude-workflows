Commit: f6793415
Fact-check runs: 1

# Code Review Rubric

**Scope:** research/fix-drift-unverified-claim-score, pass 1: full branch 73dcbd30..f6793415 (`--loop-pass`, k=1 fact-check, delivery self-read) | **Reviewed:** 2026-12-15 | **Status: 🟡 fixes made, re-review pending** — 0 red; amber rows fixed or acknowledged below

Fix-drift lite check over the fixes (f6793415..ce9b6914): declined, "diff is 232KB > --max-diff-kb 192; use the full review path" (the TSV column rewrite); the next pass is that full path, over the whole branch.

The rubric's file name drops the branch's `research-` prefix so that the self-merge gate reads it as this brief's own file (see the research doc's Choices); later passes give their range explicitly.

---

## 🔴 Must Fix

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|

None. The four fact-check Incorrect verdicts are doc numbers only (🟡 under the severity mapping), so the first-red short-circuit did not fire.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The quoted `git log -G` search lists 154 commits, not 160 (research doc `:35`). | Documentation | Incorrect (high), doc only | code-fact-check claim 11 | for-author | — | ✅ Fixed (ce9b6914) | Every search and its count is now recorded in `searches.sh.txt` / `searches.txt`. |
| A2 | "Four wrong claims were found by nothing but this check" is five: R25's prose was written by rubric A4's own fix (db8ec47e) and corrected after the fix-drift check asked; A4 flagged an earlier sentence. The owner question repeated 4. | Documentation | Incorrect (medium), doc only | code-fact-check claim 23; tech-debt TD2; api-consistency finding 1 | for-author | — | ✅ Fixed (ce9b6914) | A `caught_elsewhere` column now holds the rule's input for every wrong row, and `rates.py` prints the count (5 of 13). |
| A3 | "Line numbers are 15 of 104 rows … about 104 more findings" mixes denominators, and the Sonnet 5.5 replay estimate (52 runs, $10) assumes line-number rows Sonnet never produced (0 of 20). | Documentation / cost estimate | Incorrect (high), doc only; Medium | code-fact-check claims 29, 30; performance-reviewer finding 1 | for-author | — | ✅ Fixed (ce9b6914) | 15 of 121 (12.4%), 14 of 105 distinct; Sonnet cannot be priced; Haiku 4.5 about 30 runs / $4, Haiku 5.5 about 50 runs / $0.62, both non-default. All printed by `rates.py`. |
| A4 | "About 12 weeks at 1.3 line-number rows a week" is 0.96 a week and about 16 weeks, and a floor under the new default model; option [3] repeated 12. | Documentation / cost estimate | Incorrect (high), doc only; Low | code-fact-check claim 31; performance-reviewer finding 2 | for-author | — | ✅ Fixed (ce9b6914) | Dates are constants in `rates.py`. |
| A5 | Mostly accurate: 821d26d46 is the last *fix* commit of row 77's change; one SAME group in `rates.py` joined two different sentences (84/97, not 83/96) and the H45-r9-4/R40 pair carried two shapes; 94/103 did not say which strict reading; row 77's trigger was quoted non-verbatim and "a third" is 29%. | Documentation | Mostly accurate | code-fact-check claims 9, 18, 33, 36, 46 | for-author | — | ✅ Fixed (ce9b6914) | Group split ({H45-r9-2, H55-r9-1}; H45-r9-5 alone); H45-r9-4 set to "other" like R40; both strict readings printed (94/103, 104/113); trigger quoted verbatim. `rates.py` now exits if a SAME group disagrees on verdict, extent or shape. |
| A6 | The owner question mixed two denominators ("about 5 in 6" against 83/96 and "one in seven") and lacked the questions grammar's heading, `Needs:`, a `Read:` link for R43 and `If the answer differs`. | Documentation | Minor (owner-facing) | api-consistency-reviewer findings 1, 2 | for-author | — | ✅ Fixed (ce9b6914) | Raised from 🟢 because the entry is the one text the owner acts on. One denominator now (84/97, about 6 in 7). |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The 24 no-finding runs behind "61 distinct runs" are listed in no committed file. | code-fact-check claim 12b | Unverifiable | for-author | — | ✅ Acknowledged: the doc now says so; listing them would mean re-reading every record for a count no conclusion rests on. |
| C2 | The subagent scoring process and the 11 hand re-checks are session history (doc `:54`, commit f6793415's message). | code-fact-check claims 14, 49 | Unverifiable | for-orchestrator-synthesis | override-log rows of 2026-11-25 (`fix/board-answer-paste-on-early-stop`; `feat/dev-cycle-owner-facing-fixes`): Won't-Fix, subagent reports come back as messages | ✅ Acknowledged: same situation as the two overrides; the fact-check re-checked 7 rows itself and they agree. |
| C3 | R33's "948 characters" names no line. | code-fact-check claim 21 | Unverifiable | for-author | — | ✅ Fixed (ce9b6914): the note now says what is missing. |
| C4 | "About half the records keep only 'each checked and holds'" was not computed. | code-fact-check claim 32 | Unverifiable | for-author | — | ✅ Fixed (ce9b6914): replaced with the counted 13 of 65 (9 matched by hand, 4 not at all). |
| C5 | `severity` meant the model's Low/Medium in `replay-rows.json` and minor/material in the scored TSVs. | api-consistency-reviewer finding 3 | Minor | for-author | — | ✅ Fixed (ce9b6914): `wrong_extent`, with the model's value kept as `finding_severity`. |
| C6 | Shape labels in three spellings; "other file's contents" began with the residual shape's name. | api-consistency-reviewer finding 4 | Minor | for-author | — | ✅ Fixed (ce9b6914): the brief's names in all data; one label for the not-recorded rows. |
| C7 | Recorded IDs R01–R65 share the rubric's `R<n>` namespace. | api-consistency-reviewer finding 5 | Minor | for-author | — | ✅ Acknowledged: renaming 65 IDs across six files risks more than it saves; the Method section and appendix A2 now say R-numbers are this doc's and rubric rows are written "rubric R1", and the owner entry glosses R43. |
| C8 | Replay and recorded judgments stored asymmetrically; the doc's file list left out half the pipeline and the run order. | api-consistency-reviewer finding 6; tech-debt TD5 | Minor | for-author | — | ✅ Fixed (ce9b6914) for the file list and order; the dicts stay in `build-replay-table.py`, which now exits unless they cover exactly the wrong rows. |
| C9 | Header follows the sibling research docs, not the RPI template. | api-consistency-reviewer finding 7 | Informational | for-orchestrator-synthesis | — | ✅ Acknowledged: repo-wide gap, not this branch's. |
| C10 | `appendix.md.txt` is a new suffix and was not named in the doc. | api-consistency-reviewer finding 8; tech-debt TD6 | Informational | for-author | — | ✅ Fixed (ce9b6914): named in the appendix's run order; regenerated with the doc's copy. |
| C11 | `range` and `prose_at_B` mix markers ("~", "(inferred)", `..sha`) into git-looking values. | api-consistency-reviewer finding 9 | Informational | for-author | — | ✅ Acknowledged: the doc explains "~"; a one-off table nothing parses. |
| C12 | Option [3] bundles the recording change with a deferral. | api-consistency-reviewer finding 10 | Informational | for-orchestrator-synthesis | — | ✅ Fixed (ce9b6914): a bullet says the recording change needs no answer and could go on the roadmap. |
| C13 | Self-checks: verdict vocabulary, recorded IDs, the cycle set, SAME IDs and agreement, the wrong-row dicts, the extraction against `findings.json`. | test-strategy G2–G7 | medium, low | for-author | — | ✅ Fixed (ce9b6914): all added; every output regenerates (`replay-rows.json` byte-identical). |
| C14 | Doc-against-`rates.txt` consistency check for the hand-copied tables. | test-strategy G9; tech-debt TD4 | low | for-author | — | ✅ Acknowledged: the doc freezes at merge; old values were searched for after this round. |
| C15 | Loop outcome held in two TSVs; hard-coded replay layout in the extractor. | tech-debt TD7, TD8 | Low | for-author | — | ✅ Acknowledged: one-off data; nothing consumes it. |

---

## ↩️ Considered Overrides

- Override log, 2026-11-25, `fix/board-answer-paste-on-early-stop` (Won't-Fix, 🟢): review agents return reports as messages, so the rubric is the record. Applies to C2.
- Override log, 2026-11-25, `feat/dev-cycle-owner-facing-fixes` (Won't-Fix, fact-check Unverifiable): pass tallies from message-only reports cannot be checked. Applies to C2 and to this rubric's own counts.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Headline rates, shape tables, appendix regeneration, the 56-row extraction and the commit search's 80 reproduce. | ✅ Confirmed | executed by the fact-check; every script's output `cmp`-identical in three critics' runs | code-fact-check; performance, test-strategy, tech-debt | for-orchestrator-synthesis |
| The scripts have no subprocess, network, eval or unsafe deserialization, and write to stdout only. | ✅ Confirmed | import and call sweep of all four scripts | security-reviewer | for-orchestrator-synthesis |
| $0.195 per Sonnet 5.5 call matches the replay envelopes (mean 0.1951). | ✅ Confirmed | ten `raw-envelope.json` `total_cost_usd` values | performance-reviewer | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

None.

---

## ⏭️ Skipped Core Critics

None: all three core critics ran, plus test-strategy and tech-debt-triage (contextual).

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | research doc `:137-139,177` (cost of more data, option [3]) | FC-29, FC-30, FC-31, perf-1, perf-2 | composed: one root, numbers derived by hand from a mixed share; fixed by computing them in `rates.py` (A3, A4) |
| 2 | research doc `:122,171`; `recorded-verdicts.tsv` R25 | FC-23, TD2, api-1 | composed: free-text "also found by" let the tally drift; fixed by the `caught_elsewhere` column (A2) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
