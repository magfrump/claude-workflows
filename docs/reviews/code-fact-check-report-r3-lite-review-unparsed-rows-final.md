Commit: 03d8598e

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-lite-review-unparsed-rows (claude-workflows), branch fix/lite-review-unparsed-rows
**Scope:** `git diff main...HEAD` (ac28c9f9, 98e34605, ae6c24ab, 03d8598e): scripts/lite-review.py, test/lite-review-fix-drift-prompt.bats, test/lite-review-grammar.bats, workflows/review-fix-loop.md, CLAUDE.md, docs/failure-patterns.md (FP-211), docs/working/research-2026-12-15-lite-review-unparsed-rows.md, and the four commit messages. docs/reviews/ was used only as evidence. Replicate 3 of 3.
**Checked:** 2026-12-15
**Total claims checked:** 39
**Summary:** 33 verified, 1 mostly accurate, 2 stale, 0 incorrect, 3 unverifiable

Execution artefacts (scratch, all under /tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-lite-review-unparsed-rows/fcfinal-r3/):
- **E1, replay re-parse:** `reparse.py`, `reparse.out`. It parses all 30 `raw-envelope.json` from `research/fix-drift-replay:runs/fix-drift-replay-2026-12-15/`, copied to `replay/`. Run in the worktree: `timeout 60 python3 -I reparse.py scripts/lite-review.py replay/`, exit 0, about 2026-12-15T03:45Z.
- **E2, end-to-end probes through main():** `probe/run.py`, `probe/probe.log`. The stub claude in `probe/bin/claude` accepts only the 11-argument argv ending `--no-session-persistence --strict-mcp-config`. Ten adversarial replies, exit 0, at 2026-12-15T03:51:23Z.
- **E3, test gate:** `scripts/run-tests.sh` on the six suites the research doc names, output in `tests.log`. Exit 0, 103 ok, 0 not ok, at 2026-12-15T03:50:23Z.
- **E4:** `scripts/hermeticity-lint --root .`, output in `herm.log`, exit 0. `scripts/confine-tests.sh --probe`, output in `confine.log`, exit 3.
- **E5, differential parse:** old `parse_findings` against new, output in `diffparse.log`. It covers 200,030 inputs (the replay texts plus 200,000 random seeded combinations): 0 differences. Exit 0.
- **E6, FINDING_RE timing:** `perf.log`. **E7, pin counterexample:** `pin.log`.

Hallucination-pattern log was read. The only near match is the test-count family (entries for commits 59ca38f, 37c5ea9 and f4f3fe78; see Claim 11). That claim was accurate when written, so it is stale and not a fabrication. No new pattern is logged.

---

## Claim 1a: "`--tools` does not remove account MCP connectors, `--strict-mcp-config` does" (with "`scripts/lite-review.py` does not pass it yet" dropped)

**Location:** `CLAUDE.md:10`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the deletion. The script now passes the flag, so the dropped parenthetical would have been false. Does not establish the flag's runtime effect (Claim 1b).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lite-review.py:239` reads `"--strict-mcp-config",` inside run_claude's argv list (`:230-240`, read in full). Nothing else builds a `claude` argv in that file (paraphrased — no quote available because the claim is about the absence of another call site; checked by reading the whole file).

**Evidence:** `scripts/lite-review.py:226-249`, `CLAUDE.md:10`

---

## Claim 1b: "`--strict-mcp-config` does [remove account MCP connectors]"

**Location:** `CLAUDE.md:10`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the repo's recorded observation. Does not establish a live run on the current CLI, or whether managed-policy and plugin MCP servers are also excluded.
**Legibility-target:** for-orchestrator-synthesis

The repo records a past observation: "The claude.ai MCP connector ... leaks into every fixture run, including `--tools ""`. `--strict-mcp-config` removes it. [observed]" (`docs/working/checkpoint-skill-fixtures-batch4.md:16`). Execution is required to verify the claim, and it is blocked: the brief and sandbox allow no live `claude`.

**Evidence:** `docs/working/checkpoint-skill-fixtures-batch4.md:16`

---

## Claim 2: FP-211 "2026-12-14 symptom:lite-review-dropped-numbered-finding-rows-...-printed-FINDINGS-NONE-over-replies-that-held-findings cause:fail-open fix:make-it-loud ref:docs/working/research-2026-12-15-lite-review-unparsed-rows.md"

**Location:** `docs/failure-patterns.md:353`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the vocabulary of the cause and fix fields, the existence of the ref, and the factual symptom. Does not establish that this category choice is the best one.
**Legibility-target:** for-orchestrator-synthesis

The vocabulary tables list both categories: `| 25 | \`fail-open\` | an error path, empty input or missing value was treated as success |` (`docs/failure-patterns.md:60`) and `| 2 | \`make-it-loud\` | keep the behaviour, print what it did |` (`:103`). The ref file exists. The symptom matches main's `if not findings:` → NONE (`git show main:scripts/lite-review.py`, line 250) and the replay (Claim 5).

**Evidence:** `docs/failure-patterns.md:60`, `docs/failure-patterns.md:103`, `docs/failure-patterns.md:353`

---

## Claim 3: "`parse_findings` returns `[]` as soon as the reply contains `FINDINGS: NONE` anywhere, opens a block only on a line starting with `FINDINGS:` ... `main()` prints `FINDINGS: NONE` whenever no row survived and the reply mentions FINDINGS (a reply with no mention is a PARSE FAILURE, exit 2)"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:7`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's parse_findings and main() branches. Does not establish behaviour on a null `result` (pre-existing, out of scope).
**Legibility-target:** for-orchestrator-synthesis

Main's code reads `if re.search(r"FINDINGS:\s*NONE", text): return [], True`, `if line.strip().startswith("FINDINGS:"):`, `return rows, bool(rows) or "FINDINGS" in text`, then `if not parse_ok:` → exit 2 and `if not findings:` → NONE (`git show main:scripts/lite-review.py`, parse_findings lines 3, 4, 8 and 39 of the function; main lines 247 and 250).

**Evidence:** `main:scripts/lite-review.py:145-183`, `main:scripts/lite-review.py:247-252`

---

## Claim 4: "`scripts/lite-review.py` is in neither the enforcement set nor the host-tool set (both are `devcontainer-config/` paths)"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:9`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two regexes. Does not establish other hooks' coverage.
**Legibility-target:** for-orchestrator-synthesis

The two sets are `enforcement='^devcontainer-config/(Dockerfile|...|egress/)'` (`hooks/live-verify-gate.sh:116`) and `host_tools='^devcontainer-config/(cc-exit-scan\.sh|...|cc-first-open\.sh)'` (`:124`).

**Evidence:** `hooks/live-verify-gate.sh:113-126`

---

## Claim 5: "All 30 raw envelopes ... re-parsed with the new code: 84 rows parse, 14 are counted as not parsed, 98 in all ... Two replies ... Haiku 5.5 run 9 (four rows) and Haiku 4.5 run 6 (two rows; its `findings.json` has `n_findings: 0`)"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:13`, `:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts under HEAD's `_parse` and `unparsed_rows`, the two all-dropped replies, and the stored n_findings. Does not establish the replay doc's own derivation of 98.
**Legibility-target:** for-orchestrator-synthesis

E1 output: `total parsed 84 unparsed 14 sum 98` and `NONE-over-rows replies: [('claude-haiku-4-5-20251001/run6/...', 2), ('claude-haiku-5-5/run9/...', 4)]`. The stored file has `"n_findings": 0,` (replay `claude-haiku-4-5-20251001/run6/findings.json:6`). The replay branch's own rubric says "dropped 14 of 98 model rows" (`research/fix-drift-replay:docs/reviews/code-review-rubric-2026-12-15-research-fix-drift-replay.md:34`).

**Evidence:** reparse.out; command `timeout 60 python3 -I reparse.py scripts/lite-review.py replay/`; cwd the worktree; exit 0; 2026-12-15 ~03:45Z

---

## Claim 6: Dropped shapes: "two or more locations ... or a note after the line number (`:30 (row A13)`); a row label instead of line numbers (`:C15`, `:row C12`, `:rows C3, C7`, `:find_harness comment`); four fields, no title (Haiku 4.5 run 6, both rows)"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:15-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 14 printed rows. Does not establish that the classes are exhaustive beyond this corpus.
**Legibility-target:** for-orchestrator-synthesis

The 14 rows printed in this run include `...:C15 | High |`, `...:row C12 |`, `...:rows C3, C7 |`, `scripts/lib/board-collect.sh:find_harness comment |`, `...:30 (row A13) |` and `...md:102; docs/reviews/override-log.md:957 |`. Both Haiku 4.5 run 6 rows have 3 pipes (pipe count printed per line: `3 '1. scripts/harness-feedback.py:25-28 ...'`).

**Evidence:** reparse.out (rows printed in the second E1 invocation), replay `claude-haiku-4-5-20251001/run6/raw-envelope.json`

---

## Claim 7: Option B: the header and tests make accept-spec changes need a decision-log note; "`test/cross-model-review-parse.bats` pins `FINDING_RE` byte-identical to `scripts/cross-model-review.py`"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header rule and the existence of the pin test. Does not establish that the grammar bats itself states the rule; it cites log rows 48 and 54, not the rule.
**Legibility-target:** for-orchestrator-synthesis

The pin test is `@test "FINDING_RE is byte-identical to the owner's in lite-review.py"` (`test/cross-model-review-parse.bats:24`). The header says "any change to it needs a matching note in the decision log" (`scripts/lite-review.py:65-66`).

**Evidence:** `test/cross-model-review-parse.bats:24-27`, `scripts/lite-review.py:61-66`

---

## Claim 8a: "Kept rows are the line indices `_parse` reports (`parse_findings` now wraps it; `unparsed_rows` runs it again on the same text)"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33`
**Type:** Staleness / Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the production path through main(). Does not concern direct callers of `unparsed_rows(text)` with no `kept`, for which the clause still holds.
**Legibility-target:** for-author

Since 03d8598e, main() parses once and passes the indices: `findings, parse_ok, kept = _parse(text)` / `dropped = unparsed_rows(text, kept)` (`scripts/lite-review.py:286-287`). `unparsed_rows` re-runs `_parse` only `if kept is None:` (`:220-221`). In the run that matters, `unparsed_rows` does not run the parse again. Suggested wording: "main() passes them from its one parse".

**Evidence:** `scripts/lite-review.py:198-223`, `scripts/lite-review.py:284-287`

---

## Claim 8b: "Still missed, as on main: a row above the first mention ... and a row numbered `1)` or `**1.**`; none of the 30 replay replies has either shape ... (an existing grammar test pins that such a preamble is not parsed)"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the missed shapes end to end and the replay corpus scan. Does not establish shapes outside those named.
**Legibility-target:** for-orchestrator-synthesis

E2 confirms both shapes. Case `none_above_rows` (a row, then `FINDINGS: NONE`) prints `lite-review [fix-drift]: FINDINGS: NONE`. Case `paren_and_bold` (`1)`, `**2.**`, `- `) prints the same. E1 reports `above 0 other 0` for every reply; its scan regex `^\s*(\d+\)|\*\*\d+\.|[-*] |\|)` covers `1)`, bold, bullets and tables. The grammar test is `@test "prose before the FINDINGS header is ignored, not parsed as rows"` (`test/lite-review-grammar.bats:70`).

**Evidence:** probe/probe.log, reparse.out, `test/lite-review-grammar.bats:70-78`

---

## Claim 9: Output: "`0 finding(s):` in place of `FINDINGS: NONE` when only dropped rows exist, then `lite-review [MODE]: N numbered row(s) not parsed` on its own line and the rows, stripped (verbatim in `findings.json`). `findings.json` gains `n_unparsed_rows` and `unparsed_rows`"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stdout and the findings.json keys. Does not establish anything about the raw-envelope.json content.
**Legibility-target:** for-orchestrator-synthesis

In E2 case `indented_and_unicode_digit`, findings.json holds `'   3. a.md:C1 | ...'` with its leading spaces kept, while stdout prints `  3. a.md:C1 | ...`. That output comes from `print(f"  {row.strip()}")` (`scripts/lite-review.py:331`).

**Evidence:** probe/probe.log, `scripts/lite-review.py:289-332`

---

## Claim 10: Decision log "row 37 lists the call's flags ... and now lacks `--strict-mcp-config`; row 49 records lite-review owning the grammar; row 54 says the accept spec stays pinned"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the content of the three rows. Does not establish that every reader would agree on "pinned" wording.
**Legibility-target:** for-orchestrator-synthesis

- Row 37 reads "(Haiku default, custom `--system-prompt`, `--tools ""`, empty non-repo cwd ...)", and a grep for `strict-mcp` on that line returns nothing (`docs/decisions/log.md:61`).
- Row 49 reads "`scripts/lite-review.py` owns the FINDINGS grammar" (`:72`).
- Row 54 reads "the accept spec ... unchanged ... pinned by a pipe-bearing time-bound test and an empty-path test" (`:77`).

**Evidence:** `docs/decisions/log.md:61`, `docs/decisions/log.md:72`, `docs/decisions/log.md:77`

---

## Claim 11: "`scripts/run-tests.sh` on [six suites]: 101 of 101 pass"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:57`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at HEAD. Does not establish pass status at earlier commits.
**Legibility-target:** for-author

E3 gives 103 ok, 0 not ok, exit 0. Counting `^@test` over the six files per commit gives `ac28c9f9 101`, `98e34605 102`, `ae6c24ab 102` and `03d8598e 103`. The doc's line is unchanged since ac28c9f9. Two tests were added later: the R1 bold-header case and the NUMBERED_RE pin. The line should say 103 of 103 at 03d8598e. This resembles the logged test-count patterns, but here the number was right when written.

**Evidence:** tests.log; command `timeout 500 scripts/run-tests.sh test/lite-review-fix-drift-prompt.bats test/lite-review-grammar.bats test/cross-model-review-parse.bats test/hermeticity-lint.bats test/link-claude-home-wiring.bats test/agents-gemini-sync.bats`; cwd the worktree; exit 0; 2026-12-15T03:50:23Z

---

## Claim 12: "`scripts/hermeticity-lint --root .`: 140 files, no unstubbed network spawns" and "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:58-59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both commands in this sandbox today. Does not establish confined test runs.
**Legibility-target:** for-orchestrator-synthesis

herm.log reads `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.` (exit 0). confine.log's first line is `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` (exit 3).

**Evidence:** herm.log, confine.log; cwd the worktree; ~2026-12-15T03:51Z

---

## Claim 13: Roadmap line "`scripts/lite-review.py` passes no `--strict-mcp-config`" exists; "A failure there is loud (non-JSON reply or a failed envelope makes the script exit non-zero)"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:69`
**Type:** Reference / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the roadmap line and both error exits. Does not establish what a live CLI does with the flag.
**Legibility-target:** for-orchestrator-synthesis

The roadmap line is `- **\`scripts/lite-review.py\` passes no \`--strict-mcp-config\`.**` (`docs/roadmap.md:160`). The script exits non-zero on both failures: `except json.JSONDecodeError: sys.exit(f"lite-review: claude output was not JSON ...` (`scripts/lite-review.py:247-249`) and `if env.get("is_error") or env.get("subtype") != "success": sys.exit(...)` (`:280-282`).

**Evidence:** `docs/roadmap.md:160`, `scripts/lite-review.py:245-282`

---

## Claim 14: "`FINDING_RE` still growing about 4x per doubling on a numbered line, a whitespace run, then pipes (0.77 s at 32 kB on main) ... the grammar suite's 20 s bound at 8 kB would not catch quadratic growth"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:70`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the growth ratio and the order of magnitude. The absolute seconds depend on the machine. FINDING_RE is unchanged from main (byte-identity is pinned by E3).
**Legibility-target:** for-orchestrator-synthesis

E6 gave 0.012 s, 0.044 s, 0.175 s and 0.687 s at 4, 8, 16 and 32 kB: about 4x per doubling, against the quoted 0.77 s. The test uses `timeout 20` (`test/lite-review-grammar.bats:160`) with `printf '%8000s'` (`:185`).

**Evidence:** perf.log; `timeout 120 python3 -I - scripts/lite-review.py`; exit 0; `test/lite-review-grammar.bats:159-192`

---

## Claim 15: Header: "'FINDINGS: NONE' when the reply has no numbered line at or below its first mention of FINDINGS (a reply that never mentions FINDINGS is a PARSE FAILURE, exit 2)"

**Location:** `scripts/lite-review.py:27-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the condition for the NONE status line and the parse-failure branch, including a case-sensitive "FINDINGS". Does not cover a null `result`.
**Legibility-target:** for-orchestrator-synthesis

NONE prints only under `if not findings and not dropped:` (`:318`). Every kept row matches NUMBERED_RE and sits below a `FINDINGS:` line (`:159-182`). So "no kept and no dropped" means no NUMBERED_RE line at or below `start` (`:217`), which makes the condition exact. parse_ok is false only when `"FINDINGS" in text` is false (`:191`). E2 bears both out: `lowercase_only` gives `exit 2` and `PARSE FAILURE`, and `none_above_rows` prints NONE.

**Evidence:** `scripts/lite-review.py:151-223`, `scripts/lite-review.py:315-321`, probe/probe.log

---

## Claim 16: Header: "(two locations ... each with its lines, a row label ..., a missing field, a row outside the block it reads) is not dropped in silence when it starts 'N.' at or below that first mention: after the findings, the script prints 'lite-review [MODE]: N numbered row(s) not parsed' on its own line, then those rows (stripped, with the model's own numbers; findings.json keeps them verbatim as unparsed_rows), and never prints 'FINDINGS: NONE' over them"

**Location:** `scripts/lite-review.py:29-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the status lines. Does not establish that the literal string never appears: a dropped row or description that itself contains "FINDINGS: NONE" is echoed (E2 `desc_contains_NONE`), though no NONE status line prints.
**Legibility-target:** for-orchestrator-synthesis

The output is built by `print(f"lite-review [{args.mode}]: {len(dropped)} numbered row(s) not parsed")` then `print(f"  {row.strip()}")` (`:329-331`), after the findings loop (`:323-326`). E2 bears out each named shape:
- **Two blocks or a row outside the read block:** the bats R1 case (E3).
- **Row label:** `a.md:C1`, counted.
- **Missing field:** the replay run 6 rows (E1).

`findings.json` keeps the leading whitespace, as Claim 9 showed. A `;`-joined location where only the second has lines (`a.md;b.md:3`) parses as one path (E2 `crlf`). This is consistent with the "each with its lines" qualifier.

**Evidence:** `scripts/lite-review.py:322-332`, probe/probe.log, tests.log

---

## Claim 17: Header: "the count can also hold a numbered line that is not a finding, and a row above the first mention, or numbered or marked another way ('1)', '**1.**', '- ', a table row), is still missed"

**Location:** `scripts/lite-review.py:37-39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named shapes. Does not claim an exhaustive list of missed shapes, and none is asserted.
**Legibility-target:** for-orchestrator-synthesis

E2 `prose_mention_then_list` counts `1. thing one` and `2. thing two`, which are not findings. `none_above_rows` and `paren_and_bold` print NONE. `NUMBERED_RE = re.compile(r"^\s*\d+\.")` (`:195`) cannot match `1)`, `**1.`, `- ` or `|`.

**Evidence:** `scripts/lite-review.py:195`, probe/probe.log

---

## Claim 18: Header: "The exit code stays 0 either way (Q-022: a clean lite check only means 'go on to the full review', so a new parse-failure stop would cost the tokens the check saves)"; comment "Exit 0 all the same (Q-022); the rows are printed so they are read."

**Location:** `scripts/lite-review.py:39-42`, `scripts/lite-review.py:328`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exit when rows are dropped or not. Does not concern exit 2 for a parse failure or `sys.exit` for envelope failures; both are separate paths and unchanged.
**Legibility-target:** for-orchestrator-synthesis

Both branches end `return 0` (`:321`, `:332`), and every E2 case with a FINDINGS mention exits 0. Q-022 reads "a clean lite review's only consequence is 'proceed to the full review' ... it adds a failure condition the review-fix loop must handle" (`docs/working/questions-archive.md:653-657`).

**Evidence:** `scripts/lite-review.py:315-332`, `docs/working/questions-archive.md:649-660`, probe/probe.log

---

## Claim 19: Header: "The fix-drift replay of 2026-12-15 (research/fix-drift-replay) found 14 of 98 rows dropped this way, and two replies (of four rows and two) printed as FINDINGS: NONE."

**Location:** `scripts/lite-review.py:42-44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the numbers against the replay branch. Note: the header names only the branch. The raw-reply path the brief lists (`git show research/fix-drift-replay:runs/...raw-envelope.json`) does not appear in the header or anywhere in scope, so it is not a claim of the diff. I confirmed that the path exists (30 files).
**Legibility-target:** for-orchestrator-synthesis

Same evidence as Claim 5: `total parsed 84 unparsed 14 sum 98`, with all-dropped replies of 2 and 4 rows.

**Evidence:** reparse.out, `git ls-tree -r research/fix-drift-replay -- runs/fix-drift-replay-2026-12-15/` (30 raw-envelope.json)

---

## Claim 20: Backend note "--strict-mcp-config with no --mcp-config: --tools \"\" does not remove MCP servers (the account's connectors among them), and this flag loads none."; code comment "--tools \"\" leaves MCP servers loaded; with no --mcp-config this loads none, account connectors included."

**Location:** `scripts/lite-review.py:57-58`, `scripts/lite-review.py:237-239`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the flag is passed with no `--mcp-config` (true, `:230-240`). Does not establish the runtime effect. "Loads none" is broader than the recorded observation, which covers the claude.ai connector only.
**Legibility-target:** for-orchestrator-synthesis

The argv holds no `--mcp-config` (`:230-240`, read in full). The only evidence of the effect is `docs/working/checkpoint-skill-fixtures-batch4.md:16` ("`--strict-mcp-config` removes it. [observed]"). Verifying it needs a host `claude -p --output-format stream-json --verbose --strict-mcp-config --tools ""` run, reading `mcp_servers` in the init event. That is blocked: no live claude.

**Evidence:** `scripts/lite-review.py:226-249`, `docs/working/checkpoint-skill-fixtures-batch4.md:16`

---

## Claim 21: `parse_findings` docstring "Parse the FINDINGS block; returns (findings, parse_ok)." and the public return unchanged versus main

**Location:** `scripts/lite-review.py:145-148`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers return equality over 200,030 inputs. Does not formally prove equality for all strings, though a code read agrees: the only body changes are the `kept` bookkeeping and the 3-tuple.
**Legibility-target:** for-orchestrator-synthesis

The function is `rows, parse_ok, _ = _parse(text)` / `return rows, parse_ok` (`:147-148`). E5 printed `cases 200030 differences 0` comparing main's parse_findings with HEAD's.

**Evidence:** diffparse.log; `timeout 120 python3 -I - scripts/lite-review.py lite-review-main.py.txt replay/`; exit 0; `scripts/lite-review.py:145-191`

---

## Claim 22: `_parse` docstring "parse_findings' body; also returns the indices of the lines it kept."

**Location:** `scripts/lite-review.py:152`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the indices as positions in `text.splitlines()`. Does not concern other line-splitting schemes.
**Legibility-target:** for-orchestrator-synthesis

The bookkeeping is `for i, line in enumerate(text.splitlines()):` … `kept.add(i)` (`:158`, `:182`). The function returns `rows, ..., kept` (`:191`), or `set()` on NONE (`:154`). `unparsed_rows` indexes the same `text.splitlines()` (`:216`).

**Evidence:** `scripts/lite-review.py:151-191`, `scripts/lite-review.py:216-223`

---

## Claim 23: "A numbered row: FINDING_RE's own prefix, so every parsed row is one of these."

**Location:** `scripts/lite-review.py:194-195`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the textual prefix and its match implication. Does not establish that future FINDING_RE edits keep it; see Claim 33b.
**Legibility-target:** for-orchestrator-synthesis

The two patterns are `r"^\s*\d+\.\s*(?P<path>..."` (`:133`) and `r"^\s*\d+\."` (`:195`). The first is a literal prefix of the second's superset match. IGNORECASE does not affect `\d` or `.`.

**Evidence:** `scripts/lite-review.py:132-137`, `scripts/lite-review.py:195`

---

## Claim 24: `unparsed_rows` docstring, sentence by sentence (counted from first FINDINGS mention including `**FINDINGS:**`; a preamble above is not counted, below a prose mention is; NONE anywhere → all count; kept = _parse indices, main passes them, else re-run; a valid row outside the read block counts; pipe-less lines count; "misses none that starts 'N.' at or below the first mention"; accept spec and exit code unchanged)

**Location:** `scripts/lite-review.py:199-215`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each sentence against the code and E2/E3. "Line" means a `str.splitlines()` line, which also splits on U+2028 and other separators. E2 `u2028_in_row` shows a row's tail counted as ` 2. tail`, which is consistent but surprising.
**Legibility-target:** for-orchestrator-synthesis

Each sentence against the code:
- **Start line:** `start = next((i for i, l in enumerate(lines) if "FINDINGS" in l), None)` (`:217`).
- **NONE anywhere:** `_parse` returns `set()` on NONE (`:153-154`), so everything at or after `start` counts. E2 `valid_row_in_block_plus_none_elsewhere` shows a valid row with `n_unparsed_rows=1`.
- **Prose mention:** `prose_mention_then_list` counts 2 rows.
- **Kept indices:** `if kept is None: _, _, kept = _parse(text)` (`:220-221`). `is None` correctly keeps an empty set from main.
- **Bold header:** the bats bold-header case passes (E3).
- **Misses none at or below:** filtering is only `i >= start and i not in kept and NUMBERED_RE.match(l)` (`:222-223`), so every NUMBERED_RE line at or after `start` is either kept or counted. Indented and fullwidth-digit rows count (E2 `indented_and_unicode_digit`).
- **Accept spec and exit code:** FINDING_RE is byte-identical to main (E3 pin), and the exits match Claim 18.

**Evidence:** `scripts/lite-review.py:198-223`, probe/probe.log, tests.log

---

## Claim 25: main() comment "One parse: its kept line indices tell unparsed_rows what was kept."

**Location:** `scripts/lite-review.py:285-287`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main()'s path. Does not concern other importers.
**Legibility-target:** for-orchestrator-synthesis

The code is `findings, parse_ok, kept = _parse(text)` / `dropped = unparsed_rows(text, kept)`. No other `_parse` or `parse_findings` call is in main() (paraphrased — no quote available because the claim is about absence; main() `:252-332` read in full).

**Evidence:** `scripts/lite-review.py:252-332`

---

## Claim 26: Stub comment "Strict: accepts only the argv lite-review.py's run_claude() builds (any non-empty system prompt), so a changed or extra flag ... fails here"; "--tools \"\" leaves MCP servers loaded; this one drops them (CLAUDE.md's rule)."

**Location:** `test/lite-review-fix-drift-prompt.bats:16-19`, `:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the argv strictness: argc 11, positions 0-10, any non-empty system prompt and an empty `--tools`. The "drops them" half has the same runtime caveat as Claim 20.
**Legibility-target:** for-orchestrator-synthesis

The stub checks `[ "${#args[@]}" -eq 11 ]` and `[ "${args[10]:-}" = "--strict-mcp-config" ]` (`:23`, `:32`), and E3 passes all its end-to-end cases against the real script.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:13-38`, tests.log

---

## Claim 27: "Eleven argv, so the argc check passes and the --bare in place of --no-session-persistence is what gets refused."

**Location:** `test/lite-review-fix-drift-prompt.bats:76-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that test. Does not concern other refusal positions.
**Legibility-target:** for-orchestrator-synthesis

The call has 11 arguments, with `--bare` at index 9. It asserts `*"stub claude: argv[9]=--bare"*`, and the case passes (E3).

**Evidence:** `test/lite-review-fix-drift-prompt.bats:75-80`, tests.log

---

## Claim 28: "Eleven argv again, so the missing flag (here swapped for another) is what gets refused; the end-to-end cases above pass only because the script sends it."

**Location:** `test/lite-review-fix-drift-prompt.bats:84-86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both refusals (swap gives argv[10], omission gives argc 10). Does not establish CLI behaviour.
**Legibility-target:** for-orchestrator-synthesis

The test asserts `*"stub claude: argv[10]=--mcp-config"*` and `*"unexpected argc 10"*`, and it passes (E3).

**Evidence:** `test/lite-review-fix-drift-prompt.bats:83-93`, tests.log

---

## Claim 29: "Two locations in the path field (here joined by `;`): the commonest dropped shape in the 2026-12-15 fix-drift replay, under any joiner."

**Location:** `test/lite-review-fix-drift-prompt.bats:104-105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers my classification of the 14 rows. Multi-location: 5 (Haiku 5.5 run 5 ×2, Sonnet 5.5 run 10 ×2, Haiku 5.5 run 9 row 4). Row label: 4. Note only: 3. Missing field: 2. Does not establish the classification the author used.
**Legibility-target:** for-orchestrator-synthesis

The multi-location rows include `override-log.md:80-83 and rubric C18 (line ~91)`, `...md:102; docs/reviews/override-log.md:957` and `build-loop-check.bats:1181, :1281, :1455, :1557 (cited ...)`. All three appear in the E1 row print.

**Evidence:** reparse.out row print

---

## Claim 30: "Haiku 5.5's replay run 9 shape: a note after the line number on every row."

**Location:** `test/lite-review-fix-drift-prompt.bats:123`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four run 9 rows. Row 4 also has several locations. Does not establish other runs.
**Legibility-target:** for-orchestrator-synthesis

The four run 9 rows are `:30 (row A13)`, `:87 (row C11)`, `:4 (header Scope line)` and `:1181, :1281, :1455, :1557 (cited in the rubric A11 and override-log rows)`, from the E1 row print.

**Evidence:** reparse.out row print

---

## Claim 31: "parse_findings returns no rows as soon as the text holds 'FINDINGS: NONE', and opens no block on `**FINDINGS:**`; either way the rows are not lost."

**Location:** `test/lite-review-fix-drift-prompt.bats:137-138`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows below the NONE line or bold header. Rows above them are still lost (Claim 17); the test does not claim otherwise.
**Legibility-target:** for-orchestrator-synthesis

The behaviour comes from `scripts/lite-review.py:153-154` and `:159`. The test passes (E3).

**Evidence:** `test/lite-review-fix-drift-prompt.bats:136-152`, tests.log

---

## Claim 32: "parse_findings reads only the block a plain `FINDINGS:` line opens, so row 1 here is not kept although FINDING_RE accepts it; the count is by line kept, not by whether the regex matches (R1 in docs/reviews/code-review-rubric-2026-12-15-fix-lite-review-unparsed-rows.md)."

**Location:** `test/lite-review-fix-drift-prompt.bats:155-158`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behaviour and that R1 exists with this subject. Does not concern rubric rows beyond R1.
**Legibility-target:** for-orchestrator-synthesis

The rubric row is `| R1 | \`unparsed_rows\` treats "FINDING_RE matches" as "was kept" ... | Fixed (98e34605) |` (rubric `:18`). The test passes (E3).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-fix-lite-review-unparsed-rows.md:18`, tests.log

---

## Claim 33a: Test name "NUMBERED_RE is FINDING_RE's own prefix, so every parsed row is counted as numbered" and assertion `FINDING_RE.pattern.startswith(NUMBERED_RE.pattern)`

**Location:** `test/lite-review-grammar.bats:217`, `:226`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the pin holds today and that a textual prefix implies the match. Does not establish that every widening is caught (Claim 33b).
**Legibility-target:** for-orchestrator-synthesis

The test prints `True` (E3).

**Evidence:** `test/lite-review-grammar.bats:217-230`, tests.log

---

## Claim 33b: "If the accept spec ever widens its row prefix (say to `1)`), this pin fails, so the count is widened with it instead of silently missing the new shape."

**Location:** `test/lite-review-grammar.bats:218-220`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named example `1)` (caught) and a counterexample widening (not caught). Does not survey every possible edit.
**Legibility-target:** for-author

The pin is a textual `startswith`, so it catches a widening that rewrites the prefix but not one that only appends to it. E7: `'^\\s*\\d+[.)]\\s*' pin passes: False`, but `'^\\s*\\d+\\.?\\s*(' pin passes: True` while that widened regex accepts `"1 x"` and NUMBERED_RE does not match `"1 junk"`. A malformed `1 ...` row would then go uncounted with the pin green. A tighter wording: "a widening that changes the literal prefix (say to `1)` via `[.)]`) fails this pin; one that only appends to it (`\.?`) does not."

**Evidence:** pin.log; `timeout 20 python3 -I -c ...`; exit 0; `test/lite-review-grammar.bats:217-230`

---

## Claim 34: "no tools, no MCP servers (`--strict-mcp-config`), no CLAUDE.md discovery"

**Location:** `workflows/review-fix-loop.md:152-153`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the flag being passed (true). Does not establish the runtime effect (Claim 20).
**Legibility-target:** for-orchestrator-synthesis

The flag is passed (`scripts/lite-review.py:239`). Its effect needs a live run, which is blocked: no live claude.

**Evidence:** `scripts/lite-review.py:239`, `docs/working/checkpoint-skill-fixtures-batch4.md:16`

---

## Claim 35: "A line `lite-review [fix-drift]: N numbered row(s) not parsed`, followed by the rows, usually means the model wrote findings in a shape the parser does not accept (it can also count a numbered line that is not one) ... The script then never prints `FINDINGS: NONE` (it still exits 0)."

**Location:** `workflows/review-fix-loop.md:157-161`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line text, the "usually" (all 14 replay rows are findings) and the exit. "Never prints" means the status line, as in Claim 16.
**Legibility-target:** for-orchestrator-synthesis

The evidence is the E1 row print, E2, and `scripts/lite-review.py:318`, `:329`.

**Evidence:** reparse.out, probe/probe.log, `scripts/lite-review.py:315-332`

---

## Claim 36: Commit messages (ac28c9f9, 98e34605, ae6c24ab, 03d8598e)

**Location:** commits ac28c9f9, 98e34605, ae6c24ab, 03d8598e
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each message's factual statements at its own commit. Does not concern the review reports' internal correctness.
**Legibility-target:** for-orchestrator-synthesis

- **ac28c9f9:** "prints 'lite-review: N numbered row(s) not parsed'" matched that commit's code (`print(f"lite-review: {len(dropped)} numbered row(s) not parsed")`, `git show ac28c9f9:scripts/lite-review.py:305`; the `[MODE]` prefix came in 03d8598e). "Two replies with findings printed as clean" and "14 of 98" match E1. Exit code and FINDING_RE are unchanged (E3 byte-identity pin).
- **98e34605:** "parse_findings now wraps _parse" matches `:145-148`. "Header now says two replies" matches that commit's line 39. "84 parsed, 14 counted" matches E1.
- **ae6c24ab:** "none of the 30 replay replies has one" matches E1 `above 0 other 0`. "Cites R1 in the rubric" matches Claim 32.
- **03d8598e:** C2, C4, C5, C6, C7 and C8 and security C1 map to rubric rows `:38-45` with matching subjects. "main() parses once" matches Claim 25.

**Evidence:** `git log main..HEAD`, `docs/reviews/code-review-rubric-2026-12-15-fix-lite-review-unparsed-rows.md:38-46`, reparse.out, tests.log

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 8a** (`docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33`): "`unparsed_rows` runs it again on the same text" predates 03d8598e. main() now passes `kept` from its one parse, so it should say that.
- **Claim 11** (`docs/working/research-2026-12-15-lite-review-unparsed-rows.md:57`): "101 of 101 pass" is now 103 of 103 on the same six suites, after two tests were added in 98e34605 and 03d8598e.

### Mostly Accurate
- **Claim 33b** (`test/lite-review-grammar.bats:218-220`): the pin catches a widening that rewrites the literal prefix (`[.)]`) but not one that appends to it (`\.?`). Narrow "ever widens" to match.

### Unverifiable
- **Claims 1b, 20, 34** (`CLAUDE.md:10`, `scripts/lite-review.py:57-58,237-239`, `workflows/review-fix-loop.md:152`): that `--strict-mcp-config` loads no MCP server needs one host `claude -p --output-format stream-json --verbose --strict-mcp-config --tools ""` run, reading `mcp_servers`. Execution was blocked because the sandbox has no live claude. The repo holds one prior observation covering the claude.ai connector only.

## Goal-Alignment Note

The branch's goal: rows the parser drops are no longer lost in silence, and FINDINGS: NONE never prints over them, with the exit code kept. The code meets that goal, as the docs describe it:
- The replay re-parse reproduces 84 + 14 = 98, with both all-dropped replies now reported.
- Ten adversarial end-to-end replies behaved as the header and docstring say.
- parse_findings' public return is unchanged against main over 200,030 inputs.
- The tests pass at 103 of 103.

The residue is small:
- Two stale research-doc lines (8a, 11).
- One test comment that overstates what a textual-prefix pin guarantees (33b).
- The flag's runtime effect, which is still owed a host check as the research doc already files.

Edge behaviours that are documented-consistent but worth knowing:
- A row's tail after a U+2028 separator is counted as its own numbered line.
- A row or description containing the text "FINDINGS: NONE" is echoed, while no NONE status line prints.
- `a.md;b.md:3` parses as one path.

None of these contradicts a claim.
