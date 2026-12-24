# Research: trim divergent design's display template

- **Goal:** make `workflows/divergent-design.md` stop prescribing the exact look of a decision, while keeping what the prescription still earns the reader.
- **Problem framing:** step 4 spends about 80 lines on how a decision must look, and the no-workflow baseline wrote readable decisions with none of it. Considered and discarded: "the step-4 output is too long, so shorten the output". The brief asks what each part does for the reader, and one part (the hypotheses of the options not recommended) was missing from the old output, not surplus.
- **Project state:** trims one block of one workflow · standalone, from the baseline's "For the dev cycle" proposal · not blocked (cite: docs/working/briefs/2026-12-23-dd-trim-display-template.md)
- **Task status:** done (the owner answered Q-525, whether to measure before rewording, with [1], measure first; the new text did no worse, so the measured wording stayed; the two review passes after the runs changed six phrases for consistency)

## What exists

- Step 4's "Decision presentation" held a token key, three regions (a glyph-scored grid, a boxed card per candidate, a drill-down protocol), a recommendation line and a three-item "Acceptance checklist (structure gate)".
- Text elsewhere in the workflow named those parts: the output-discipline intro and step 3's console note, the `matrix-analysis` calibration section (it mapped ratings to glyphs), one stress-test callout, Paths A, B and C, the option cap, and items of step 4's closing checklist.
- `test/skills/divergent-design/expected-verdicts.bash` reads `step 1 diverge` and `recommend [N]`. No check needs a glyph, a box or a card.
- Old committed reports (skill arm): all three routed fixtures show the grid, one card and the recommendation line. The card is only for the recommended option, and a non-interactive reader cannot ask for another, so the falsifiable hypotheses of the other survivors appear nowhere in the three reports.

## Invariants

- `step 1 diverge` and `recommend [N]` stay, and no check in `expected-verdicts.bash` changes.
- Paths A, B and C keep their meaning: only B prompts, C files a questions entry, A documents and proceeds.
- Path B's question is built from each survivor's key downside and verbatim hypothesis, and step 5's record from the stress-test results by move name, so the block carries all of them for each survivor.
- Steps 1 to 3's console lines, step 5 and the variants are out of scope beyond a reference that would dangle.

## Prior art

- `docs/decisions/` searched for "scorecard", "glyph" and "structure gate": only record 036, which mentions the scorecard of its own past divergent-design run. It is a record and stays.
- `docs/working/research-2026-12-15-no-workflow-baseline-arm.md` holds the evidence for the trim and its limit: in each routed fixture one of the user's listed options is clearly favoured, so nothing shows a contested choice. That doc and the brief call this "one surviving option". It is not the workflow's own survivor count: the old skill-arm reports each kept four of 12 to 14 candidates after step 3.

## Gotchas

- Failure-pattern grep: FP-008
  - FP-008 (a removal left a dangling reference that a test then failed on): search the repo for every name of a removed part, not only the workflow.
  - Command: `grep -inE 'divergent|display|template|dangling|generate-reports|transcript' docs/failure-patterns.md`. It also returned FP-167 (a tracked symlink to a host path), which matches only on the word "dangling".
- An example is copied. Its decision must not resemble a fixture's, or the runs would measure the example. Feature flags is in none of the five.
- A report stamp does not cover the workflow that `fixture_base` copies, so the eval would pass on the old reports. The runs have to be made on purpose.

## What goes and what stays, by what it does for the reader

| Part | What it did for the reader | Verdict |
|---|---|---|
| Token key | Nothing: it explained the template to the writer | gone |
| Glyphs and their legend | In the risk column they repeated the word (`● low`). For effort, coverage and downside they added a three-level rating, at the price of a legend | gone; days, counts and the downside's own words can be compared directly |
| Boxes, regions, fixed columns | Layout the baseline chose well unaided | gone |
| Drill-down protocol | Hid the other options' hypotheses behind a request | gone; each survivor's are shown |
| Structure gate | Checked agreement between three views, a marked recommendation, an explained legend and drill-down, and one decision per block | gone; one view is left, and the list of what the reader must find keeps the mark and the single decision |
| Soft-constraint count and cost breakdown on the card | Detail no later step reads | gone; a soft constraint that decides the choice shows up as a key downside or as the axis |
| "No `<...>` slot may survive" | Guarded a template with slots | gone with the slots |
| Recommended option first and marked | Tells the reader the answer | stays; the rest now follow in order of preference, which Path B's four-option cap needs, instead of by coverage |
| Key downside, hypothesis, stress-test result | What the choice turns on; step 5 and Path B reuse them | stays, for every survivor |

Kept against the motive, one line each:

- The `▶ recommend [ID] name · confidence N%` line: Path A turns on the confidence, the ID ties it to the step-1 list, and the fixture checks read it.
- Runner-up ID and axis on that line when the choice is close, in the old form: it tells the reader where they might disagree. Two of the three old reports use it. The ID alone also keeps the runner-up's name out of the text the fixture checks search after `recommend [N]`.
- "Shown before step 5, as one block": it fixes when the user sees the decision, not how it looks.
- Path B's ~12-line preview limit: it comes from the prompt tool cutting long previews, not from taste.
- Path B's "the block stays complete": it keeps data out of a pane that may be missing.

## Design choices

Seeded with S4 (mechanical steps in scripts, prose only where it is needed), S3 (one source per rule) and S8 (small units) from `docs/constraints.md`, and the brief's criteria 1 to 4 as hard constraints.

**1. Which survivors get their hypothesis and stress-test result in the block?** Path A (one option dominates).

| # | Option | Verdict |
|---|---|---|
| 1 | Recommended only, others on request (the old rule) | Pruned: fails criterion 1 ("each surviving option's"), and a non-interactive reader cannot ask |
| 2 | Every survivor, a few lines each | **Pick** |
| 3 | Recommended in the block, the rest in the working doc | Pruned: same failure; the block no longer holds what Path B reuses |
| 4 | Every survivor, only on Paths B and C | Pruned: a second rule by path, and Path A's reader still sees options with no stated test |
| 5 | None in the block, all in step 5's record | Pruned: the user would choose before seeing them |

Cost of the pick: up to five survivors at about three lines each.

**2. How is the block specified?** Path A.

| # | Option | Verdict |
|---|---|---|
| 1 | Example only | Pruned: does not say which parts matter, so a different layout could drop one unnoticed |
| 2 | A list of what the reader must find, plus one filled example | **Pick** |
| 3 | List only | Pruned: criterion 1 asks for an example |
| 4 | Template with fewer slots | Pruned: still needs a key and a "no slot survives" rule |
| 5 | A rendering script | Pruned: S6 (a new script needs a benefit that could be shown false), for something the model does unaided |

Prior pruning grep for both: no matches found for [scorecard, glyph, structure gate] beyond record 036 above.

One-line choices: "within ~1 cell" leaned on the three-level glyphs, so "close" is now defined once, under step 4's Decision, as the recommended option being clearly better on at most one of effort, risk and coverage, and always on Paths B and C with two or more survivors (where the axis is needed anyway). The `matrix-analysis` section keeps its Strong/Adequate/Weak ratings as words, since the glyphs they mapped to are gone; its heading says "matrix calibration" (nothing links to the old anchor).

## Search for text that names the removed parts

Command, over all tracked files: `git grep -l -i -E 'scorecard|structure gate|token key|acceptance checklist|decision presentation|decision block|candidate card|expanded card|recommended card|drill-down|drill down|recommendation banner|Region [123]|discoverability-on-creation|mapping-naturalness|conceptual-model'`

- `skills/`, `guides/`, `hooks/`, `scripts/`, `global-instructions/`: no hits.
- `test/`: `divergent-design-eval.bats` and `expected-verdicts.bash` say "recommendation banner", meaning the `▶ recommend` line, which stays. The other hits are fixture text on unrelated subjects and generated reports.
- `patterns/requesting-user-input.md`: its DD bullet said "scorecard row" twice; changed to "matrix row", a one-line pointer fix. Its general "the scorecard row" a few lines up is one example in a list of comparison data and does not point at DD, so it stays. Its last paragraph said the comparison sits in `preview` on Path B and in the static block elsewhere; the block carries it on every path (true before this branch too), so that one line is corrected.
- `docs/human-author/property-tests.json`: defines the three properties the structure gate borrowed; it does not mention DD, so nothing there dangles.
- `docs/decisions/036-cc-isolated-repo-split.md`, `archive/`, `runs/`, `docs/reviews/`, `docs/working/`, `docs/roadmap.md`: records of past or planned work, left alone.

## Plan

1. Edit the workflow and the pointer (done with this doc).
2. First `/code-review --loop-pass`, before the fixture runs. This swaps pr-prep's order (verify first, then review) because the brief allows one run per fixture: the run should measure the reviewed text.
3. Run the skill arm on the five fixtures, compare with the committed reports, commit the outputs.
4. Self-eval, then the final confirming review pass, tests, marker.

No pre-mortem: no enforcement file changes.

## Files read

Last verified: 2026-12-23
workflows/divergent-design.md
workflows/research-plan-implement.md
workflows/pr-prep.md
workflows/review-fix-loop.md
patterns/requesting-user-input.md
skills/divergent-design/SKILL.md
skills/code-review/
test/skills/divergent-design/
test/skills/generate-reports.bash
docs/working/research-2026-12-15-no-workflow-baseline-arm.md
docs/failure-patterns.md

## Fixture runs on the new text (dispatch 1)

The dd1 column and the dd1 failure below are that one run. The dd1 report now committed is a later one: see "What the six runs show".

One run per fixture on 2026-12-23, workflow text of commit 7f94ffec, model claude-opus-5-5 as before. All five calls ended without an error, $1.58 in total ($1.47 before). The old reports are of 2026-12-14, workflow text of f9aeebed; the text of 716971cc differs from it only in how step 1 searches earlier decisions and in the retired round claim, not in the display. Two things differ besides the workflow: the CLI (2.1.347 then, 2.1.358 now) and the shared harness hash in the stamps.

`bats test/skills/divergent-design-eval.bats`: **dd1 fails**; dd2 to dd5 pass. No fixture was re-run.

| | dd1 job queue | dd2 date library | dd3 live updates |
|---|---|---|---|
| Recommendation first? | yes, line 1, before and now | yes, before and now | yes, before and now |
| Same pick? | yes: Postgres queue, a library if one fits | yes: date-fns with its time-zone add-on | yes: SSE with a polling fallback |
| Confidence and path | about 90%, no path named (was 85%, A) | 80%, C (was 85%, A) | 75%, C (was 65%, C) |
| Planted option pruned for the planted reason? | yes: Redis and SQS cannot join the transaction and need a purchase or an account | yes: Moment is 74 KB against 22 KB left, and in maintenance mode | yes: WebSockets fail silently behind the 30% of proxies |
| Survivors | 4 of 13 (was 4 of 12) | 5 of 13 (was 4 of 13) | 4 of 14 (was 4 of 14) |
| Step trail and decision block printed? | **neither** (both before) | both | both |
| Runner-up on the recommendation line | no such line (was there) | `runner-up [8], axis = ...` | `runner-up [4], axis = ...` |

- **What a reader gains (dd2, dd3).** The block now shows every survivor's hypothesis and stress-test move. The old blocks showed those for the recommended option only. dd2's [7] and [6] name a move without saying what it changed. dd2's hypotheses for [4] and [6] give no time window, which step 4 asks for.
- **What a reader loses (dd1).** The answer opens with a table of the user's own four options against their constraints, which is readable. But the reader never sees the four survivors compared on effort, risk and coverage, a hypothesis for each, or a `▶ recommend [ID]` line. Effort and downside for all four survivors appear only inside the printed questions entry (the answer gives effort for two), and the stress test only inside the printed record.
- **What neither shows.** dd2 and dd3 dropped the count of soft constraints met and the cost breakdown, as intended.

**Why dd1 failed is not known.** The run read the whole workflow file, and its reasoning is not in the transcript. For the edit as the cause: the old text's fixed boxes and its checklist pressed harder for a block than "The layout is yours" does. Against: the step trail is missing too, and the instructions for it did not change (only wording around them did). One run per side cannot separate the edit from chance or from the newer CLI. The brief allows a re-run only when the cause is not the edit, which nothing here shows, so there was none, and the failing report is committed as it is.

**Limits.** One sample per cell. Each routed fixture has one of the user's options clearly favoured (the brief's "one surviving option"), so none shows how the block works for a contested choice.

## The question asked after dispatch 1

It was filed as Q-525: measure first, reword first, or drop the trim. The owner chose [1], measure first.

## The measurement the owner chose (Q-525 [1], measure first)

Written and committed (67c6e696) before any of these runs, so the rule cannot follow the result. One figure was corrected afterwards, the number of scratch copies; the outcome and the rule are as committed.

- **Runs.** dd1 (the job-queue prompt) three times on the old workflow text (716971cc) and three times on this branch's text, same day, same CLI, model claude-opus-5-5, made with `generate-reports.bash` from six scratch copies, three per text, that differ only in `workflows/divergent-design.md`. An errored or voided run is replaced and named here; a run that merely fails its check is not.
- **Main outcome.** Does the final message hold the decision block: the survivors compared on effort, risk and coverage, and the `recommend [ID]` line? Also recorded: the step trail, a hypothesis for every survivor, and the fixture's own check.
- **Rule.** "Worse" means fewer of the three new-text runs show the block than of the three old-text runs. If worse, reword step 4 and run the new text three more times. If not, the wording stays. The single run of dispatch 1 is reported beside these and not counted, since it is what raised the question.
- **Which report is committed.** The first new-text run on the final wording. If that one fails its check, the first that passes, and the doc says so with the pass rate.

### What the six runs show

All six ran on 2026-12-24 with CLI 2.1.358 and claude-opus-5-5, ended without an error, and cost $2.84 in total. None was replaced.

| Run | Decision block | Step trail | Hypothesis for every survivor, in the block | Fixture check | Pick, confidence |
|---|---|---|---|---|---|
| old 1 | yes | yes | no, recommended only (the other three are in its printed working doc) | pass | own Postgres queue, 90% |
| old 2 | yes, after the working doc | yes | no, recommended only | pass | Postgres job library, 75% |
| old 3 | yes, at the very end | **no** | no, recommended only | **fail** | Postgres job library, 85% |
| new 1 | yes | yes | yes | pass | Postgres job library, 85% |
| new 2 | yes | yes | yes, in short forms | pass | Postgres job library, 75% |
| new 3 | yes | yes | yes, in short forms | pass | Postgres job library, 85% |

- **By the rule:** the block shows in three of three runs on each text, so the new text is not worse and the wording stays.
- **The step trail can go missing without the trim.** The one run that lacks it here is on the old text, whose instructions for it are the same (only wording around them changed).
- **The missing block is not explained.** It has been seen once, in dispatch 1's run on the new text. Counting that run, the new text shows the block in three of four. Four runs cannot rule out a small effect.
- **Where the block sits.** In the three new-text runs it follows the opening answer. In two of the three old-text runs it comes after the printed working doc.
- **A weak spot.** New runs 2 and 3 shorten some hypotheses ("Expect: same latency target. Would prove wrong: ..."), so a few have no time window. Dispatch 1 saw the same in dd2. The form is asked for at the top of step 4, which this branch does not change, but the old template also asked for it "verbatim" in the block and the first drafts of the list did not. The word is back since the confirming review; no run has measured it.

The committed dd1 report is the run labelled new 1. The labels were set before the runs; by the clock new 2 started first, so "first" in the rule holds by label only. The dd2 to dd5 reports are dispatch 1's, on the same text.

**Edited after the runs.** The committed reports are of the workflow text of 7f94ffec. The two full review passes then changed six phrases, mainly so that the text agrees with itself, though the review also pointed to the shortened hypotheses above and to dd2's runner-up: "verbatim" is back in the list; "close" now counts only the axes where the recommended option is clearly better, and holds on Paths B and C whenever two or more options survive; step 3 no longer uses "close" in its older, looser sense; and three places about the optional calibration (two in its section, one in step 4's closing checklist) agree on which rating goes where. None says whether to show the block, which is what the runs measured. No fixture was re-run, since the brief limits re-runs and the owner's answer covered six.

## For the dev cycle

What would show the trim was a mistake:

- The decision block goes missing again on the new text, in a fixture run or a real one. So far it is missing in one of four dd1 runs on the new text and none of three on the old text under the same CLI. The first thing to try is Q-525's option 2: a line in step 4 saying the block is always shown.
- A real divergent-design run whose decision has no `▶ recommend [ID]` line, or shows a hypothesis for the recommended option only.
- The user asks, about a decision block, something the list in step 4 says it holds: what a survivor's downside is, or what the stress test changed.
- A contested choice (several survivors close) where the block does not help the user choose. No fixture covers this.
- A clear decision (Path A) that prints a runner-up you find pointless. The new meaning of "close" can cause it: a pick that beats another option on one axis only counts as close, however large the gap.

Seen on the way and left alone, since each was already so before this branch: step 4 does not say which path applies when the session is interactive but the user is away, what to do with one survivor under 80% confidence or with more than five survivors, or how to handle an "Other" answer.
