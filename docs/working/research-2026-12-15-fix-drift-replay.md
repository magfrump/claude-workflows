# Research: replay the fix-drift check on current models

- **Goal**: measure whether the lite review's pinned model (`claude-haiku-4-5-20251001`, `scripts/lite-review.py` line 70) can move, by replaying the fix-drift check behind decision-log row 92 on today's Haiku and Sonnet and scoring each against row 92's own answer key. Label the code-review model-tier tables with what they were measured on. Change no model pin.
- **Project state**: read at 76d4b930, the default branch's commit at dispatch.
- **Brief**: `docs/working/briefs/2026-12-15-fix-drift-replay.md`. Branch `research/fix-drift-replay`. Policy: review.
- **Task status**: complete. 30 live headless calls ran (10 ranges x 3 models); two text-only edits landed.

## Cost, up front

The replay spent **$3.43** at list price (the envelopes' `total_cost_usd`, `costBasis: list`), on the owner's subscription quota, over 30 calls. Per model: Haiku 5.5 $0.12, Sonnet 5.5 $1.95, Haiku 4.5 (the pin) $1.35. One probe call before the replay (a one-word Haiku 4.5 reply, to check that headless auth works) cost $0.02 more (its envelope is not committed).

## Short answer

| Model | Recall on the 25 diff-enough rows | Strict / partial | Cost, 10 calls | Output tokens | Wall time |
|---|---|---|---|---|---|
| `claude-haiku-4-5-20251001` (the pin) | 0 / 25 (0%) | 0 / 0 | $1.35 | 161,572 | 24.4 min |
| `claude-haiku-5-5` | 2 / 25 (8%) | 1 / 1 | $0.12 | 106,200 | 7.5 min |
| `claude-sonnet-5-5` | 7 / 25 (28%) | 4 / 3 | $1.95 | 52,547 | 6.0 min |

- The pin found none of the 25, the same 0 the original runs scored. Its ten runs reported 10 findings in all (5 of them in one run), took three to four times as long as either newer model (24.4 minutes for ten runs, against 7.5 and 6.0), and cost eleven times what Haiku 5.5 did.
- Sonnet 5.5 found 7 of the 25 (8 counting a row the script's parser dropped; see "Rows the parser drops"), which passes row 92's own revisit bar (at least 5 of the 25) on the **model** axis, not the prompt axis row 92 named. Row 92 put the misses down to what the check detects; Sonnet 5.5 reporting 7 of them, with the same prompt and input, says part of that limit is the model's tier.
- Haiku 5.5 beats the pin's recall (2 against 0) at about a tenth of its cost ($0.12 against $1.35); that is the S7 check (constraint S7, `docs/constraints.md`: a cost cut in the review pipeline is recall-neutral by construction or gated on a measured recall check) for a move from the pin to Haiku 5.5. Sonnet 5.5 costs about 1.4 times the pin ($1.95 against $1.35 for the ten runs; about $0.20 a call against $0.14) and so does not meet the brief's "lower or equal cost" bar for a proposal; it is reported as a separate option.
- This is one replicate per model per range. One more sample could move any count; the 2026-12-02 research treats any gain under 5 rows as within what one more sample could move, which is why row 92's bar is 5.

## What exists

- **The answer key.** Decision-log row 92 (`docs/decisions/log.md:115`) cites `docs/working/research-2026-12-02-031-fix-drift-widen-or-accept.md` (merged 8335858c). Its "The ten runs" table gives the ten ranges, and its "The rows, classified" table marks 25 rows "yes" (the diff alone was enough to report them). The rows' full text is in the five loops' rubrics: `docs/reviews/code-review-rubric-2026-11-26-{fix-board,report-fixtures,fix-egress-android,questions-feedback-guard}-review-fix-loop.md` and `docs/reviews/code-review-rubric-2026-11-26-feat-code-review-every-pass.md`. All ten ranges resolve in this repo. The key rebuilds from committed files, so acceptance criterion 1's stop condition did not fire.
- **The check.** `scripts/lite-review.py --mode fix-drift`: one headless `claude -p` call, `--system-prompt`, `--tools ""`, `--no-session-persistence`, an empty temp cwd, `--output-format json`, judged by the envelope (`is_error`, `subtype`). Its whole input is `git diff <range>`. Its prompt (`PROMPT_FIX_DRIFT`) asks for prose drift only and says not to report code behaviour.
- **The model-tier tables.** `skills/code-review/SKILL.md` § Critic model selection (a table of haiku / sonnet / opus / fable recall), and the fact-check pin's "Measured basis" paragraph in Stage 1. Neither said which model versions were measured.

## Method

### Replay

`scripts/lite-review.py --repo <this worktree> --range <R> --mode fix-drift --model <M> --out <dir>` for each of the ten ranges and each model, unchanged: the script's own prompt, flags, empty cwd and envelope check. No `--bare`. Each run's `findings.json` and `raw-envelope.json` are committed under `runs/fix-drift-replay-2026-12-15/<model>/run<N>/` (N in the order of "The ten runs" table), with the envelopes' `session_id`, `uuid` and `credential_expires_at` fields removed; the driver is `run.sh.txt` beside them. The findings quoted below are copied from those files.

- `claude --version`: `2.1.347 (Claude Code)`.
- Model ids: `claude-haiku-4-5-20251001` (the pin; it still answers), `claude-haiku-5-5` and `claude-sonnet-5-5` (the current Haiku and Sonnet ids in the bundled `claude-api` skill's model table, cached 2026-11-03). Each envelope's `modelUsage` names exactly the model asked for, so no call fell back to another model.
- Every one of the 30 envelopes has `is_error: false` and `subtype: "success"`; per-run figures are in the table at the end.
- The prompt is today's (with the 2026-10-25 unverified-claim lane), not the one each original run used. That is what the brief asks: the question is which model to pin under today's prompt.

### Scoring: when a row counts as found

A **finding** is a row `lite-review.py` parsed into `findings.json`: what the check reports as it is deployed. (Some rows a model wrote fail the script's parser and are dropped without notice; they are counted separately under "Rows the parser drops".) A row counts as **found** by a model when one finding from that model's run over a range holding the row's faulty lines:

1. names the file the row's faulty lines are in (line numbers may differ by a hunk), and
2. names the same fault: the same claim, wrong for the same reason the row gives.

**Partial** means the finding names the same lines and the same wrong claim, but only some of the faults or reasons the row lists (rows R1, R3 and A43 below). A partial counts in recall; both counts are shown. A finding on the same lines that names a different fault does not count (for example a Low "unverified claim" asking to check a number, where the row says the number is wrong for a stated reason). Rows that sat in an earlier run's range (fixtures A22 and A24 in fixtures run 1; questions A40, A45 and A47 in questions run 1) are scored against that earlier run, as the 2026-12-02 research placed them.

To re-check: take each row's text from its rubric (paths above), run the same `lite-review.py` command for the range, and compare the findings with the two conditions. The per-row table below quotes the matching finding's path and title, so a reader can test each "found" without a re-run. A re-run will not give the same findings: these are single samples.

## Results per row

The first commit of this doc (f1adf7e6) scored Sonnet 5.5 8 of 25, 6 strict and 2 partial. Review pass 1 applied the partial rule to R1 and A43 as well (4 and 4; commit 20af4b11; Haiku 5.5 1 and 1). The final review pass moved R4 to the near-misses (Sonnet's finding names a different clause of the usage text from the one R4 faults), so Sonnet 5.5 is 7 of 25, 4 strict and 3 partial.

The 25 rows, grouped by the run whose range holds them. "Found by" gives each model's matching finding (path:lines, the finding's own title), or "-".

| Loop / run | Row | What the row says is wrong (short) | Haiku 4.5 (pin) | Haiku 5.5 | Sonnet 5.5 |
|---|---|---|---|---|---|
| Board 1 | A39 | A29's fix trusted the collector's status; a missing `end` record no longer counted as a stop | - | - | - |
| Board 1 | A40 | `main_rows` says nothing when main cannot be read; the guide's list of what passes leaves that case out | - | - | found: `guides/cross-project-board.md:137`, "What still passes unread" list is incomplete |
| Board 1 | A41 | `IGNORED LINE N: LINE` has two fates under one wording | - | - | - |
| Board 1 | A42 | header says both readers refuse a main record that is not a day; they only check it is not empty | - | - | - |
| Board 1 | A43 | guide: "a symlink at `OUT` is the one exception"; "every such line starts `UNREADABLE`..." | - | partial (second sentence only): `guides/cross-project-board.md:38`, "Every such line starts UNREADABLE" is contradicted by the board's own output | partial (second sentence only): `guides/cross-project-board.md:38`, Not every unreadable line starts as stated |
| Fixtures 1 | R1 | `graceful_decline_re` still passes what its comment says it leaves out ("draft.md is not readable.", ...) | - | - | partial: `test/skills/eval-helpers.bash:604-611`, Not every alternative names what is missing or is tied to the input (names the "draft.md is not readable" leak only, of the five the row lists) |
| Fixtures 1 | R2 | tc-td2's EOL alternative accepts "2 months", the opposite of its comment | - | found: `test/skills/tech-debt-triage/expected-verdicts.bash:40-50`, tc-td2 runway comment overstates the last alternative | found: `test/skills/tech-debt-triage/expected-verdicts.bash:47-50`, Later-run-date rejection is overstated |
| Fixtures 1 | A14 | suite header says the check "must fail" a refused or failed run's output | - | - | - |
| Fixtures 1 | A16 | "one of the old pattern's" substrings: there were two old patterns | - | - | - |
| Fixtures 1 | A18 | "the first alternative is the pinned runway": it is two alternatives | - | - | found: `test/skills/tech-debt-triage/expected-verdicts.bash:44-45`, "First alternative" is two alternatives |
| Fixtures 1 | A19 | 'a bare "! cmd" line cannot fail a bats test': it does as a test's last command | - | - | - |
| Fixtures 1 (classed under fixtures 2, scored on run 1) | A22 | the zero-claim header takes the label alone and any text after the 0 | - | - | - |
| Fixtures 1 (classed under fixtures 2, scored on run 1) | A24 | test names and a tc-moat4 comment claim a class the pattern does not decide | - | - | - |
| Fixtures 2 | R3 | `graceful_decline_re` passes lines that decline nothing, against its comment: the "is empty" wording, and "not parseable" | - | - | partial: `test/skills/eval-helpers.bash:605-606`, "Every alternative" description omits some alternatives (names `not (code\|parseable)` and `not (prose\|text)`, two of the row's three cases; not the "is empty" boundary) |
| Fixtures 2 | A21 | the comment above `graceful_decline_re` claims failed-run wordings "are left out" and a decline in other words fails | - | - | - |
| Fixtures 2 | A23 | tc-td2's comment calls the first two alternatives "the pinned runway"; they are tied to nothing and match inside a decimal | - | - | - |
| Egress 1 | A10 | the guide's parenthetical names only a child's `.gitignore`; `.gitattributes` and a nested repo shape the add too | - | - | - |
| Questions 1 | R4 | `migrate`'s refusal counts nothing after the first refused line; its comment and usage text say it covers every entry | - | - | - (near-miss below) |
| Questions 1 | A34 | the heading-drop comment says a heading above a refused line "still is" dropped; one directly above is kept | - | - | - |
| Questions 1 (classed under questions 2, scored on run 1) | A40 | `rename`'s last line says to commit the idea log when it was not written | - | - | - |
| Questions 1 (classed under questions 2, scored on run 1) | A45 | comment: a non-string value is judged by its string form; an empty or false one has deferred before that | - | - | - |
| Questions 1 (classed under questions 2, scored on run 1) | A47 | comment says "no deny rule names this spelling" as fact | - | - | - |
| Every-pass 1 | A13 | the prompt clause "the gate prints it, or says it is missing..." leaves out the cases that get no line | - | - | - |
| Every-pass 1 | A14 | rubric format: "a rubric without the line prints as `missing`" holds only with a red or amber table | - | - | found: `skills/code-review/references/rubric.md:45-48`, "Prints as missing" no longer holds for every rubric |
| Every-pass 3 | A27 | "behind a list mark" with no qualifier (a `-` or `*` is an attempt), and a test name saying "reads missing" | - | - | - (a dropped row in the reply would be partial; see "Rows the parser drops") |
| **Found** | | | **0 / 25** | **2 / 25** (1 + 1 partial) | **7 / 25** (4 + 3 partial) |

Near-misses not counted, so the scoring can be argued with:

- Sonnet 5.5, questions run 1, `hooks/guard-trusted-writes.py:566-569` "Folding would name another file" is not always true: two lines from A47's `:569-570`, but a different claim.
- Sonnet 5.5, fixtures run 2, `expected-verdicts.bash:50-52` "under 3 months" rationale: the same comment block as A23, but a different fault (A23 is about the first two alternatives).
- Haiku 5.5, every-pass run 3, `scripts/lib/rubric-check.sh:37-42`: about row C15 and the override log, as A27 is, but it says the header omits shapes; A27 says the records' "list mark" is unqualified and the header was right.
- Sonnet 5.5, questions run 1, `scripts/questions.sh:39-41` "migrate does not name unplaced entries": the usage text's "name each entry left outside `## Open`" clause; R4 faults the refusal clause beside it ("refused ... when one holds a heading line inside a code fence"), which R4's fix changed. Same root (readers that stop after a refused line), different wrong claim.
- All three models, fixtures run 2, the "first 14 lines" comment in `eval-helpers-graceful-decline.bats`: the same comment as A16, raised as an unverified count; A16 is that there were two old patterns.
- Every model, fixtures run 1 or 2: the tc-7.3 "187 bytes" unverified claim, which is row A17 (diff not enough, so not in the key). Haiku 4.5 alone called it a factual error (a PNG header is not text).

### Rows the parser drops

`lite-review.py` keeps only rows that match `FINDING_RE` (a path, an optional `:lines`, then four `|` fields) and drops the rest without saying so. Over the 30 replies, 14 numbered rows were dropped: Haiku 4.5 3 (runs 6 and 10), Haiku 5.5 9 (runs 1, 5, 8 and 9), Sonnet 5.5 2 (run 10). About half put two locations in the path field (joined by `;`, "and" or commas) or a note after the line number (`...every-pass.md:30 (row A13)`); four give a row label instead of line numbers (`:C15`, `:row C12`), and Haiku 4.5's two in run 6 leave out the title field. Haiku 5.5's run 9 lost all four of its rows, so the script printed `FINDINGS: NONE` for a reply that held four findings.

One dropped row is in the key: Sonnet 5.5's every-pass run 3 reply has `test/scripts/build-loop-check.bats:1494; docs/reviews/...every-pass.md:102; docs/reviews/override-log.md:957`, "Behind a list mark is no attempt" is too broad, which names A27's three places and its `-`/`*` fault but not the test name's "reads missing". Counted, it is a partial, and Sonnet 5.5 is 8 of 25. No other dropped row matches a key row (checked by the third review pass's three fact-check replicates). Haiku 5.5 loses the most rows to the parser, so a move to it would carry this loss unless the parser changes.

### Findings outside the key

Each model also raised findings that are not among the 25 rows. They are not scored (the key holds only rows a later full pass found, so a finding outside it is not shown to be false). Findings over the ten runs, key rows included: Haiku 4.5 10, Haiku 5.5 32, Sonnet 5.5 42 (parsed rows; the replies hold 13, 41 and 44). Most of the Haiku 5.5 and Sonnet 5.5 extras are Low "unverified claim" rows, as the prompt asks. Eight of Haiku 4.5's ten are Low unverified claims, about half of them on line numbers in other files; its one parsed High (fixtures run 1, a loop-variable mismatch in `eval-helpers-graceful-decline.bats`) is a code-behaviour finding, which the prompt says not to report.

## Choices

No choice the build loop makes here has three or more viable options, so there is no divergent design. The one choice with four options, which model to pin, is the owner's under S7 and the brief; it is the owner question under "For the dev cycle", with a tentative pick.

- **Which models.** The brief names them: the current Haiku, the current Sonnet, and the pin if it answers. The ids came from the bundled `claude-api` skill's table, not from memory.
- **Replicates.** One per model per range: the brief says to keep runs to what the comparison needs. A second replicate of Sonnet 5.5 alone would cost about $2; it is listed for the cycle, not run.
- **Opus.** Not run: the brief does not ask for it, and the check's cost profile is Haiku-class.
- **The fact-check sweep's label.** Its run directory (`runs/review-arms/fc-model-sweep/`) and results doc record only the Agent tool's aliases (`sonnet`, `opus`, `fable`), so the label says the versions were not recorded rather than guessing them.
- **The cross-model example id.** `anthropic/claude-opus-5.5`, in the OpenRouter `vendor/name-major.minor` form (`anthropic/claude-sonnet-4.5` in the archive; this script's own judge default, `anthropic/claude-sonnet-5`, has no minor version). Not checked against OpenRouter's live model list: the sandbox has no egress. It is a usage example in a docstring; nothing parses it.

## Changes in this branch

- `skills/code-review/SKILL.md`: the critic model table now says "Measured on haiku 4.5, sonnet 5, opus 5 and fable 5 on 2026-07-29" (from `archive/docs/2026-08-06-experiment-results-code-review-2026-07-29.md`, Result 7's "3 diffs x {haiku 4.5, sonnet 5, opus 5}" and Result 9's "Fable 5"); the fact-check pin's measured basis says it was measured on the Agent tool's aliases on 2026-08-15, versions not recorded.
- `scripts/cross-model-review.py` line 69: the usage example's `anthropic/claude-opus-4.5` is now `anthropic/claude-opus-5.5`.
- No model pin or default changed.

## Tests

- `scripts/run-tests.sh` on the suites that read `skills/code-review/SKILL.md` or cover `scripts/cross-model-review.py` (`test/cross-model-review-parse.bats`, `test/cross-model-review-stage1.bats`, `test/skills/review-fix-discipline.bats`, six of the seven `test/skills/code-review-*.bats` (the seventh, `code-review-format.bats`, does not read SKILL.md and is report-gated), `test/skills/code-fact-check-format.bats`, `test/lever-measurement-drift.bats`): 149 of 149 pass.
- `scripts/hermeticity-lint --root .`: passes (140 files, no unstubbed network spawns).
- No test was added and none calls a live `claude`. The replay is a measurement, not a test: constraint H3 asks that a behavioural change be verifiable hermetically, and this branch makes no behavioural change.

## Gotchas

- Failure-pattern grep: FP-197, FP-198, FP-199, FP-200, FP-201, FP-202, FP-203, FP-204, FP-205, FP-206 (see Prior failures below)
- The two Haiku models use different tokenizers, so token counts do not compare across them; cost does.
- Haiku 4.5 is the slowest of the three by far (about two and a half minutes a run against under a minute for the others). It also writes the most output: 161,572 tokens over ten runs, 99% of them thinking (`output_tokens_details.thinking_tokens`); Haiku 5.5 wrote 106,200 (95% thinking), Sonnet 5.5 52,547 (88%).

### Prior failures

Grep of `docs/failure-patterns.md` for `lite-review|fix-drift|model pin|cross-model-review|review-fix-loop`: the first four terms match nothing; `review-fix-loop` matches FP-197 to FP-206 through their `ref:` fields, which cite the board and questions loops whose rubric rows are part of this answer key. FP-205 is questions R4 (one of the 25; Sonnet 5.5 came near it but did not find it, see the near-misses) and FP-206 is questions R6 (not in the key, "unclear" in the 2026-12-02 research). None of them bears on the replay method.

## For the dev cycle

### Owner question: should the fix-drift check's model move?

The fix-drift check is the one-call Haiku review `scripts/lite-review.py` runs after each fix batch in a review-fix loop. Its model is pinned at `claude-haiku-4-5-20251001`. Constraint S7 (`docs/constraints.md`) gates a cost cut in the review pipeline on a measured recall check: this replay is that check for option [1], on one replicate. Option [2] is a cost increase, which S7 does not gate; the replay is its evidence all the same. On the 25 rows a later full pass found and the diff alone showed (decision-log row 92's key), the pin found 0, Haiku 5.5 found 2 and Sonnet 5.5 found 7 (8 counting a row the script's parser dropped), for $1.35, $0.12 and $1.95 over ten calls. The pin stays until you answer: this branch changes no model.

Tentative pick: [2]. Tiebreaker: recall is the check's whole job, and [2] adds about 6 cents a fix batch.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Move to Haiku 5.5** | pin `claude-haiku-5-5`; a one-line change | about 1 cent a call instead of 14 | 2 of 25 is barely above 0; the check still misses most rows |
| **[2] Move to Sonnet 5.5** | pin `claude-sonnet-5-5` | about 20 cents a call, 1.4 times today | 7 of 25 is one sample; a re-run could land under 5 |
| **[3] Re-run first** | a second replicate of Haiku 5.5 and Sonnet 5.5, then ask again | about $2.10 of quota, one more unit | a delay; the pin keeps missing rows meanwhile |
| **[4] Keep the pin** | no change | none | the check keeps catching close to nothing (0 of 25 here) |

- **Interim:** the pin stays at `claude-haiku-4-5-20251001`. Nothing is burning: the check is advisory, and the full passes that follow fix batches run whichever model it uses.
- **If the answer differs:** a later unit changes one constant in `scripts/lite-review.py` (`DEFAULT_MODEL`, line 70; the docstring names no model id), with its tests.

**Other items for the cycle (not owner questions):**

- `lite-review.py`'s parser drops rows silently ("Rows the parser drops": 14 of 98 here, and one run printed `FINDINGS: NONE` over four findings). A fix (accept several `;`-joined locations, or count unparsed numbered rows and say so) is a change to the review pipeline's script and wants its own unit; constraint H2 (a gate fails loudly, nothing ships present-but-inert; a cost-saving pre-step such as this one falls through to the full step instead) bears on it, and so does Q-022's reason for skipping unparsed rows (a clean lite review only means "go on to the full review", so a new parse-failure stop would spend the tokens the check saves). Counting unparsed numbered rows and printing the count keeps exit 0 and fits both. It belongs in the unit that changes the pin, with `--strict-mcp-config`: same file, same live check.

- Row 92's revisit condition was about a **widened prompt** reporting at least 5 of the 25. This replay kept the prompt and changed the model, and Sonnet 5.5 reported 7. That does not fire row 92's trigger as written, but it answers the question behind it (is the check's miss a detection limit?): in part, yes, and a larger model moves it. Whether that is worth a decision-log note is the cycle's call.
- A second replicate of the Sonnet 5.5 and Haiku 5.5 runs (about $2.10) would tell whether 7 (8 with the dropped row) vs 2 holds; worth it before any move to Sonnet, not needed for a Haiku-to-Haiku move.
- `scripts/lite-review.py` does not pass `--strict-mcp-config` (already noted in the repo `CLAUDE.md`); the replay used the script as it is. All 30 envelopes show one turn, no tool use and no permission denials. Whichever pin the owner picks, the unit that changes the constant should add `--strict-mcp-config` in the same change (the security critic's advice in this branch's review), with the repo's live-verify trailer.
- The committed driver (`run.sh.txt`) hard-codes this worktree and a session scratch path, and the removal of `session_id`, `uuid` and `credential_expires_at` was a separate step; a second replicate should take the repo and output paths as arguments and do that removal in the driver. `lite-review.py --out` writes the whole envelope, so any committed `--out` directory needs the same removal.
- The recall scoring is by hand under the two conditions above; a second replicate means a second scoring pass.

## Per-run figures

| Model | Run (range) | is_error | subtype | Input tokens | Output tokens | Cost | Time | Findings |
|---|---|---|---|---|---|---|---|---|
| `claude-haiku-4-5-20251001` | 1 (`13562ca9..06cdbbec`) | false | success | 37,277 | 20,927 | $0.1792 | 190 s | 0 |
| `claude-haiku-4-5-20251001` | 2 (`0830c605..125fe9fc`) | false | success | 29,326 | 14,588 | $0.1316 | 131 s | 1 |
| `claude-haiku-4-5-20251001` | 3 (`99f4f0ae..82db3ab8`) | false | success | 15,691 | 16,177 | $0.1123 | 137 s | 2 |
| `claude-haiku-4-5-20251001` | 4 (`c4ffb10d..efbaf62c`) | false | success | 23,710 | 15,400 | $0.1244 | 132 s | 0 |
| `claude-haiku-4-5-20251001` | 5 (`2b5bd342..2fdc37e8`) | false | success | 23,563 | 16,862 | $0.1314 | 151 s | 0 |
| `claude-haiku-4-5-20251001` | 6 (`f79dcd92..847b9f6f`) | false | success | 28,230 | 15,609 | $0.1345 | 160 s | 0 |
| `claude-haiku-4-5-20251001` | 7 (`f8b25b80..81147a4d`) | false | success | 18,233 | 10,577 | $0.0893 | 91 s | 1 |
| `claude-haiku-4-5-20251001` | 8 (`43492dba..2857de7b`) | false | success | 41,947 | 15,918 | $0.1635 | 159 s | 0 |
| `claude-haiku-4-5-20251001` | 9 (`32e8678d..6c431b84`) | false | success | 21,528 | 13,516 | $0.1106 | 110 s | 5 |
| `claude-haiku-4-5-20251001` | 10 (`6c431b84..ce8a908b`) | false | success | 32,925 | 21,998 | $0.1758 | 201 s | 1 |
| `claude-haiku-5-5` | 1 (`13562ca9..06cdbbec`) | false | success | 48,997 | 7,646 | $0.0136 | 34 s | 1 |
| `claude-haiku-5-5` | 2 (`0830c605..125fe9fc`) | false | success | 39,131 | 13,974 | $0.0148 | 57 s | 6 |
| `claude-haiku-5-5` | 3 (`99f4f0ae..82db3ab8`) | false | success | 21,065 | 6,156 | $0.0073 | 26 s | 2 |
| `claude-haiku-5-5` | 4 (`c4ffb10d..efbaf62c`) | false | success | 31,576 | 8,079 | $0.0104 | 33 s | 5 |
| `claude-haiku-5-5` | 5 (`2b5bd342..2fdc37e8`) | false | success | 31,273 | 10,939 | $0.0117 | 48 s | 7 |
| `claude-haiku-5-5` | 6 (`f79dcd92..847b9f6f`) | false | success | 37,417 | 7,470 | $0.0112 | 32 s | 2 |
| `claude-haiku-5-5` | 7 (`f8b25b80..81147a4d`) | false | success | 24,578 | 10,004 | $0.0099 | 41 s | 4 |
| `claude-haiku-5-5` | 8 (`43492dba..2857de7b`) | false | success | 54,676 | 21,890 | $0.0219 | 94 s | 3 |
| `claude-haiku-5-5` | 9 (`32e8678d..6c431b84`) | false | success | 28,766 | 6,450 | $0.0090 | 27 s | 0 |
| `claude-haiku-5-5` | 10 (`6c431b84..ce8a908b`) | false | success | 39,179 | 13,592 | $0.0146 | 57 s | 2 |
| `claude-sonnet-5-5` | 1 (`13562ca9..06cdbbec`) | false | success | 48,976 | 5,790 | $0.2538 | 39 s | 4 |
| `claude-sonnet-5-5` | 2 (`0830c605..125fe9fc`) | false | success | 39,111 | 7,560 | $0.2320 | 49 s | 11 |
| `claude-sonnet-5-5` | 3 (`99f4f0ae..82db3ab8`) | false | success | 21,043 | 3,861 | $0.1228 | 26 s | 5 |
| `claude-sonnet-5-5` | 4 (`c4ffb10d..efbaf62c`) | false | success | 31,553 | 3,601 | $0.1622 | 24 s | 4 |
| `claude-sonnet-5-5` | 5 (`2b5bd342..2fdc37e8`) | false | success | 31,251 | 4,063 | $0.1656 | 28 s | 4 |
| `claude-sonnet-5-5` | 6 (`f79dcd92..847b9f6f`) | false | success | 37,395 | 6,962 | $0.2192 | 48 s | 5 |
| `claude-sonnet-5-5` | 7 (`f8b25b80..81147a4d`) | false | success | 24,558 | 2,666 | $0.1249 | 19 s | 1 |
| `claude-sonnet-5-5` | 8 (`43492dba..2857de7b`) | false | success | 54,655 | 8,016 | $0.2988 | 56 s | 3 |
| `claude-sonnet-5-5` | 9 (`32e8678d..6c431b84`) | false | success | 28,745 | 4,780 | $0.1628 | 33 s | 4 |
| `claude-sonnet-5-5` | 10 (`6c431b84..ce8a908b`) | false | success | 39,159 | 5,248 | $0.2091 | 36 s | 1 |

Input tokens are the envelope's `input_tokens` plus `cache_creation_input_tokens` (no call read the cache). Time is the envelope's `duration_ms`.
