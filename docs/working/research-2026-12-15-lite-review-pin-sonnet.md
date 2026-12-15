# Research: the fix-drift check's default model moves to Sonnet 5.5

- **Goal**: move `scripts/lite-review.py`'s default model from `claude-haiku-4-5-20251001` to the Sonnet 5.5 id the fix-drift replay ran, with the tests that pin it and the one workflow sentence that names the model.
- **Problem framing**: the check's pinned model reported none of the 25 faults the replay scored, and the owner chose the model that reported 7. Considered and discarded: "the check's prompt is too narrow" (decision-log row 92 already answered that on 2026-12-02: the misses are in what the check detects, and the prompt stays).
- **Project state**: this branch delivers the model move the owner picked in Q-470 (the replay's merge question) · follows the replay (6f152a30) and the parser fix (757c3a42) · not blocked (cite: docs/working/research-2026-12-15-fix-drift-replay.md)
- **Task status**: complete (implemented, tested and reviewed: pass 1 and the final confirming pass, see Review)

Brief: `docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md` (dispatched at 5913dbe1). Branch `feat/lite-review-pin-sonnet`. Policy: review. Workflow: research-plan-implement with no plan gate, then pr-prep's review-fix loop.

## What exists

- `scripts/lite-review.py` [observed]: one constant, `DEFAULT_MODEL`, is the `--model` default for **both** modes (`full` and `fix-drift`); `run_claude()` passes it as `--model <id>` to a headless `claude -p`. The header (which is also the `--help` text) named no default model and no cost. Its backend note "Measured overhead ~7.5k tokens vs ~33k default" dates from the script's first commit (ad33ce201, 2026-08-20, decision-log row 37), when the default was Haiku 4.5.
- `test/lite-review-fix-drift-prompt.bats` [observed]: a PATH-stub `claude` that accepts exactly eleven arguments and compares the first five with `-p --model <id> --output-format json`; three more calls, in two test cases, run the stub directly with the id. Four literals in all. The end-to-end cases run the script with no `--model`, so they pass only when `DEFAULT_MODEL` equals the stub's id: that is the pin.
- `workflows/review-fix-loop.md` § Fix-commit drift check [observed]: the Mechanics sentence said "Haiku by default" and "~10–15k tokens/call". `workflows/pr-prep.md` points to that section and names no model.
- The replay [observed]: `docs/working/research-2026-12-15-fix-drift-replay.md` and `runs/fix-drift-replay-2026-12-15/`.

## The model id

Taken from the replay's research doc, line 18 of `docs/working/research-2026-12-15-fix-drift-replay.md`:

> | `claude-sonnet-5-5` | 7 / 25 (28%) | 4 / 3 | $1.95 | 52,547 | 6.0 min |

The run files agree: `runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1/findings.json` line 3 is `"model": "claude-sonnet-5-5",`, and that run's `raw-envelope.json` has `claude-sonnet-5-5` as the only key of `modelUsage`. The bundled `claude-api` skill's model table (cached 2026-11-03) lists the same id for Claude Sonnet 5.5 and says its ids are complete without a date suffix.

## Choices

No choice here has three or more viable options, so there is no divergent design. One-line notes:

- **Which id.** `claude-sonnet-5-5`: the owner's pick (Q-470 [1]) and the id the replay ran; the brief fixes it.
- **One default for both modes, or one per mode.** One: `DEFAULT_MODEL` stays the single constant, as the brief says. A per-mode default would keep a model that scored 0 of 25 for `full`, a mode no step calls, and add a second constant. Consequence, stated in the header: `full`'s default moves too, and nothing measured `full` on any model.
- **How the tests pin the id.** The literal, as before. Reading it from the script would make the stub accept whatever the script sends, which is weaker than the stub is now.
- **The token figure in the workflow sentence.** Replaced with the replay's measured figures. "~10–15k tokens/call" predates the replay, whose ten Sonnet 5.5 calls read 21,043 to 54,655 input tokens (the Haiku 4.5 calls 15,691 to 41,947 on the same ranges), so it was low for real fix batches on either model.
- **The header's overhead figure.** Kept, with its date and model added: it was not re-measured on Sonnet 5.5, and the replay shows the two models count tokens differently (range 1: 37,277 against 48,976 input tokens for the same prompt).

## Cost

From the replay's per-run table (envelope `total_cost_usd`, list price): Sonnet 5.5 $1.95 over ten calls, $0.12 to $0.30 a call, mean $0.195; Haiku 4.5 $1.35, mean $0.135. So about 20 cents a fix batch against 14, 1.4 times, about 6 cents more. Constraint S7 (`docs/constraints.md`: a cost cut in the review pipeline needs a measured recall check) does not gate an increase. Constraint S2 (no new mandatory agent dispatch per pass) is not touched: the call count is unchanged.

## Invariants

- The headless call's flags do not change: no `--bare`, `--tools ""`, `--no-session-persistence`, `--strict-mcp-config`, an empty temp cwd, the envelope judged by `is_error` and `subtype` (`run_claude()` and `main()` in `scripts/lite-review.py`; the repo `CLAUDE.md`'s headless rule).
- The stub stays exact-argv: eleven arguments, each position checked (`test/lite-review-fix-drift-prompt.bats` `setup()`).
- `FINDING_RE`, the prompts, the exit codes and the output format are untouched (`test/lite-review-grammar.bats`, `test/cross-model-review-parse.bats`).
- `--model` still overrides the default.

## Prior art

The sibling unit `fix/lite-review-unparsed-rows` (757c3a42) changed the same three files for the parser fix and the `--strict-mcp-config` flag; this change follows its shape (script, its stub, the Mechanics sentence).

## Gotchas

- Failure-pattern grep: FP-211
  - FP-211 (the script dropped unparsable rows and printed `FINDINGS: NONE` over them; fixed at 757c3a42). It bears on this change only as a reminder that Sonnet 5.5 also wrote rows the parser drops (2 of its 44 in the replay); those are now printed, not lost.
- Grep run: `grep -inE 'lite-review|fix-drift|model pin|default model|DEFAULT_MODEL|stale id|pinned model|haiku|sonnet' docs/failure-patterns.md`.
- `hooks/live-verify-gate.sh` [observed]: its `enforcement` and `host_tools` patterns both start `^devcontainer-config/`. None of this branch's files match, so no `Live-verified:` or `Host-tool-tested:` trailer is owed (acceptance criterion 5).
- The old id was a dated snapshot (`...-20251001`); the new one is the undated id the model table gives as complete. Whether Anthropic can change what an undated id serves is [assumed] not to matter here: the check is advisory. Nothing records which model answered a loop's call: `findings.json` keeps the id that was asked for, the envelope's `modelUsage` showed that same undated id in the replay, and the loop's call passes no `--out`, so it writes neither file.
- The installed copy (`~/.claude/scripts/lite-review.py`) changes only at the next install, so other repos keep the old default until then. `install.sh` copies it there; its devcontainer target stages it for the image instead, and the container's `~/.claude/scripts` is a symlink to the copy in the image, so there the change also needs an image rebuild.

## Plan

1. Tests first: change the four `claude-haiku-4-5-20251001` literals in `test/lite-review-fix-drift-prompt.bats` to `claude-sonnet-5-5`. The end-to-end cases then fail (the script still sends the old id, the stub exits 64). About 4 lines.
2. `scripts/lite-review.py`: `DEFAULT_MODEL = "claude-sonnet-5-5"`; a "Model" backend note in the header (the default, both modes, why, the replay's cost); the overhead figure labelled with its date and model; the `full`-mode sentence no longer speaks of a Sonnet pass as a flag. About 15 lines. The tests go green.
3. `workflows/review-fix-loop.md`: the Mechanics sentence names Sonnet 5.5 and the replay's 0, 2 and 7 of 25, with the replay's cost in place of the old token estimate. About 5 lines.
4. Review-fix loop (`/code-review` passes), then the brief's Status line and the ready marker.

Order: 1 → 2 → 3 → 4. Tests: no new case; the existing end-to-end cases are the pin (red after step 1, green after step 2). `/pre-mortem`: not triggered (no enforcement file, under 500 lines, no trust boundary change). `/architecture-review`: not triggered (no structural change: one constant and prose).

Rollback: `git revert -m 1` of this branch's merge commit restores the old default, tests and sentence together; then re-run `install.sh` (for the devcontainer target, then rebuild the image: the linker only re-points symlinks at the copy in the image) so `~/.claude/scripts/lite-review.py` and `~/.claude/workflows/review-fix-loop.md` follow. No data, schema or state to undo.

## Files read

Last verified: 2026-12-15
scripts/lite-review.py
test/lite-review-fix-drift-prompt.bats
test/lite-review-grammar.bats
workflows/review-fix-loop.md
workflows/pr-prep.md
workflows/research-plan-implement.md
guides/cc-isolated-usage.md
hooks/live-verify-gate.sh
docs/constraints.md
docs/decisions/log.md
docs/decisions/030-lightweight-review-path.md
docs/failure-patterns.md
docs/working/research-2026-12-15-fix-drift-replay.md
docs/working/research-2026-12-15-lite-review-unparsed-rows.md
docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md
runs/fix-drift-replay-2026-12-15/

## Changes

- `scripts/lite-review.py`: `DEFAULT_MODEL = "claude-sonnet-5-5"`; a "Model" backend note in the header; `--model` gains help text, so `--help` prints the default from the constant; the overhead figure says when it was measured; the `full`-mode sentence says "a pass on another model" where it said "a Sonnet pass".
- `test/lite-review-fix-drift-prompt.bats`: the stub's expected id and the three direct stub calls (four literals, in two test cases). `rg -n 'claude-haiku-4-5' test scripts` prints nothing.
- `workflows/review-fix-loop.md`: the Mechanics sentence. `rg -n -i 'haiku' workflows skills guides scripts/lite-review.py` now matches only that sentence, the two header notes above, and the code-review skill's critic model selection section (the "Measured on haiku 4.5" note above its table, the table, and the "Never run a critic on `haiku`" rule under it; about critics, left alone as the brief says). `workflows/pr-prep.md` and `guides/cc-isolated-usage.md` name no model or cost and did not change.

## Verification

- Red, then green: after the test commit (ac72da8b) seven of the ten cases in `test/lite-review-fix-drift-prompt.bats` failed (the script sent the old id and the stub exited 64); after the script commit (e48e454c) all ten pass.
- `scripts/run-tests.sh` on `test/lite-review-fix-drift-prompt.bats`, `test/lite-review-grammar.bats`, `test/cross-model-review-parse.bats`, `test/skills/review-fix-discipline.bats`, `test/workflow-required-sections.bats`, `test/skills/code-review-factcheck-replication.bats`, `test/hermeticity-lint.bats`, `test/link-claude-home-wiring.bats`, `test/agents-gemini-sync.bats`: 132 of 132 pass at 8928aff7, and again at dad18359 after review pass 1's wording fixes.
- `scripts/hermeticity-lint --root .`: 140 files, no unstubbed network spawns.
- `scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`; the tests were not run confined.
- Not verified: a live `claude -p --model claude-sonnet-5-5` call from this branch. The brief rules one out, and the replay's ten Sonnet 5.5 calls went through this same script with `--model claude-sonnet-5-5` (all `is_error: false`, `subtype: success`), before `--strict-mcp-config` was added.

## Review

Rubric: `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md`. Reports are named there, one per review.

- Pass 1 (`/code-review --loop-pass`, full branch at 203369eb): one fact-check run, then the security, performance and api-consistency critics. No red row. Three amber rows (the workflow's token range was Sonnet 5.5's alone; the rollback line named the devcontainer linker; "thirty calls" for ten), fixed in dad18359. Fifteen green rows; those deferred or kept for the cycle are under "For the dev cycle", and the rest are closed in the rubric (fixed, or declined with the reason in the row).
- The fix-commit drift check (`scripts/lite-review.py --mode fix-drift`) was not run after the fix batch. It is a live `claude` call, and the brief rules one out. The fix batch changed wording only.
- Final confirming pass (`/code-review` with no `--loop-pass`, full branch at 30cb8387; iteration 2 of 3): three fact-check runs on identical prompts, merged (57 claims: 49 Verified, 7 Mostly accurate, 1 Unverifiable, none Incorrect or Stale; the three runs agreed on 51 of 57), then the three critics, then one more fact-check run on the seven positive claims the critics made (7 of 8 verdicts Verified by execution; the one left open is whether a call at the diff cap stays under the 600 s timeout, which nothing measured). No red and no amber row. The critics' ten findings (one Low, nine Informational) all repeat pass-1 rows. Eight new green rows: five are loose wording in this doc and the rubric, fixed in the commit after 30cb8387 (records only, no shipped file); three are notes for the cycle, listed below. The loop closed at 30cb8387.
- One departure from the code-review skill's text: the shared context block (rules, intent, diff, commit messages, enclosing files) was written once to a scratch file that every agent read first, where the skill has it pasted into each prompt. Every agent got the same bytes.

## For the dev cycle

- **Proposed addendum to decision-log row 92** (the cycle passes it on; `docs/decisions/` is the owner's): "2026-12-15: the replay this row's revisit condition names was run with the prompt unchanged and the model varied (`docs/working/research-2026-12-15-fix-drift-replay.md`, merged 6f152a30), so the condition did not fire as written (it asks for a widened prompt reporting at least 5 of the 25); on one run per model Haiku 4.5 reported 0 of the 25, Haiku 5.5 2 and Sonnet 5.5 7, and the check's default model moved from Haiku 4.5 to `claude-sonnet-5-5` (Q-470 [1]); the check stays prose only and the full passes stay."
- **Decision-log row 37** says "Haiku default" for `scripts/lite-review.py`; that is now history. The sibling unit already noted that row's flag list lacks `--strict-mcp-config`; one addendum can cover both.
- **`full` mode's default moved too.** `DEFAULT_MODEL` serves both modes. No step calls `full`, and nothing measured it on any model; the header says so. A manual `full` run now costs Sonnet 5.5 prices unless `--model` is passed.
- **Live check still owed (not a gate):** the host run the sibling unit filed (one `scripts/lite-review.py --repo . --range HEAD~1..HEAD --mode fix-drift` on the subscription, envelope `subtype: success`) now also covers the new default together with `--strict-mcp-config`. No trailer is owed: `hooks/live-verify-gate.sh` covers only `devcontainer-config/` paths.
- **Installed copies** of the script and the workflow (under the user's Claude home) follow at the next install (`install.sh`; for the devcontainer target, plus an image rebuild); until then other repos' loops run the old default.
- **One sample.** The 7 of 25 is one run per model; the replay doc lists a second replicate (about $2.10) and the brief puts it out of scope. If a later replicate lands under row 92's bar of 5, this default is the thing to revisit.
- **Roadmap.** The line "Agent: pin the fix-drift check to Sonnet 5.5" (`docs/roadmap.md`) is done by this branch.
- **Cost notes from the review** (performance review, both passes, from the replay's envelopes; none is a change this branch owes):
  - Nearly every prompt token of a call (all but about ten) is billed as a one-hour cache write (`cacheCreationEphemeral1hInputTokens`) and none is ever read back (`cacheReadInputTokens` 0 in all thirty envelopes), since each call is one shot in a fresh directory. Each Sonnet 5.5 envelope's cost is its cache-write tokens at $4 per million plus its output tokens at $10 per million (the final pass reproduced all ten to four decimals), twice the $2 list input price, so about a third of a Sonnet call (34 to 39%) pays for a cache entry nobody reads. Whether the headless CLI can skip the cache write is not known here. The host run above is the place to try it: one call with and one without, comparing `total_cost_usd`.
  - The largest measured call cost $0.30 for a diff of 94,583 characters (about 95 KB). The script accepts diffs up to 196,608 characters (`--max-diff-kb` 192, times 1024), and straight-line estimates for one that size run from about 45 to 53 cents depending on the method [estimates, not measured; pass 1's figure was 47].
  - The header's "~7.5k tokens" overhead figure is from 2026-08 on Haiku 4.5 and is labelled so. The reviewer's fit over the ten ranges suggests about 15k fixed tokens per Sonnet 5.5 call, and the final pass's same fit on the Haiku 4.5 envelopes about 10.6k, so the figure may be low on the old default too (low confidence: both include the prompt template). The same host run can measure it with an empty diff range.
- **The check runs from the branch's own checkout in this repo** (security review, pass 1): `workflows/review-fix-loop.md` says "in claude-workflows itself the script is `scripts/lite-review.py`", so a branch that edits the script runs its own edit as its drift check. Constraint H1 (`docs/constraints.md`: code that reviews a change runs from a copy the change cannot edit) has one interim exception, which names the health check (it runs the change's own `scripts/` and `test/`) and a self-merged `install.sh` reaching the host, and not this check. The check is advisory and the full review passes run from the installed skill, so the reviewer rated it informational and older than this branch. Whether H1's exception list should name it is the owner's call.
- **Which model answered is not recorded** (security and API reviews, pass 1): see the undated-id note under Gotchas. A row in `docs/reviews/override-log.md` (2026-11-20, `fix/six-still-true-rows`) kept the dated Haiku id because "the dated pin keeps the loop's fix-drift results reproducible"; this branch leaves that behind, because the replay and the model table give no dated id for Sonnet 5.5. Revisit if a dated Sonnet 5.5 id appears.
- **An older sentence in the same workflow section is loose** (final pass; fact-check and API review; not in this diff): `workflows/review-fix-loop.md:170-171` says the script is installed "by both install routes (README and the devcontainer linker)". The linker only links to the copy the image holds; `install.sh` puts it there. A reader learns where the script lives, which is true, so the reviewer rated it informational. A one-line wording follow-up, for example "by `install.sh` (README); in the devcontainer the scripts directory links to the copy in the image".
- **Timeout at the diff cap is not measured** (final pass, performance review): the slowest of the ten Sonnet 5.5 calls took 56 s against the 600 s default, and in those calls wall time follows output tokens (about 6.8 s per 1k), not input size. Whether a diff at the cap stays under the timeout is an extrapolation; the host run can settle it with one large range.
- **The model's name in prose is not tied to the constant** (final pass, fact-check): the script header ("it moved to Sonnet 5.5") and the workflow sentence ("Its default model is Sonnet 5.5") name the model in words. `--help` and the test follow `DEFAULT_MODEL`; these two sentences would go stale with no test failure if the constant changed again. Whoever changes the default next updates them, as this branch did.
- **"1.4 times" is a list-price ratio** (final pass, performance review): the call runs on the subscription, and how the subscription weighs Sonnet 5.5 against Haiku 4.5 is not measured here. The workflow sentence says "at list price".
- **`--help` prints a default for `--model` only** (API review, pass 1): `--mode`, `--max-diff-kb` and `--timeout` still print none. Left as is: the model's default is printed so the header can point at `--help` and not repeat the id.
- **`--range` reaches `git diff` with no `--end-of-options`** (security review, pass 1; older than this branch and not touched by it): `scripts/lite-review.py` runs `git diff <value>`, so a value starting with `-` would be read by git as an option. The value comes from the loop or the operator. The repo's rule (`CLAUDE.md`, Code) asks for `--` or `./` before path arguments; a revision range is not a path, and the separator git has for it is `--end-of-options`. A one-line follow-up.
