Commit: 6afd43e7
Loop closed at 6afd43e7
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** research/fix-drift-unverified-claim-score. Pass 1: full branch 73dcbd30..f6793415 (`--loop-pass`, k=1 fact-check, delivery self-read). Pass 2, the final confirming pass: full branch 73dcbd30..6afd43e7 (no `--loop-pass`, k=3 opus fact-check, delivery self-read, security, performance, api-consistency, test-strategy, tech-debt-triage) | **Reviewed:** 2026-12-15 | **Status: ✅ clean convergence (review-fix-loop exit condition 1) after pass 2** — 0 red in either pass; every amber fixed (f275f1c1, 9470103c) or acknowledged below

Pass 2's ambers were wording; they were fixed after the pass and the loop exits under exit condition 1 (no Must Fix; every Must Address resolved or acknowledged), so `Loop closed at` names the reviewed HEAD, 6afd43e7, and the fixes after it were checked by the fix-drift lite check below, not by a third full pass.

Fix-drift lite check over pass 2's fixes (6afd43e7..f275f1c1): 0 parsed findings, 3 numbered rows not parsed, all Low unverified claims, each checked by hand: the `ownfile()` rule also accepts a review named exactly for the stem (fixed in 9470103c, which now names the function); the 30 and 130 rows to score are rates.txt's 10-in-10 and 26-in-10 rows per run times 30 and 50 runs (holds); 95ec963b1 adds the `OSError` case and `pending` returns 3 at 73dcbd30 (holds).

Pass 1's fix-drift lite check over its fixes (f6793415..ce9b6914): declined, "diff is 232KB > --max-diff-kb 192; use the full review path" (the TSV column rewrite); the next pass is that full path, over the whole branch.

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
| A6 | The owner question mixed two denominators ("about 5 in 6" against 83/96 and "one in seven") and lacked the questions grammar's heading, `Needs:`, a `Read:` link for R43 and `If the answer differs`. | Documentation | Minor (owner-facing) | api-consistency-reviewer findings 1, 2 | for-author | — | ✅ Fixed (ce9b6914) | Raised from 🟢 because the entry is the one text the owner acts on. One denominator now (84/97, about 6 in 7). Option [2] was missed; see A9. |
| A7 | Commit f6793415's message says "83 of 96 distinct claims hold"; the corrected figure is 84 of 97. | Documentation (commit message) | Incorrect, doc only | pass 2 code-fact-check claim 5 | for-author | — | ✅ Accepted-immutable | A commit message on the branch cannot change without a rewrite, which this loop may not do; ce9b6914 corrected the doc and this row is the record (the override log is off this branch's paths). |
| A8 | "At least 16 weeks … so 16 weeks is a floor" is 15.6 weeks, and the floor is not one-sided: all 7 line-number rows come from the last ~3 weeks (about 6 weeks at that pace) and fuller recording would raise the rate. The replay run counts extrapolate from clustered rows and leave out the cost of scoring. | Documentation / cost estimate | Mostly accurate; Low | pass 2 code-fact-check claim 6; performance findings 1-3; test-strategy G9 | for-author | — | ✅ Fixed (f275f1c1) | "About 16 weeks (15.6)", both biases named, "roughly 6 to 16 weeks, or more under Sonnet"; option [3] re-scores once 30 line-number claims are recorded; the replay paragraph says the rows cluster and that scoring is the larger cost. |
| A9 | Option [2]'s "14 of 15 such claims held" counts rows where the rest of the owner entry counts distinct claims (13 of 14), so rubric A6's "one denominator" was incomplete; "row 77" is not glossed inside the entry. | Documentation (owner-facing) | Mostly accurate; Minor | pass 2 code-fact-check claim 7; api-consistency findings 1, 2; test-strategy G5 | for-author | — | ✅ Fixed (f275f1c1) | "13 of 14 such claims held"; `rates.py` now prints the per-shape distinct rates and uncaught claims (the keep rule's inputs); row 77 is named as a row of `docs/decisions/log.md` and glossed. |
| A10 | "`rates.py` computes every rate, count, share …" overreaches: the 61 runs, the 19 commit-body rows and the 13/9/4 split are hand counts. "Marked "~" in A2" is ambiguous, since A2's Range column also uses "~". | Documentation | Mostly accurate | pass 2 code-fact-check claims 8, 9; tech-debt N1 | for-author | — | ✅ Fixed (f275f1c1) | The Arithmetic bullet and the docstring now say what `rates.py` computes and name the hand counts; "~" names A2's PATH:LINE column. |
| A11 | Grouping H55-r9-1 with H45-r9-2 as one claim is a judgment (it also names H45-r9-5's override-log row). | Data judgment | Mostly accurate | pass 2 code-fact-check claim 10 | for-author | — | ✅ Acknowledged | A comment in `rates.py` now says so; the distinct denominator moves by at most 1 either way and all three rows hold, so no number in the doc's conclusions changes. |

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
| C16 | The harness-feedback side finding was stale: 95ec963b1 (2026-11-26, an ancestor of the dispatch tip) already made `pending` exit 3 on an unreadable file. | pass 2 security finding 1 | Informational | for-author | — | ✅ Fixed (f275f1c1): the Gotchas bullet says it was fixed and the "for the cycle" bullet is gone. |
| C17 | `appendix.py`'s `cell()` escapes only `|`; model text reaches the markdown appendix otherwise raw. | pass 2 security finding 2 | Informational | for-author | — | ✅ Acknowledged: the appendix is rendered in this repo only, and the text came from the replay envelopes already committed. |
| C18 | Self-checks still missing: recorded-shape and `agree` vocabularies, duplicate ids in either TSV, `caught_elsewhere` in the SAME agreement check, and reply lines saying "unverified" that were not read as rows. | pass 2 test-strategy G1-G4, G6, G7; tech-debt N2 | Medium, Low | for-author | — | ✅ Fixed (f275f1c1): all added; mutation probes of a shape typo, an `agree` typo and a duplicate row now exit 1; every output regenerates. |
| C19 | No single regenerate-and-diff runner; the cycle set is a literal not tied to its 7 commits. | pass 2 test-strategy G8, G10 | Medium, Low | for-orchestrator-synthesis | — | ✅ Acknowledged: the doc's appendix gives the four copy-pasteable commands in order; the data is frozen at merge. |
| C20 | Review file names drop the `research-` prefix and put the pass marker before the date to satisfy the self-merge gate's `ownfile()`, so the code-review skill's loop-pass default cannot find this rubric. | pass 2 api-consistency finding 3 | Informational | for-orchestrator-synthesis | — | ✅ Fixed in the doc (f275f1c1, 9470103c: both departures explained). The conflict between `ownfile()` and the canonical rubric name affects every self-merge brief on a type-prefixed branch; it is reported to the cycle in the hand-back, not fixed here (`scripts/lib/` and `skills/` are out of scope). |
| C21 | The run list showed bare invocations of 100644 scripts; R38 in the doc against H55-r5-4 in `rates.txt`; two field names each for the model's severity and the loop's outcome. | pass 2 api-consistency findings 4-6 | Informational | for-author | — | ✅ Fixed (f275f1c1) for the first two: `python3 -I … > out` commands, and `rates.txt` prints "H55-r5-4 (= R38)". The field names are acknowledged: frozen one-off data. |
| C22 | Tech-debt carry items: snapshot constants (`COST`, dates) in `rates.py`; hard-coded replay layout. | pass 2 tech-debt N3-N5 | Low | for-author | — | ✅ Acknowledged: one-off research scripts over a frozen corpus. |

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
| Pass 2: every doc number checked against `rates.txt` and `searches.txt` agrees; the owner question's references (Q-194 [2], row 77's trigger, the pinned test) hold; all outputs regenerate byte for byte in every replicate and critic run. | ✅ Confirmed | executed | pass 2 code-fact-check claims 1-4; performance, api-consistency, test-strategy | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

None.

---

## ⏭️ Skipped Core Critics

None: in both passes all three core critics ran, plus test-strategy and tech-debt-triage (contextual). Pass 2's fact-check was k=3 (r1, r2, r3 all returned; verdict stability 5 of 11 clusters unanimous).

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | research doc `:137-139,177` (cost of more data, option [3]) | FC-29, FC-30, FC-31, perf-1, perf-2 | composed: one root, numbers derived by hand from a mixed share; fixed by computing them in `rates.py` (A3, A4) |
| 2 | research doc `:122,171`; `recorded-verdicts.tsv` R25 | FC-23, TD2, api-1 | composed: free-text "also found by" let the tally drift; fixed by the `caught_elsewhere` column (A2) |
| 3 | research doc `:139-140,191` (pass 2: weeks, replay runs, option [3]) | FC2-6, perf2-1, perf2-2, perf2-3, TS-G9 | composed: one root, point estimates stated without their spread; fixed by giving ranges and naming the biases (A8) |
| 4 | research doc `:190`; `rates.py` output (pass 2: option [2]) | FC2-7, api2-1, TS-G5 | composed: the keep rule's inputs were not printed, so the entry quoted a row count; fixed by printing per-shape distinct rates (A9) |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
