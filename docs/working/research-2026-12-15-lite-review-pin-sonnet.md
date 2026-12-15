# Research: the fix-drift check's default model moves to Sonnet 5.5

- **Goal**: move `scripts/lite-review.py`'s default model from `claude-haiku-4-5-20251001` to the Sonnet 5.5 id the fix-drift replay ran, with the tests that pin it and the one workflow sentence that names the model.
- **Problem framing**: the check's pinned model reported none of the 25 faults the replay scored, and the owner chose the model that reported 7. Considered and discarded: "the check's prompt is too narrow" (decision-log row 92 already answered that on 2026-12-02: the misses are in what the check detects, and the prompt stays).
- **Project state**: this branch delivers the model move the owner picked in Q-470 (the replay's merge question) · follows the replay (6f152a30) and the parser fix (757c3a42) · not blocked (cite: docs/working/research-2026-12-15-fix-drift-replay.md)
- **Task status**: in-progress (research and plan written; implementation next)

Brief: `docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md` (dispatched at 5913dbe1). Branch `feat/lite-review-pin-sonnet`. Policy: review. Workflow: research-plan-implement with no plan gate, then pr-prep's review-fix loop.

## What exists

- `scripts/lite-review.py` [observed]: one constant, `DEFAULT_MODEL`, is the `--model` default for **both** modes (`full` and `fix-drift`); `run_claude()` passes it as `--model <id>` to a headless `claude -p`. The header (which is also the `--help` text) named no default model and no cost. Its backend note "Measured overhead ~7.5k tokens vs ~33k default" dates from the script's first commit (ad33ce201, 2026-08-20, decision-log row 37), when the default was Haiku 4.5.
- `test/lite-review-fix-drift-prompt.bats` [observed]: a PATH-stub `claude` that accepts exactly eleven arguments and compares the first five with `-p --model <id> --output-format json`; three more cases call the stub directly with the id. Four literals in all. The end-to-end cases run the script with no `--model`, so they pass only when `DEFAULT_MODEL` equals the stub's id: that is the pin.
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
- The old id was a dated snapshot (`...-20251001`); the new one is the undated id the model table gives as complete. Whether Anthropic can change what an undated id serves is [assumed] not to matter here: the check is advisory and each envelope's `modelUsage` names the model that answered.
- The installed copy (`~/.claude/scripts/lite-review.py`, copied by both install routes) changes only at the next install, so other repos keep the old default until then.

## Plan

1. Tests first: change the four `claude-haiku-4-5-20251001` literals in `test/lite-review-fix-drift-prompt.bats` to `claude-sonnet-5-5`. The end-to-end cases then fail (the script still sends the old id, the stub exits 64). About 4 lines.
2. `scripts/lite-review.py`: `DEFAULT_MODEL = "claude-sonnet-5-5"`; a "Model" backend note in the header (the default, both modes, why, the replay's cost); the overhead figure labelled with its date and model; the `full`-mode sentence no longer speaks of a Sonnet pass as a flag. About 15 lines. The tests go green.
3. `workflows/review-fix-loop.md`: the Mechanics sentence names Sonnet 5.5 and the replay's 0, 2 and 7 of 25, with the replay's cost in place of the old token estimate. About 5 lines.
4. Review-fix loop (`/code-review` passes), then the brief's Status line and the ready marker.

Order: 1 → 2 → 3 → 4. Tests: no new case; the existing end-to-end cases are the pin (red after step 1, green after step 2). `/pre-mortem`: not triggered (no enforcement file, under 500 lines, no trust boundary change). `/architecture-review`: not triggered (no structural change: one constant and prose).

Rollback: `git revert -m 1` of this branch's merge commit restores the old default, tests and sentence together; then re-run the install (`install.sh` or the devcontainer linker) so `~/.claude/scripts/lite-review.py` and `~/.claude/workflows/review-fix-loop.md` follow. No data, schema or state to undo.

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

## Verification

(filled in after implementation)

## For the dev cycle

(filled in after implementation)
