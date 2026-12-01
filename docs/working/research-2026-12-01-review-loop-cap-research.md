# Research: why review-fix loops end at the cap, and what to change

- **Date**: 2026-12-01
- **Brief**: `docs/working/briefs/2026-12-01-review-loop-cap-research.md` (read at 639ad062)
- **Branch**: `docs/review-loop-cap-research`
- **Task status**: complete. Research only: this doc is the whole output; it changes no code, test, skill, workflow, instruction file or roadmap line.
- **Commands run**: `git`, `rg` and file reads. Some pipelines also used read-only text tools (`sed -n`, `cut`, `wc`, `head`, `tail`) to trim output; nothing was written except this doc.

## Short answer

The loops end at the cap because each review pass finds real faults in the lines the previous pass's fixes wrote, and in the loop's own records. They do not end there because of a spurious finding that resets a clean count.

- Over the eleven re-review passes of the five loops, 97 red or amber findings were raised:
  - 56 sat in lines a fix commit of the same loop wrote. Four of those were older defects that a fix rewrote and left in place.
  - 20 sat in the loop's own records: the rubric, the research doc, override-log rows and commit messages.
  - 19 were in code or docs older than the loop.
  - 2 are unclear.
- None of the 97 was later judged wrong.
- In all five loops one finding came back after two or more fixes, the pattern the review-fix workflow calls a stuck loop:
  - the report-fixtures loop: three firings;
  - the questions loop: three;
  - the egress loop: three;
  - the code-review-every-pass unit: four;
  - the board loop: chains of three and two.
- Each of these fixes had restated or narrowed something without removing the cause.

The cap does its job: it stops a loop that will keep finding faults in its own fixes, and the record names the unread commit. One case shows how much an unread last fix holds. The code-review-every-pass unit's unread fix commit (ce8a908b) was read later by a fourth pass, which found three ambers in it and no red.

The recommendation is to keep the cap and the status quo for the unread last commit, and to change two things at the source:

1. **Fix discipline.** A fix writes the fewest lines that close its finding. A comment it adds points to the rule's owner instead of restating the rule. A record cites code by path and name, not by line number.
2. **Tiering of record findings.** A finding about the loop's own records or a commit message is tiered Consider, unless it misstates a finding's status or what a fix did.

There is no owner question. Details and the brief-sized unit are in "For the dev cycle".

## Sources, and the commit each was read at

- Decision 031 (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md`), decision-log row 63 (`docs/decisions/log.md`), `workflows/review-fix-loop.md`, `workflows/pr-prep.md` step 3, `skills/code-review/SKILL.md` (fact-check replication and the loop-pass range), and `docs/constraints.md`: all read at 639ad062, the default branch's commit at dispatch.
- The five loops:

| Loop (what it reviewed) | Branch | Read at | Rubric | Research doc |
|---|---|---|---|---|
| Board (four board units already on main) | `fix/board-review-fix-loop`, merged e28999d5 | 639ad062 | `docs/reviews/code-review-rubric-2026-11-26-fix-board-review-fix-loop.md` | `docs/working/research-2026-11-26-board-review-fix-loop.md` |
| Report fixtures (the test helpers of merge 58efb632) | `fix/report-fixtures-review-fix-loop`, merged c15072c9 | 639ad062 | `docs/reviews/code-review-rubric-2026-11-26-report-fixtures-review-fix-loop.md` | `docs/working/research-2026-11-26-report-fixtures-review-fix-loop.md` |
| Android egress profile (comments in an egress profile and two guides) | `fix/egress-android-review-fix-loop`, unmerged | 637a84e2 | `docs/reviews/code-review-rubric-2026-11-26-fix-egress-android-review-fix-loop.md` | `docs/working/research-2026-11-26-egress-android-review-fix-loop.md` |
| Questions script, feedback script and write guard (three merges) | `fix/questions-feedback-guard-review-fix-loop`, unmerged | d396a36f | `docs/reviews/code-review-rubric-2026-11-26-questions-feedback-guard-review-fix-loop.md` | `docs/working/research-2026-11-26-questions-feedback-guard-review-fix-loop.md` |
| Code review on every pass (a new feature, not a re-review) | `feat/code-review-every-pass`, unmerged | 657d6aa4 (the rubric is unchanged since 71c91903; 657d6aa4 adds only a plan for a fifth pass to the research doc) | `docs/reviews/code-review-rubric-2026-11-26-feat-code-review-every-pass.md` | `docs/working/research-2026-11-26-code-review-every-pass.md` |

The first four loops are re-review loops: the owner's answer to Q-384 (the archived entry that restored the review policy) asked for full review-fix loops on changes that had merged after a single reviewer's pass. The fifth is a feature branch whose rubric is committed, so the brief includes it.

How each finding was placed:
- Five research agents, one per loop, read each rubric and research doc in full.
- They placed each red and amber row against the fix commits' diffs (`git show`) and `git blame` at the commit the pass reviewed.
- Where a row gave no line, they used the row's own text ("New with the fix", "as A9 left it").
- Their reports came back as messages. This doc carries what they found.

## The table: every review pass of every loop

Meaning of the columns:
- **Fact-check runs**: the number of fact-check agents on the pass.
- **F**: in lines a fix commit of this loop wrote.
- **L**: in the loop's own records (rubric, research doc, override-log rows) or commit messages.
- **P**: in code or docs older than the loop.
- **U**: unclear.
- **Mixed**: the line was rewritten by a fix, but the defect in it is byte-identical to the code before the loop. These are counted under F and named.
- **Spurious**: a red or amber row later declined as wrong.
- **Tokens**: agent tokens as the loop recorded them. The session that ran the loop is counted by none of them.

| Loop | Pass | Kind | Fact-check runs | Red | Amber | F / L / P / U | Spurious | Tokens |
|---|---|---|---|---|---|---|---|---|
| Board | carried | Standalone pass from 2026-11-25, before the loop | 3 | R1-R4 | A1-A12 | all P | none | 1,267,118 (not in the loop's total) |
| Board | 1 | Two loop passes (P1, P2) on a snapshot of main | 1 + 1 | 0 | 13 new (A13-A25) | all P (no fix yet) | none | 1,946,356 (931,711 + 1,014,645) |
| Board | 2 | Final confirming pass, full scope | 3, plus 1 on routed claims | 3 (R5-R7) | 12 (A26-A37) | 8 / 1 / 5 / 1 | none | 1,798,939 |
| Board | 3 | Loop pass over pass 2's fixes | 1 | 1 (R8) | 8 (A38-A45) | 6 / 2 / 1 / 0 | none | 981,825 |
| Fixtures | 1 | Loop pass, the unit as merged | 1 | 0 | 13 (A1-A13) | all P (no fix yet) | none | 787,904 |
| Fixtures | 2 | Loop pass over pass 1's fixes, stopped at first red (no critics) | 1 | 2 (R1, R2) | 6 (A14-A19) | 8 (2 mixed: R1, R2) / 0 / 0 / 0 | none | 179,915 |
| Fixtures | 3 | Final confirming pass | 3, plus 1 on submitted claims | 1 (R3) | 7 (A20-A26) | 7 (2 mixed: R3, A26) / 0 / 1 / 0 | none | 1,282,751 |
| Egress | 1 | Loop pass, the two units as merged | 1 | 0 | 7 (A1-A7) | all P (no fix yet) | none | 395,765 |
| Egress | 2 | Loop pass over pass 1's fixes | 1 | 0 | 4 (A8-A11) | 2 / 1 / 1 / 0 | none | 407,220 |
| Egress | 3 | Final confirming pass | 3, plus 1 on routed claims | 0 | 9 (A12-A20) | 2 / 3 / 4 / 0 | none | 1,176,613 |
| Questions | 1 | Loop pass, three areas, one fact-check each | 3 (1 per area) | 3 (R1-R3) | 32 (A1-A32) | all P (no fix yet) | none | 1,617,963 |
| Questions | 2 | Loop pass over pass 1's fixes, stopped at first red (fact-check and security only) | 1 | 2 (R4, R5) | 3 (A33-A35) | 5 / 0 / 0 / 0 | none | 442,674 |
| Questions | 3 | Final confirming pass | 3, plus 1 on submitted claims | 1 (R6) | 16 (A36-A51) | 8 / 4 / 4 / 1 | none | 1,721,367 |
| Every-pass | 1 | Loop pass, whole branch | 1 | 0 | 9 (A1-A9) | all P (no fix yet) | none | about 988k |
| Every-pass | 2 | Loop pass over pass 1's fixes, stopped at first red | 1 | 1 (R1) | 6 (A10-A15) | 4 / 3 / 0 / 0 | none | about 180k |
| Every-pass | 3 | Confirming pass of dispatch 1 | 3, plus 1 on submitted claims | 0 | 6 (A16-A21) | 3 / 1 / 2 / 0 | none | about 1,425k |
| Every-pass | 4 | Confirming pass of dispatch 2, after a merge of main | 3, plus 1 on submitted claims | 0 | 9 (A22-A30) | 3 / 5 / 1 / 0 | none | 1,374,381 |

Loop totals:
- Board: 4,727,120. This leaves out the carried pass's 1,267,118.
- Report fixtures: 2,250,570.
- Egress: 1,979,598.
- Questions: 3,782,004.
- Code review on every pass: about 3.97M over four passes. This is the research agent's sum of the dispatch-1 total (2,593k) and pass 4 (1,374,381).

Where a number could not be read:
- The every-pass loop recorded dispatch 1's passes in thousands only.
- No loop measured its own session's tokens. Each loop says so; a `subagent_tokens` total for the orchestrating session would tell.
- The reviewers' reports are messages, not files. So a row whose rubric cell gives no line was placed by its text. The rows placed this way are fixtures A22-A24, questions A48, and egress A13-A15 (by `git log -S`).

### What the table shows

**1. Most of what a re-review pass finds is in the loop's own writing.**
- The eleven re-review passes (every pass after a loop's first) raised 97 red and amber rows.
- 56 (58%) are F, four of them mixed.
- 20 (21%) are L.
- 19 (20%) are P.
- 2 are U.
- Of the 11 reds, 10 are F (three of them mixed) and one is P (the board's R7).
- Seventeen of the 19 P rows came from confirming passes (counting every-pass pass 4). Those are the full-scope passes with three fact-check runs, and they re-read code already on main. Finding those rows is what the owner asked the re-review loops for (Q-384).

**2. No finding was spurious.** No red or amber row in any loop was declined as wrong. The nearest cases:
- greens whose premises later failed (egress C12, whose caveat a fix then wrote into the profile as fact, which became A12);
- replicate splits that the confirmed rows survived (board R5 and R6, questions R6 and A36).

Decision 031's revisit trigger fired on "2-clean routinely fails to converge (a spurious red keeps resetting the clean counter)". The second half, the named cause, does not hold. The trigger's named remedies are widening the comment-only demotion or adding fact-check runs back. They would not have changed these outcomes: none of the 11 re-review reds is a comment that misinforms only a reader (the class decision 031 demotes), and the final passes already ran three fact-check runs.

**3. Every loop had a stuck-loop chain**, one finding back after two or more fixes. Divergence detection in `workflows/review-fix-loop.md` flagged four of the five. The board loop's chains are recorded only as "a defect in the fixes of the one before" (its research doc, "How the loop ended") and were never flagged.

| Loop | Chain | What each fix did |
|---|---|---|
| Report fixtures | A1, R1, R3 | `graceful_decline` passed reports that decline nothing. Each fix narrowed a wording list; the cause was that the stage before it reads only an exit status. That cause was split off as A20. |
| Questions | R2, R4, R6 | Two readers of one fence grammar disagreed. R6's fix removed the second reader. |
| Egress | A1, C9, C19 | The fronting limit of one profile paragraph. |
| Every-pass | A5, A15, A18, A22 | One sentence of pr-prep step 3a restated the code-review skill's range rule more fully on each fix. The fourth fix replaced the restatement with a pointer. |
| Board | A21, R5, R8 and A29, A39 | The page check, then the collector's own status. |

In each chain the deeper fix came in the last fix slot, the one no pass reads.

**4. The loop's records are themselves a source of findings.**
- Twenty rows are about the rubric, research doc, override-log rows or commit messages. Examples: line numbers that later fixes moved (every-pass A23, questions A49), a placeholder never filled (egress A14), counts in a fix commit's message (board A35, A45; egress A13).
- They were real errors. None of them says the code does something it does not.
- The record grows every pass, so each pass has more of it to read and to find wrong.

**5. The fix-drift check did not catch what the next pass found.**
- The check is the lite model call over each fix batch (the board's first batch was never checked), which since decision 031's 2026-10-25 amendment also fact-checks prose the fix adds.
- Ten runs were followed by a review pass. Each time, that pass found F rows in the checked range that the check had not reported, including prose rows inside the check's own class:
  - egress A8 and A10 after a "FINDINGS: NONE", then A12 and A19 after a run with one unrelated finding;
  - report fixtures A14-A19;
  - every-pass R1 and A13-A15 after a "no findings";
  - questions R4, R5 and A33-A35 after a "FINDINGS: NONE".
- In the fixtures loop the check raised "187 bytes of a PNG file" as an unverified claim, and the loop confirmed it with `wc -c`; the next fact-check marked it only Mostly accurate (A17).
- Decision 031's fourth revisit trigger reads: "if the fix-drift lite-check misses a fix-introduced defect that a full pass then catches — the drift gate is too narrow; widen it or accept the full-pass cost". That trigger has fired again on these loops.

**6. The loops do not end on any clean pass, and the rules disagree on what "clean" needs.**
- `skills/code-review/SKILL.md` Stage 1 says the loop "requires **2 consecutive clean passes** before merge"; Important Reminders pairs k=1 "with the 2-consecutive-clean rule".
- The review-fix workflow's exit condition 1 needs no clean pass at all: no red open and every amber fixed or acknowledged. Every loop that exited cited it, or the cap.
- With a cap of three, two consecutive clean passes means two adjacent passes, and since no pass 1 was clean in any loop, passes 2 and 3. Pass 2 reads pass 1's fixes, and in all five loops pass 2 found rows in them. So 2-clean was out of reach in every loop by its second pass.
- The every-pass unit also shows the counter leaking:
  - Its first dispatch ended its loop at iteration 3 by exit condition 1, with its last fix (ce8a908b) unread.
  - After a merge of main, the second dispatch counted its new pass as "Iteration 1 of 3" of a new run.
  - Nothing on the branch records `escalate`, `split` or `abandon`.
  - A third dispatch has planned a fifth pass.

**7. Size helps but is not the cause.**
- Three loops grew close to the ~800-line limit: board 760, report fixtures 758, questions 787 or 788 (the two records disagree by one).
- The egress unit was about 50 lines of comments, 99 changed lines at its end. It still raised 7, 4 and 9 ambers on its three passes and no clean pass. All its rows were prose.

**8. What the unread last fix holds.**

| Loop | Unread fix commits | Size | Fix-drift result on them |
|---|---|---|---|
| Board | 0a15ed00 | 158 changed lines outside `docs/` | one claim, checked true |
| Report fixtures | 96ea9936, e4299f25 | 149 changed lines | one claim, checked true |
| Egress | 54d2de34 | 59 changed lines outside `docs/` | none |
| Questions | d8af3662, 95ec963b | 294 changed lines | none |
| Every-pass | 71c91903 | about 8 code lines; the rest records | none recorded |

The questions loop also left c1f7eb33's comment change to `scripts/questions.sh` and 181a9872's test change unread; no record says the check read them.

Across the re-review passes above, a pass found a red in the previous pass's fixes in 7 of 11 passes. The one direct observation of an unread last fix is every-pass's ce8a908b: its fourth pass read it and found three ambers (A22, A27, A30) and no red.

## Gotchas

- Failure-pattern grep: FP-197, FP-198, FP-199, FP-200, FP-201 (see Prior failures below)
- The board loop's "final confirming pass" is its second iteration, not its last; its third was a loop pass over the confirming pass's fixes. The egress and questions loops put the confirming pass last. Counting "final pass" by position mixes the two orders, so the table names each pass's kind.
- The every-pass branch moved during this research (71c91903 to 657d6aa4). Its rubric did not change, so the table holds at either tip.

### Prior failures

Grep of `docs/failure-patterns.md` for `review-fix-loop|review-cap|first-fix|the-fix-itself|fix-introduced|final-pass`. Each entry below is a defect a re-review loop found and a first fix only narrowed:

- FP-197: a parser skipped slug-shaped typos, and the first fix only narrowed the shape.
- FP-198: a refused header left the project above it in force, and the first fix covered only one header form.
- FP-199: a line break in a path made a second listing line.
- FP-200: the first guard against overwriting a file hung on a FIFO.
- FP-201: an overloaded exit status.

All five cite the board loop. They are the "fix narrows instead of removing the cause" pattern this research finds in every loop, and the reason a candidate below aims at the fixes, not the reviews.

## Divergent design: what to change

**Goal**: cut the cost a review-fix loop spends after its first pass, and the owner attention each merge entry spends on an unread last fix, without losing recall on behaviour and security defects.

### Diagnosis (problems and constraints)

Problems, from the table:
- **P1**: about 78% of re-review findings are in the loop's own fixes and records (F plus L, 76 of 97).
- **P2**: every loop ends with fix commits no pass read. They are 59 to 294 changed lines, and 7 of 11 re-review passes found a red in the previous fixes.
- **P3**: each loop costs 2.0M to 4.7M agent tokens; a final confirming pass alone costs 1.2M to 1.8M.
- **P4**: the owner reads the unread-commit caveat in every merge entry (Q-389's entry names it as "the risk", and offers a fourth pass at "about 1M+ tokens").
- **P5**: the skill's 2-clean statement and the workflow's exit conditions disagree.

Constraints carried from `docs/constraints.md`:
- **H4** (hard: an LLM judgment is a detector, never an enforcement primitive). It applies to any new check. Success: no new blocking gate keys on a model verdict.
- **S2** (soft: no new mandatory agent dispatch per pass without a measured delta).
- **S3** (soft: one source of truth per rule, never restated). This is the every-pass chain's own cause.
- **S5** (soft: the status quo is a valid outcome).
- **S7** (soft: a cost cut in the review pipeline is recall-neutral or gated on a measured recall check).
- **S8** (soft: small units, one `git revert` undoes).
- **S10** (soft: spend the owner's attention last).

H1 to H3 do not bear on a workflow wording change beyond H3's bats pin for the wording.

Prior pruning grep:
- Grepped the decisions' "Pruned candidates" sections for `cap|clean-pass|3-clean|iteration|fix-drift|lite`. Decision 031 pruned `C=3-clean` ("a third consecutive clean pass buys little over two"), `lite-every-round` ("lite value decays across the loop") and `K=2`.
- Carried forward here: [carried from 031: 3-clean fails cost for routine work] against a higher cap (candidate 4). [carried from 031: lite-every-round] stands; candidate 3a is a narrower light pass, not lite every round.

### Candidates

| # | Candidate | Tokens per loop | Owner attention |
|---|---|---|---|
| 0 | **Status quo**: cap of 3; the record and merge entry name the unread commit and its fix-drift result | as now (2.0M-4.7M) | one caveat per merge entry |
| 1 | **Smaller fix commits (fix discipline)**: a fix writes the fewest lines that close its finding; a comment it adds says what this code does and points to the rule's owner, never restates it (S3); records cite by path and name, not line number | fewer rows to fix in passes 2 and 3; no added agent | as now, with fewer rows behind each caveat |
| 2 | **Record findings tiered Consider**: a finding about the loop's own rubric, research doc, override rows or a commit message is green unless it misstates a finding's status or what a fix did | none added; about a fifth of re-review ambers stop needing a fix | as now |
| 3a | **Widened fix-drift**: the lite check also looks at behaviour in the fix diff | about 15k per fix batch | none added |
| 3b | **One light closing pass over the last fix only**: one fact-check agent and the security critic, `--loop-pass` over the last fix range | about 0.4M (egress pass 2 was 0.41M, questions pass 2 0.44M) | caveat only when the closing pass finds something |
| 4 | **Higher cap for re-review loops** (4 or 5) | about +0.2M to +1.0M per extra loop pass (table: 0.18M short-circuited to 0.98M); more if it is a full-scope pass | one fewer caveat when it converges |
| 5 | **Split earlier**: re-review loops take one merge each, not three | same total, spread over more loops | more merge entries |
| 6 | **Make the documents agree**: the skill points to the workflow's exit conditions instead of stating 2-clean, and the cap's counter carries across dispatches on one branch | none | none |

### Match and prune

Key: ✓ addresses well, ~ partial, ✗ does not, ⚠ makes worse.

| # | P1 own-writing share | P2 unread fix | P3 tokens | P4 owner | S2 | S7 recall | Keep? |
|---|---|---|---|---|---|---|---|
| 0 | ✗ | ~ (named) | ~ | ✗ | ✓ | ✓ | baseline |
| 1 | ✓ (aims at the F rows and chains) | ~ (fewer defects in it) | ✓ | ~ | ✓ | ✓ (finds as many; makes fewer) | yes |
| 2 | ✓ (the L rows) | ✗ | ~ | ~ | ✓ | ~ (still found and listed; only the tier changes, as decision 031's T-on did for comments) | yes, narrowed |
| 3a | ✗ | ✗ (the next pass found unreported rows after all ten runs, prose among them) | ✓ | ✗ | ✓ | ✓ | pruned: no evidence it would catch what it misses now |
| 3b | ~ | ✓ for reds, but its own fixes are again unread | ⚠ +0.4M a loop | ~ | ⚠ new mandatory dispatch | ✓ | pruned under S2 until a measured delta exists |
| 4 | ✗ | ~ (moves the unread fix one pass later) | ⚠ | ~ | ⚠ | ✓ | pruned, carried from 031 |
| 5 | ~ | ✗ | ~ | ⚠ | ✓ | ✓ | pruned: the egress loop was 99 lines and did not converge either |
| 6 | ✗ | ✗ | ✓ | ~ | ✓ | ✓ | yes, as housekeeping inside 1 |

Why 4 is pruned on the evidence, not only on 031's reasoning:
- The every-pass unit's fourth pass found nine ambers, three of them in the third fix commit and five in its records.
- The board's three passes fell from 29 to 15 to 9 rows (red plus amber, counting the carried rows in the first). That is decreasing but not near zero.
- A fourth pass would leave its own fixes unread in the same way.

Why 3b waits:
- It reads exactly what the cap leaves unread, but every re-review pass in the table found something in the fixes before it.
- So a closing pass would almost always produce one more batch of unread fixes. It moves the caveat; it does not remove it.
- Its value is the reds it would catch. The one direct observation (ce8a908b: three ambers, no red) is one case.

### Decision presentation

```
┌─ DECISION: what to change about review-fix loops ending at the cap ──────┐
│ 3 candidates survived step-3 pruning · scored on the step-4 axes         │
└──────────────────────────────────────────────────────────────────────────┘

  legend   ● strong / low   ◐ partial / medium   ○ weak / high   ✗ fails hard constraint

   #    approach                  effort       risk     coverage    key downside
  ───  ───────────────────────  ───────────  ───────  ──────────  ──────────────────────────────
   1+2+6 ★ fix discipline,     ● ~0 tokens  ● low    ● 1/1 hard  ◐ last fix still unread (named)
           record tier, docs
   0     status quo            ● 0          ● low    ● 1/1 hard  ○ 78% of re-review rows self-made
   3b    closing light pass    ○ +0.4M/loop ◐ med    ● 1/1 hard  ○ its own fixes unread (S2)

  Name a # to expand its card.
```

```
╭─ [1+2+6] fix discipline, record tier, docs agree   ★ recommended ───────╮
│ effort    ~0 tokens (prose in two workflow files and two skill files)   │
│ risk      low       coverage  1/1 hard · 6/7 soft (S10 only partial)    │
│ hypothesis  If chosen, the share of re-review red and amber rows in     │
│             lines the loop's own fixes or records wrote falls from 78%  │
│             to under 60% over the next five loops; counter-evidence =   │
│             that share at or above 70% over those loops.                │
│ stress-tests applied                                                    │
│   · invert: "fixes must be thorough" → kept: discipline limits prose a  │
│     fix adds, not the fix; a stuck-loop deeper fix is still allowed     │
│   · boring alternative: status quo → loses on P1, P3 at equal cost      │
│ key downside  the last fix stays unread; the caveat stays (mitig.: a    │
│               revisit trigger adds 3b if an unread fix ships a red)     │
╰─────────────────────────────────────────────────────────────────────────╯
```

```
▶ recommend [1+2+6] fix discipline, record tier, docs agree · confidence 80% · runner-up [0], axis = cost of a rule change vs churn
```

**Decision (Path A).** Adopt 1, 2 and 6 as one unit, and keep the cap and the status quo on the unread last fix. Confidence is about 80%:
- The candidate costs no tokens and one `git revert` undoes it.
- Its gain rests on the F and L rows being driven by how fixes and records are written. The chains and the record rows show that directly.

Why not ask the owner:
- What separates the survivors from the pruned 3b and 4 is tokens and caveats, both of which the owner pays.
- But S2 and S7 already decide them: neither has a measured delta yet.
- The recommended unit spends nothing new of the owner's beyond the merge entry a workflow change always needs.

**Revisit triggers for this decision:**
- If, after the unit lands, an unread last fix commit is later found to hold a red (by a later pass, a post-hoc review or a failure report), add candidate 3b as a closing pass for the loops it would have caught, with the measured red rate as its S2 delta.
- If the F plus L share of re-review rows stays at or above 70% over the next five loops, the discipline did not take. Then re-open 3b, or look for a cause in the review side (the critics' briefs).

## Fact-check of this doc

The brief asks for one run of the `code-fact-check` skill over this doc's claims about the rubrics and commits. One agent ran it over the first draft (commit 93eae25b), reading each source at the commit the Sources table names and redoing the arithmetic. It checked 28 claims:
- 22 Verified: every row of the per-pass table, the totals (97 rows; 56, 20, 19 and 2), the "7 of 11" count, the chains, the fix-drift runs, the sizes and unread commits, decision 031's triggers and pruned candidates, Q-389, and the every-pass counter restart.
- 2 Incorrect, both corrected in this version:
  - The draft said divergence detection flagged every chain; the board loop never flagged its chains.
  - The draft said the fix-drift check "confirmed" the "187 bytes of a PNG file" claim; it raised it as unverified, and the loop confirmed it.
- 4 Mostly accurate, all corrected:
  - pre-existing rows from confirming passes: 17 of 19, not 16;
  - the board's first fix batch had no fix-drift run;
  - the SKILL.md quote appears in Stage 1 only, and Important Reminders words it differently;
  - 2-clean within the cap could also be passes 1 and 2.
- Two notes not changed:
  - The board rubric gives the unread commit 0a15ed00 as "about 110 changed lines". The 158 here counts guides and tests too, from `git show --numstat`.
  - No branch record was grepped for "split", a word too common to search; `escalate` and `abandon` are absent.

## For the dev cycle

**Recommendation.** Keep the cap of three and the status quo on the unread last fix commit: the record and the merge entry name it, with its size and the fix-drift result. Change two things at the source of the churn:

1. **Fix discipline**, a short section in `workflows/review-fix-loop.md`, linked from pr-prep step 3b:
   - a fix writes the fewest lines that close its finding;
   - a comment a fix adds says what this code does and points to the rule's owner, never restating it (S3);
   - a loop record cites code by path and name, not by line number;
   - when divergence detection fires, the deeper fix goes in that iteration, not the last.
2. **Record findings tiered Consider**: a finding about the loop's own rubric, research doc, override-log rows or a commit message is 🟢 unless it misstates a finding's status or what a fix did. This mirrors decision 031's demotion of comment-only findings.

And make the documents agree:
- `skills/code-review/SKILL.md` points to the workflow's exit conditions instead of saying the loop "requires 2 consecutive clean passes".
- The workflow says the cap's counter carries across dispatches on one branch. A new run after merging main continues it, unless the cap gate recorded `escalate` and the owner granted more.

The evidence:
- 76 of the 97 re-review rows were in the loop's own fixes or records.
- None was spurious.
- All five loops had a chain of fixes that narrowed instead of removing a cause.

**The unit, brief-sized.** "Review-fix loop: fix discipline, record-finding tier, and one statement of the exit rule."
- Paths:
  - `workflows/review-fix-loop.md`
  - `workflows/pr-prep.md` (a pointer in step 3b)
  - `skills/code-review/SKILL.md` (the two 2-clean sentences)
  - `skills/code-review/references/rubric.md` (the severity mapping row for record findings)
  - a bats pin under `test/skills/` for the new tier row and the removed 2-clean wording
- About 40 lines.
- None of these is gate code. All but the test are workflow and skill prompt files, which the self-merge floor holds back, so the unit needs an owner merge entry.
- Falsifier: the share of re-review red and amber rows in loop-written lines and records, over the next five loops, against this doc's 78%.

**Owner question**: none. The options that cost the owner more (a closing light pass at about 0.4M tokens a loop, a higher cap at about 0.2M to 1.0M a pass) are pruned under constraints S2 and S7 until a measured delta exists. The revisit trigger above says when that delta exists.

**Other items for the cycle to weigh (not part of the unit):**
- Decision 031's fourth revisit trigger has fired again: after each of the ten fix-drift runs that a review pass followed, that pass found fix-introduced rows the check had not reported, prose of the check's own class among them (egress A8, A10, A12; every-pass A13-A15). The trigger's own remedies are "widen it or accept the full-pass cost". This research found no evidence that widening would catch these. Recording that the trigger fired, and its answer, is the cycle's job in `docs/decisions/`, which this branch may not edit.
- The every-pass unit's third dispatch plans a fifth pass under a counter that restarted after a merge of main, with no cap-gate decision recorded. Under the clarification above, that branch is at its cap.
