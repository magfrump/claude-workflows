# Research: lite-review reports the rows it cannot parse, and passes --strict-mcp-config

Brief: `docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md` (dispatched at 1acce182). Branch `fix/lite-review-unparsed-rows`. Workflow: research-plan-implement, no plan gate, then pr-prep's review-fix loop.

## What the code did

- `scripts/lite-review.py` `parse_findings` returns `[]` as soon as the reply contains `FINDINGS: NONE` anywhere, opens a block only on a line starting with `FINDINGS:` (not `**FINDINGS:**`), and keeps only rows `FINDING_RE` matches. Anything else is dropped without a word, and `main()` prints `FINDINGS: NONE` whenever no row survived and the reply mentions FINDINGS (a reply with no mention is a PARSE FAILURE, exit 2).
- The headless call passed `--tools ""` but not `--strict-mcp-config`, so MCP servers (account connectors included) stayed loaded; `CLAUDE.md` said so ("does not pass it yet").
- `hooks/live-verify-gate.sh`: `scripts/lite-review.py` is in neither the enforcement set nor the host-tool set (both are `devcontainer-config/` paths), so no `Live-verified:` trailer is needed (acceptance criterion 5).

## The replay's dropped rows

All 30 raw envelopes from `research/fix-drift-replay:runs/fix-drift-replay-2026-12-15/` were re-parsed with the new code: 84 rows parse, 14 are counted as not parsed, 98 in all, matching the replay doc's count exactly. Shapes:

- two or more locations in the path field (`a.md:102; b.md:957`, `... and rubric C18 (line ~91)`), or a note after the line number (`:30 (row A13)`);
- a row label instead of line numbers (`:C15`, `:row C12`, `:rows C3, C7`, `:find_harness comment`);
- four fields, no title (Haiku 4.5 run 6, both rows).

Two replies, not one, printed `FINDINGS: NONE` over rows: Haiku 5.5 run 9 (four rows) and Haiku 4.5 run 6 (two rows; its `findings.json` has `n_findings: 0`). With this change neither would.

## Design choices

**How to handle the dropped shapes (3 options; divergent design, Path A).** Seeded with constraints H2 (fail loudly), S3 (one source of truth per grammar), S8 (small units) and the brief's "accept the common ones if that stays simple".

| Option | What it means | Fails |
|---|---|---|
| A. Count and print, accept spec unchanged | numbered rows the parser did not keep are counted, printed, recorded in `findings.json` | nothing; recovers 0 rows as structured findings but loses none |
| B. Widen `FINDING_RE` | accept `;`-joined locations, labels and notes in the location field | the header and `test/lite-review-grammar.bats` make any accept-spec change need a decision-log note, and `docs/decisions/` is out of this brief's scope; `test/cross-model-review-parse.bats` pins `FINDING_RE` byte-identical to `scripts/cross-model-review.py`, also out of scope |
| C. A second, looser fallback regex in `parse_findings` | `FINDING_RE` unchanged, a second pattern catches the rest | changes the effective accept spec all the same (same log-note need), and a second grammar is what S3 rules out |

A dominates: it is the only option inside scope, and it already satisfies H2 for the case that matters (nothing the model wrote is lost to the reader). Widening the grammar is filed below for the cycle.

**What counts as a numbered row (one-line note).** A line matching `FINDING_RE`'s own prefix (`^\s*\d+\.`), from the first line that mentions `FINDINGS` onward, that `parse_findings` did not keep. Kept rows are the line indices `_parse` reports (`parse_findings` now wraps it; `main()` parses once and passes them to `unparsed_rows`, which re-runs `_parse` only when called without them), not every line `FINDING_RE` accepts: when some row parsed, the first version excluded every line `FINDING_RE` accepts, which silently lost a valid row under `**FINDINGS:**` above a later `FINDINGS:` block that parses a row (review pass 1, R1). Still missed, as on main: a row above the first mention of FINDINGS (for example above a `FINDINGS: NONE` line) and a row numbered or marked another way (`1)`, `**1.**`, a `- ` bullet, a table row); none of the 30 replay replies has any of these shapes. A numbered list above any mention of FINDINGS is not counted (an existing grammar test pins that such a preamble is not parsed); one below a mention in prose is. A pipe-less numbered line counts too: over-reporting costs a printed line, under-reporting is the bug.

**Exit code and output (one-line note).** Exit stays 0 (Q-022: the owner chose to skip unparsed rows rather than fail the block, because a clean lite check only means "go on to the full review"). Output: the usual `N finding(s):` line (with `0 finding(s):` in place of `FINDINGS: NONE` when only dropped rows exist), then `lite-review [MODE]: N numbered row(s) not parsed` on its own line and the rows, stripped (verbatim in `findings.json`). `findings.json` gains `n_unparsed_rows` and `unparsed_rows` (the `n_<list>` pairing of `n_findings`).

**The flag (one-line note).** `--strict-mcp-config` with no `--mcp-config` loads no MCP server; appended last, every other flag unchanged (no `--bare`, `--tools ""`, empty cwd, envelope judged by `is_error`/`subtype`). `DEFAULT_MODEL` unchanged (Q-470, the owner's model-pin question, decides it).

## Gotchas

- Failure-pattern grep: FP-074, FP-126
  - FP-074 (null content parsed as a clean `FINDINGS: NONE`): the same family, a reply read as clean when it was not; this change closes the dropped-row route to it.
  - FP-126 (tests silently counting zero findings still passing): why the new tests assert the count line and the absence of `FINDINGS: NONE`, not only exit 0.
- `FINDINGS: NONE` short-circuits `parse_findings`, so a reply holding that line and rows was read as clean; `unparsed_rows` counts those rows.
- The test stub is exact-argv: it now requires 11 arguments with `--strict-mcp-config` last, and a test pins that it refuses the 10-argument call.

## Docs

- `scripts/lite-review.py` header (an "Output:" paragraph, a backend note on the flag); the usage text is the header (`argparse` description).
- `workflows/review-fix-loop.md` § Fix-commit drift check: the flag in the mechanics line, and how to read the not-parsed line.
- `CLAUDE.md`: dropped "(`scripts/lite-review.py` does not pass it yet)", which this change makes false.
- `workflows/pr-prep.md` points to the review-fix-loop section and needed no change; `guides/cc-isolated-usage.md:234` describes the script's empty cwd (still true) and was left alone.
- `docs/decisions/log.md` (left alone, as the brief asks): row 37 lists the call's flags (Haiku default, `--system-prompt`, `--tools ""`, empty cwd) and now lacks `--strict-mcp-config`; row 49 records lite-review owning the grammar; row 54 says the accept spec stays pinned. This change does not alter the accept spec, so no row is owed for it; row 37's flag list is now incomplete.

## Verification

- `scripts/run-tests.sh` on `test/lite-review-fix-drift-prompt.bats`, `test/lite-review-grammar.bats`, `test/cross-model-review-parse.bats`, `test/hermeticity-lint.bats`, `test/link-claude-home-wiring.bats`, `test/agents-gemini-sync.bats`: 101 of 101 pass at ac28c9f9; at 03d8598e, with the R1 case and the NUMBERED_RE pin added, 103 of 103 (the final fact-check replicates' runs).
- `scripts/hermeticity-lint --root .`: 140 files, no unstubbed network spawns.
- `scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`; the tests were not run confined.
- Replay re-parse: 84 parsed + 14 counted = 98, as above.
- Not verified: a live `claude -p` run with `--strict-mcp-config` (the sandbox has no live `claude` for tests; constraint H3). The flag's effect is taken from `CLAUDE.md`'s statement.

## For the dev cycle

- **Live check owed (not a gate):** one host run of `scripts/lite-review.py --repo . --range HEAD~1..HEAD --mode fix-drift` on the subscription, to see that the call with `--strict-mcp-config` still succeeds (envelope `subtype: success`) and lists no MCP tools. `hooks/live-verify-gate.sh` does not cover this file, so no trailer was added; it can ride with the run that answers Q-470 (the model pin), as the replay doc suggested.
- **Follow-up unit:** accepting the common dropped shapes (`;`-joined locations, notes after the line number, row labels) is an accept-spec change. It needs a decision-log row (the header's rule, row 49/54's regime) and either a matching change in `scripts/cross-model-review.py` or dropping that byte-identity pin. Rows are no longer lost meanwhile, only reported unstructured.
- **Decision log row 37** lists the call's flags and now lacks `--strict-mcp-config`; the cycle may want a one-line addendum (out of this brief's scope).
- FP-211 added to `docs/failure-patterns.md` for the fix commit.
- **Roadmap line about this flag** (`docs/roadmap.md`, "`scripts/lite-review.py` passes no `--strict-mcp-config`") asked for a live auth check before the flag; this branch adds the flag first and files the check above. A failure there is loud (non-JSON reply or a failed envelope makes the script exit non-zero), never a silent `FINDINGS: NONE`. The roadmap line can be retired once the host run passes. The security review suggests the cheapest host check: one `claude -p --output-format stream-json --verbose --strict-mcp-config --tools ""` call, reading `mcp_servers` in its `system/init` event (it also shows whether managed-policy and plugin MCP servers stay out).
- **Pre-existing, not this diff:** the performance review measured `FINDING_RE` still growing about 4x per doubling on a numbered line, a whitespace run, then pipes (0.77 s at 32 kB on main); the B2 fix (decision-log row 54) took it from cubic to quadratic, and the grammar suite's 20 s bound at 8 kB would not catch quadratic growth. A possessive `\s*+` after `\d+\.` (Python 3.11+) or a growth-ratio test would close it; it is an accept-spec-adjacent change for its own unit.
