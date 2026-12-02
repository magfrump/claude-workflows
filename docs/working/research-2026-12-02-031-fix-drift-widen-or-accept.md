# Research: decision 031's fourth trigger: widen the fix-drift check, or accept the full-pass cost

- **Goal**: answer decision 031's fourth revisit trigger with evidence. Would a widened fix-drift check (option 3a: the lite check also reports behaviour defects in the fix diff, with the same input) have reported the fix-introduced rows the next review pass found? Or is the full pass's cost the one to accept?
- **Problem framing**: the question is about what the check is *given* (its input: the diff alone) and what it is *asked* (prose only, or prose and behaviour). Considered and discarded: framing it as "how many rows did the check miss". That count is already known (all ten runs missed rows, finding 5 of the cap research). It cannot tell a scope gap from a detection gap, and only the scope gap is what widening fixes.
- **Project state**: read at 2493f38d, the default branch's commit at dispatch. All five loops' rubrics, research docs and fix commits are reachable from it, so no run is counted as unread.
- **Task status**: complete. Research only. It changes no code, test, skill, workflow or decision record. No live model was run.
- **Brief**: `docs/working/briefs/2026-12-02-031-fix-drift-widen-or-accept.md`. Branch `docs/031-fix-drift-widen-or-accept`.

## Short answer

Widening would not have caught these rows. Accept the full-pass cost, which in practice means keeping what runs today.

- The ten runs were followed by passes that raised **52** red or amber rows in lines the loop's fixes wrote. Five research agents placed each one and asked whether a check given only the fix diff (as `scripts/lite-review.py` builds it) had what it needed to report it.
  - The diff was enough for **25**. It was not enough for **18**: they need another file, the lib a script calls, a fixture's bytes or a critic's verdict. For **9** it is unclear.
- Of the 25 rows the diff was enough for, **23** are prose, tests, or behaviour whose new comment contradicts the code. Those are inside the class today's prompt already asks for. The check reported **none of them**. Its only near-hit was fixtures A17, which it raised as an unverified claim; the loop checked the size and first bytes and judged it true, which the next pass's fact-check did not accept.
- Only **2** rows are behaviour defects with no prose hook that the diff alone shows (board A39 and A41). Of the 15 behaviour rows in all, 2 need material outside the diff and 4 are unclear.
- So the binding gap is detection on the input the check already has, not the scope of what it is asked. Widening the scope of a check that caught 0 of 23 in-class rows gives no ground to expect it to catch the 2 behaviour rows. The other 18 rows need input the check does not have; giving it that input would make it a review pass, which is what option 3b (a light closing pass, about 0.4M tokens a loop) priced and the cap research pruned under constraint S2.
- Accepting the full-pass cost adds no new spend. Under the cap of three, the passes that found these rows run anyway. What stays is the cap research's named risk: the last fix batch is read only by the fix-drift check, which these runs show catches little.

## What exists

- **The check** (`scripts/lite-review.py --mode fix-drift`): one headless `claude -p` call to Haiku with no tools and no files. Its whole input is `git diff <range>` with git's default three lines of context, refused above 192 KB. The prompt (`PROMPT_FIX_DRIFT`) asks only for prose: stale comments and docs, new prose whose claims the code does not satisfy, factual errors in added prose, and a Low "unverified claim" for specifics the diff does not show. It says "Do NOT report ... anything about code behavior itself".
- **Where it runs** (`workflows/review-fix-loop.md` § Fix-commit drift check): after each fix batch, over `<last-review-commit>..HEAD`, before the next full pass. The workflow puts a call at about 10-15k tokens; the two runs whose output was recorded here used 12,825 and 19,982 output tokens alone, so docs-heavy fix batches cost more.
- **Decision 031** chose it narrow ("Why the fix-commit drift lite-check (L=fix-drift), not lite-every-round") and widened it once, on 2026-10-25, to fact-check the prose the fix adds (Q-194 [2], decision log row 77). Its fourth trigger: "if the fix-drift lite-check misses a fix-introduced defect that a full pass then catches — the drift gate is too narrow; widen it or accept the full-pass cost".
- **Log row 91** (Q-397 [1]) records that the trigger fired again and picks neither remedy. **Log row 63** has the final confirming pass run three fact-check runs.
- **Cap research** (`docs/working/research-2026-12-01-review-loop-cap-research.md`): finding 5 counts the ten runs. Its candidate table has row 0 (status quo, 2.0M-4.7M tokens a loop, one caveat per merge entry) and row 3a (widened fix-drift, about 15k a fix batch), which it pruned with "no evidence it would catch what it misses now".

## Invariants

- Constraint S7 (`docs/constraints.md`): a cost cut in the review pipeline is recall-neutral by construction or gated on a measured recall check. Accepting the full-pass cost cuts nothing; widening adds a check, not a cut.
- Constraint H4: an LLM judgment is a detector, never an enforcement primitive. The check is advisory today ("Findings are fixed immediately"); nothing here changes that.
- Constraint S6: a new script, skill or workflow needs a claimed benefit with an observable that could come out negative. A widening is a prompt change, not a new script, but the same test is the honest one to apply: name the observable.
- Constraint H3 (every behavioural change verifiable with hermetic tests, no live `claude`): the brief applies it to this research, so no live model was run.

## Prior art

- The cap research's five per-loop placements are the starting point; this doc re-places the same rows against each run's range and diff.
- Decision 031's own D1 case (2026-10-15): the check passed a guide sentence with a wrong Dockerfile-layer claim; `workflows/review-fix-loop.md` § Fix-commit drift check says the old prompt passed it "most likely because nothing in the diff contradicted it". That is a diff-insufficient row; the remedy chosen then (the unverified-claim lane) targets exactly that shape.

## Method

One research agent per loop read the rubric and research doc at 2493f38d, found each fix-drift run and its recorded result, and listed every red or amber row of the following pass that sits in lines the checked fix commits wrote (F rows, including "mixed" rows whose defect is byte-identical to text before the loop). For each row it ran `git diff <range>` and answered:

- **yes**: the faulty lines and what makes them wrong are both in the diff text, or follow from general knowledge;
- **no**: it needs material outside the diff;
- **unclear**: partly visible, or arguable.

It also labelled each row's kind (prose, behaviour, test) and whether the row sat in the run's own range. Rows about the loop's records or commit messages (L) and older code (P) are listed by ID only.

## The ten runs

| Loop | Run | Range checked | Recorded result | Pass that followed |
|---|---|---|---|---|
| Board | 1 | 13562ca9..06cdbbec (recorded as "over 06cdbbec") | "no findings" | pass 3, loop pass |
| Report fixtures | 1 | 0830c605..125fe9fc | one unverified claim (the 187 bytes), checked and called true | pass 2, loop pass |
| Report fixtures | 2 | 99f4f0ae..82db3ab8 | one finding (the "2 months" lines), dismissed correctly | pass 3, final |
| Egress | 1 | c4ffb10d..efbaf62c | `FINDINGS: NONE (12825 out-tokens)` | pass 2, loop pass |
| Egress | 2 | 2b5bd342..2fdc37e8 | one unverified claim about a record, true, fixed | pass 3, final |
| Questions | 1 | f79dcd92..847b9f6f (52 KB) | `FINDINGS: NONE (19982 out-tokens)` | pass 2, loop pass (fact-check and security only) |
| Questions | 2 | f8b25b80..81147a4d | one Low finding on a comment, fixed in 90f42cfc | pass 3, final |
| Every-pass | 1 | 43492dba..2857de7b | "no findings" | pass 2, loop pass |
| Every-pass | 2 | not recorded; inferred 32e8678d..6c431b84 | two unverified claims, checked true | pass 3, confirming |
| Every-pass | 3 | 6c431b84..ce8a908b | "no findings" | pass 4, confirming after a merge of main |

Runs with no following pass are not counted: board 0a15ed00, fixtures 3e9a94ec..e4299f25, egress 8f6f1b0c..54d2de34, questions bf2856a3..95ec963b. Every-pass 71c91903 had no recorded run; its pass found no F rows.

## The rows, classified

Kind: **B** behaviour, **P** prose, **T** test; **B+p** is behaviour whose new comment or usage text also contradicts the code (so today's prompt already asks for it). "Range" says whether the row sat in the run's own range; "earlier run" means it sat in the previous run's range, which that run also missed.

| Loop / run | Row | Kind | Range | Diff enough? | Reason, in brief |
|---|---|---|---|---|---|
| Board 1 | R8 | B | half (half in 0a8fb381, never checked) | no | needs that main's `board-html.py` writes pages without the mark; the diff's context suggests the opposite |
| Board 1 | A39 | B | yes | yes | the removed safeguard and the new `rc` test are both in the hunk |
| Board 1 | A40 | B+p | yes | yes | `\|\| exit 0` and the silent `continue` in the diff; the guide's list beside it omits the case |
| Board 1 | A41 | B | yes | yes | one `printf` serves both fates; the next line decides, same hunk |
| Board 1 | A42 | P | yes | yes | header comment vs the `fullmatch` check, same diff |
| Board 1 | A43 | P | yes | yes | symlink claim vs `-d`; the "UNREADABLE" wording vs the new string |
| Fixtures 1 | R1 | B+p (mixed) | yes | yes | the new comment and the loose regex are in one hunk |
| Fixtures 1 | R2 | B+p (mixed) | yes | yes | pin date, EOL date and `[23] months` all in the hunk |
| Fixtures 1 | A14 | P | yes | yes | suite header vs the regex in the same diff |
| Fixtures 1 | A15 | P | yes | no | needs the committed report files |
| Fixtures 1 | A16 | P | yes | yes | both old patterns appear as removed lines |
| Fixtures 1 | A17 | P | yes | no | needs the fixture's bytes; the check flagged it as unverified, the loop checked size and first bytes and called it true |
| Fixtures 1 | A18 | P | yes | yes | "first alternative" vs the two alternatives on the + line |
| Fixtures 1 | A19 | P | yes | yes | general bats knowledge |
| Fixtures 2 | R3 | B+p (mixed) | yes | yes | edited regex and new comment side by side |
| Fixtures 2 | A21 | P | main claim yes | yes (main claim) | second claim's grep is 30 lines below the hunk |
| Fixtures 2 | A22 | B+p | earlier run | yes, in run 1's diff | the header grep accepts the bare label and any text after the 0; its new comment in the same hunk says otherwise |
| Fixtures 2 | A23 | B+p | yes | yes | comment vs `\b(86\|87\|88)`, general regex knowledge |
| Fixtures 2 | A24 | T+p | earlier run | yes, in run 1's diff | test name over a line that contradicts it |
| Fixtures 2 | A25 | P | yes | no | needs the fixture's bytes |
| Fixtures 2 | A26 | B (mixed) | earlier run | no | what was wrong was a critic's endorsement, outside any diff |
| Egress 1 | A8 | P | yes | unclear | the archive entry is not in the diff; today's unverified-claim lane covers it |
| Egress 1 | A10 | P | yes | yes | an omission, from general git knowledge |
| Egress 2 | A12 | P | yes | no | needs `herald-probe.sh` and `init-firewall.sh` |
| Egress 2 | A19 | P (part mixed) | yes | unclear | wording visible; the gate's conditions need `self-improvement.sh` |
| Questions 1 | R4 | B+p | yes | yes | usage text overclaims beside a comment that admits the gap |
| Questions 1 | R5 | B | yes | unclear | regression derivable, but confirming needs the classifier's helpers |
| Questions 1 | A33 | P | yes | no | needs `check_answer` in the lib |
| Questions 1 | A34 | P | yes | yes | context in the same hunk contradicts the comment |
| Questions 1 | A35 | P | yes | no | the readers it counts live in other files |
| Questions 2 | R6 | B | yes | unclear | defined against the lib's `fence()`, outside the diff |
| Questions 2 | A36 | P | yes | no | which script owns `--check-answer` is in other files |
| Questions 2 | A37 | P | earlier run | no | needs `section_problem`/`cmd_check` |
| Questions 2 | A38 | P | yes | no | needs the lib's `fenceish()`/`opens()` |
| Questions 2 | A39 | B (mixed) | earlier run | unclear | a visible tension; the handler is not in the diff |
| Questions 2 | A40 | P (mixed) | earlier run | yes | `if n:` guard vs the unconditional print, run 1's diff |
| Questions 2 | A42 | P | yes (comment) | no | needs `_is_hard`/`cands` and runtime behaviour |
| Questions 2 | A43 | P (mixed) | earlier run | no | needs `_is_hard` |
| Questions 2 | A44 | P | yes | no | needs `GLOBAL_DIRS`/`_is_hard` |
| Questions 2 | A45 | P | earlier run | yes | `if not fp:` in context, Python falsiness |
| Questions 2 | A46 | B | yes (its comment is in 90f42cfc, never checked) | unclear | expression visible; reachability needs `classify_path` |
| Questions 2 | A47 | P (mixed) | earlier run | yes | the docstring hunk says the opposite |
| Every-pass 1 | R1 | P | yes | no | the rule it breaks is in `review-fix-loop.md` and SKILL.md Step 1 |
| Every-pass 1 | A13 | P | yes | yes | prompt clause vs `notab` branch in the same diff |
| Every-pass 1 | A14 | P (mixed) | yes | yes | same evidence as A13 |
| Every-pass 1 | A15 | P | yes | no | needs SKILL.md Step 1's fallbacks |
| Every-pass 2 | A16 | P (mixed) | part (lib-comment part in run 1's range) | no | needs `$FCA`, outside the run 2 diff |
| Every-pass 2 | A18 | P | yes | unclear | a hint in the diff; the owning rule is in SKILL.md |
| Every-pass 2 | A19 | P | yes | unclear | third meaning is in the lib header, outside the diff |
| Every-pass 3 | A22 | P | yes | no | needs SKILL.md Step 1's detached-HEAD case |
| Every-pass 3 | A27 | T | yes | yes | lib-header context lists the leads the name leaves out |
| Every-pass 3 | A30 | P | yes | unclear | the diff adds a rubric line stating the table rule beside the faulted wording; the parser's `$tables++` rule itself is outside it |

Rows skipped as L or P, so the counts are visible: board A38 (P), A44, A45 (L); egress A9, A16-A18, A20 (P), A11, A13-A15 (L); fixtures A20 (P); questions A41 (P), A48-A51 and six commit-message claims (L); every-pass A17, A21, A26 (P), A10-A12, A20, A23-A25, A28, A29 (L).

### Counts

| | Rows | Diff enough: yes | no | unclear |
|---|---|---|---|---|
| Prose (P) | 35 | 14 | 16 | 5 |
| Behaviour with a prose hook (B+p) | 7 | 7 | 0 | 0 |
| Behaviour only (B) | 8 | 2 | 2 | 4 |
| Test (T, T+p) | 2 | 2 | 0 | 0 |
| **All** | **52** | **25** | **18** | **9** |

What the counts say:

1. **In today's class, with enough input, and missed**: the 14 prose rows, the 7 B+p rows and the 2 test rows: 23 rows. The check reported none of them. Its six reports across the ten runs (the runs table) were about other lines, except the A17 unverified claim (a near-hit the loop dismissed) and the questions run 2 comment finding, whose lines overlap behaviour row A46 but named a different fault.
2. **What 3a would add**: B-only rows with enough input: board A39 and A41. Two of 52.
3. **Out of reach of any diff-only check**: 18 rows, plus 9 unclear. They need another file in the repo (most often the lib or skill a changed line depends on), a fixture's bytes, or a critic's verdict.
4. **Scope gaps**: two commits no run read (board 0a8fb381, questions 90f42cfc) hold parts of R8 and A46. Several pass-3 rows sat in the earlier run's range, so they count as that run's misses; no row was outside every run.

Where this differs from the cap research: its table gives questions pass 3 as 8 F / 4 L / 4 P / 1 U. The questions agent placed 12 of those rows as F or mixed (text a fix moved or rewrapped, with the defect unchanged), and the cap research counted most of those as P. The rows in question are the mixed and half-older ones (A39, A40, A42, A43, A47). Dropping all five removes two "yes" (A40, A47, prose), two "no" and one "unclear", and changes no conclusion.

## Can the classification be tested hermetically (constraint H3)?

Half of it can.

- **The input half, yes.** Each "yes" row has a verbatim anchor in the diff: the faulty line and the line that shows it is wrong (for A42, the header comment and the `fullmatch` call). A bats test could hold, per row, the range and the two anchor strings, run `git diff <range>` in the repo (all commits are on main) and assert both strings appear. A "no" row asserts the source it needs (for A12, `herald-probe.sh`) is absent from the diff. No model, no network. It pins what the check was *given*, and it would catch a later change to how `lite-review.py` builds its input (more context, a path filter) that alters these answers.
- **The detection half, no.** Whether Haiku with a widened prompt would *report* a row needs a model call. A stubbed `claude` only replays what we wrote into it. The settling measurement is a replay: the ten recorded ranges through `lite-review.py --mode fix-drift`, once with today's prompt and once with a 3a prompt, counting the 52 rows each reports. About 20 calls. The ten diffs total about 488 KB (sent twice), the two recorded runs used 13-20k output tokens each, and each call carries about 7.5k tokens of fixed overhead (`scripts/lite-review.py` docstring), so about 0.65-0.85M tokens, not the workflow's 10-15k a call. It is out of scope here (no live model), and it would be the gate S7 asks for before any widening.

## Divergent design: which answer

**Diagnosis.** The trigger offers two remedies; the brief adds "not enough evidence". The evidence adds a fourth that is distinct from scope: the check misses rows it already has the input and the instruction for.

Constraints carried: S5 (the status quo is a valid outcome; establish the motive first), S6 (a new step's benefit needs an observable that could come out negative), S7 (measure before budgeting), S2 (no new mandatory dispatch per pass without a measured delta), H3, H4.

Prior pruning: the cap research pruned 3a ("no evidence it would catch what it misses now") and 3b (a light closing pass, under S2 until a measured delta exists). Decision 031 pruned lite-every-round. Carried forward: [carried from cap research: 3b pruned under S2] against candidate D below.

| # | Answer | Extra cost | What it would catch here | Constraints |
|---|---|---|---|---|
| A | **Widen to 3a**: the same call also reports behaviour in the fix diff | about 0 calls; more output and more findings to look up | at most 2 of 52 (A39, A41), by a check that caught 0 of 23 in-class rows | S6: the claimed benefit has no support; the observable would very likely come out negative |
| B | **Accept the full-pass cost**: keep the check as it is; the passes that run anyway find these rows | none new; loops stay at 2.0M-4.7M | the next pass found all 52; the last fix batch stays read only by this check | S5 ✓, S7 ✓ (no cut), S2 ✓ |
| C | **Not enough evidence**: run the replay first | about 0.65-0.85M tokens once, plus a brief | settles whether any prompt reaches the diff-enough rows | S7 ✓; but the static evidence already settles 3a's scope question |
| D | **Strengthen detection instead of scope**: a bigger model, or one call per file, over the same input | unmeasured; Sonnet per call is several times Haiku | aims at the 23 in-class rows | S7: needs the replay first; leans toward 3b, pruned under S2 |

Pruning:
- **A** is dominated by B on the evidence: its added reach is two rows, and the check's demonstrated recall in its current class (0 of 23) gives no basis to expect it to take them. Adding it would add findings to look up for no observed catch.
- **D** is not a remedy the trigger names, and it is a cost increase with no measurement; under S7 it cannot be chosen before C's replay. It goes to the cycle as an idea, not a decision.
- **C** as the *answer to this trigger* is pruned: the question the trigger asks (is the gate too narrow?) is answered by the static evidence, because the misses are not in what the gate excludes. C stays useful as the gate for D.

**Decision (Path A): B, accept the full-pass cost.** Confidence about 80%. The residual doubt is that "diff enough" is a reviewer agent's judgment, not a model replay; a replay could show a 3a prompt catching behaviour rows by priming the model differently. That is the falsifier below.

Falsifier, and why 5: today's check reports 0 of the 25 diff-enough rows. A replay in which a widened prompt reports at least 5 of them (a fifth) would show the prompt, not the model, was binding, and that a cheap widening buys real catches; below that, a gain is within what one more sample could move.

What accepting costs, from the cap research's figures:
- Nothing new: under the cap of three, the passes that found these 52 rows run regardless (the cap research's re-review loop passes 0.18M to about 1.0M, final confirming passes 1.18M-1.80M; whole loops 2.0M-4.7M).
- The check stays at one lite call a fix batch (10-15k tokens by the workflow's figure, more on docs-heavy batches).
- The cost already paid stays: each loop's last fix batch (59 to 294 changed lines in four loops, about 8 code lines plus records in the every-pass unit) is read only by this check, and the merge entry names it (the cap research's status quo, row 0).

## Gotchas

- Failure-pattern grep: FP-197, FP-198, FP-199, FP-200, FP-201, FP-202, FP-203, FP-204, FP-205, FP-206 (see Prior failures below)
- The runs' recorded results are mostly paraphrases. Only egress 1 and questions 1 quote the check's output verbatim; every-pass 2's range is inferred from the claims it raised.
- "Diff enough" assumes the model reads the whole diff. Questions run 1 was 52 KB; a long diff may itself be part of why in-class rows were missed. The replay would show it.

### Prior failures

Grep of `docs/failure-patterns.md` for `lite-review|fix-drift|review-fix-loop|unread|full-pass` (the ref field matches the loops' research docs):

- FP-197 to FP-201 cite the board loop; FP-202 to FP-206 cite the questions loop. FP-202 to FP-204 are questions pass-1 rows (R2, A1, R3), found before any fix; the rest are defects a later pass found in or around a fix. FP-205 is questions R4 (B+p, diff enough through its usage text, and missed) and FP-206 is R6 (unclear: defined against the lib's `fence()`, outside the diff). R4 is one of the 23 in-class misses; R6 shows the reach limit of a diff-only check.

## Review of this doc

One `/code-review --loop-pass` pass (k=1 fact-check, opus) checked 29 claims at 08119b06: 21 Verified, 5 Mostly accurate, 3 Incorrect, all fixed in this version. Its rubric stays in the session scratch dir, since this branch may write only this doc and its brief. The security, performance and API-consistency critics were skipped under the skill's Stage 1.5: the diff is one markdown file with no code, string literal or public surface, and no fact-check claim fell in their domains.

- Incorrect, fixed: fixtures A22 was B+p, not B (its new comment contradicts the regex in the same hunk), so behaviour-only "yes" rows fall from 3 to 2 and in-class rows rise from 22 to 23; every-pass A30 was "unclear", not "no" (the diff adds a rubric line stating the rule); the replay was priced at 0.2-0.3M tokens, about half the likely 0.5-0.7M (0.65-0.85M once the final pass added the per-call overhead).
- Mostly accurate, fixed: the per-call token figure, the reading of H3, the check's reports on these ranges (six, not two), the unread-batch sizes, and the source of the "most likely because" quote.
- The reviewer's agents placed the rows at 25 yes, 19 no, 8 unclear; with these two changes the totals are 25, 18 and 9. Both corrections strengthen the recommendation.

The final confirming pass (three fact-check runs, opus, merged most-severe-wins) at ad6e788f checked 25-30 claims a replicate: one Incorrect (the Prior failures sentence said FP-205 and FP-206 were rows this doc classes "no"; they are R4, "yes", and R6, "unclear") and seven Mostly accurate (the decision 031 heading quote, S6's subject, the A17 near-hit wording, the questions run 2 finding beside A46, the pass-token ranges, FP-202 to FP-204 being pass-1 rows, and the replay's fixed overhead, now 0.65-0.85M). No red. All fixed in the next commit, which no pass read; it changes wording only, no count or classification.

## Files read

At 2493f38d: `docs/decisions/031-review-loop-tier-and-factcheck-policy.md`; `docs/decisions/log.md` rows 63 and 91; `docs/working/research-2026-12-01-review-loop-cap-research.md` (finding 5, candidates 0, 3a, 3b); `scripts/lite-review.py`; `workflows/review-fix-loop.md` § Fix-commit drift check; `docs/constraints.md`; and, through the five agents, the rubrics and research docs of the board, report-fixtures, egress, questions and every-pass loops and the diffs of the ten ranges above.

## For the dev cycle

**Proposed decision-log row, worded for the owner:**

> Decision 031's fourth revisit trigger (the fix-drift check misses a fix-introduced defect a full pass then catches) is answered "accept the full-pass cost": the fix-drift check stays as it is, prose only. Over the ten runs a pass followed, that pass found 52 rows in the fixes' lines. A check given only the fix diff had enough to report 25 of them; 23 of those were already in the check's class and it reported none, and only 2 were behaviour rows that widening would add. The misses are in what the check detects, not in what it is asked, so widening it would not have caught them. Nothing that runs changes. Revisit if a replay of the ten ranges shows a widened prompt reporting at least 5 of the 25 diff-enough rows. Source: `docs/working/research-2026-12-02-031-fix-drift-widen-or-accept.md`.

**Other items for the cycle to weigh (not owner questions):**
- The check's observed catch on F rows over these ten runs is near zero (one near-hit, A17). Whether it earns its place at all is a fair question under S6. Settling it needs the replay above (about 0.65-0.85M tokens). An idea-log or roadmap item, not a decision.
- Strengthening detection (candidate D: a bigger model or one call per file) is the remedy the evidence points at, if any. It is a cost increase and needs the replay first (S7).
- Two fix commits were read by no fix-drift run (board 0a8fb381, questions 90f42cfc), and every-pass 71c91903 has no recorded run. The workflow already says to run the check after every fix batch; these were omissions, not a gap in the rule.

No owner question: the trigger's two remedies are separated by the evidence, and the recommended one spends nothing new.
