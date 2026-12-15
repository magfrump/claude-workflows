Commit: 03d8598e

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-lite-review-unparsed-rows (branch fix/lite-review-unparsed-rows)
**Scope:** `git diff main...HEAD` (commits ac28c9f9, 98e34605, ae6c24ab, 03d8598e), docs/reviews/ skipped except as evidence for review-result claims. Replicate 1 of 3 (final confirming pass).
**Checked:** 2026-12-15 (UTC)
**Total claims checked:** 41
**Summary:** 33 verified, 3 mostly accurate, 2 stale, 0 incorrect, 3 unverifiable

Execution logs are all in `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-lite-review-unparsed-rows/fcfinal-r1/` (from here on, `$R`). Each starts with a UTC timestamp line. All probes ran under `timeout`, used a strict PATH stub for `claude` (it refuses anything but 11 argv ending in `--strict-mcp-config`), and all had exited before this report. No network was used and no live `claude` ran.
- `$R/replay-out.txt`: `python3 replay.py $WT` re-parses all 30 replay envelopes from `research/fix-drift-replay` with the branch's `_parse`/`unparsed_rows`. Exit 0.
- `$R/probe-out.txt`: `python3 probe.py $R $WT` sends 12 adversarial replies end to end through `main()` with the stub `claude` (cwd `$R`). Exit 0.
- `$R/diffparse-out.txt`: `python3 diffparse.py lr_main.py.txt $WT/scripts/lite-review.py` compares main's and the branch's `parse_findings` on 200k random texts. Exit 0.
- `$R/pin-out.txt`: `python3 pin.py` checks what the NUMBERED_RE prefix pin catches. Exit 0.
- `$R/bats.txt` and `$R/suite-out.txt`: bats on the two lite-review suites (26/26), then on the six suites the research doc names (103/103), cwd = worktree. Exit 0.
- `$R/lint-out.txt`: `scripts/hermeticity-lint --root .`, exit 0. `$R/confine-out.txt`: `scripts/confine-tests.sh --probe`, exit 3.
- `$R/perf-out.txt`: `python3 perf.py lr_main.py.txt` times main's `parse_findings` at 8, 16 and 32 kB. Exit 0.
- `$R/shapes-out.txt`: `python3 shapes.py $WT` greps the 30 replay replies for `1)`, `**1.**`, bullet or table rows, and numbered rows above the first FINDINGS mention. Exit 0.

The log in `docs/reviews/hallucination-patterns.md` was read and compared. No claim matches a logged fabrication. Claims 11 and 12 (a stale test count) resemble the logged "test count claimed in a commit/doc" family, but they are point-in-time and not fabricated.

---

## Claim 1: CLAUDE.md drops "(`scripts/lite-review.py` does not pass it yet)"

**Location:** `CLAUDE.md:10`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the removed parenthetical is now false because the script passes the flag. Does not establish the flag's runtime effect (Claim 26).
**Legibility-target:** for-orchestrator-synthesis

The script now sends the flag: `"--strict-mcp-config",` at `scripts/lite-review.py:239`, inside the argv list of `run_claude()` (`:226-249`, read in full).

**Evidence:** `scripts/lite-review.py:226-249`, `CLAUDE.md:10`

---

## Claim 2: "`--tools` does not remove account MCP connectors, `--strict-mcp-config` does"

**Location:** `CLAUDE.md:10`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the repo records an observation saying this. Does not establish current CLI behavior, or whether managed-policy or plugin MCP servers also stay out.
**Legibility-target:** for-orchestrator-synthesis

The repo records it as observed: "The claude.ai MCP connector (Claude Docs create/update/delete) leaks into every fixture run, including `--tools ""`. `--strict-mcp-config` removes it. [observed]" (`docs/working/checkpoint-skill-fixtures-batch4.md:16`). Execution was required but blocked: there is no live `claude` in the sandbox. To verify it, run one host call `claude -p --output-format stream-json --verbose --strict-mcp-config --tools ""` and read `mcp_servers` in the `system/init` event.

**Evidence:** `docs/working/checkpoint-skill-fixtures-batch4.md:16`

---

## Claim 3: FP-211 entry (date, symptom, cause, fix, ref)

**Location:** `docs/failure-patterns.md:353`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the grammar, the vocabulary membership, the ref target and the symptom's truth. Does not judge whether the category choice is the best one.
**Legibility-target:** for-orchestrator-synthesis

- **Grammar:** the entry follows the format at `docs/failure-patterns.md:19`.
- **Vocabulary:** `fail-open` is in the cause vocabulary (`:60`, "an error path, empty input or missing value was treated as success"), and `make-it-loud` is in the fix vocabulary (`:103`, "keep the behaviour, print what it did").
- **Ref:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md` exists.
- **Date:** 2026-12-14 matches the first commit's local date (`Mon Dec 14 19:29:09 2026 -0800`).
- **Symptom:** on main, two replay replies with rows printed NONE (Claim 6, executed).

**Evidence:** `docs/failure-patterns.md:19,60,103,353`

---

## Claim 4: Research doc, "What the code did" (main's behavior)

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:7`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's `parse_findings` and main's print and exit branches. Does not cover main's other paths (empty diff, oversized diff).
**Legibility-target:** for-orchestrator-synthesis

Main's `parse_findings` short-circuits on `re.search(r"FINDINGS:\s*NONE", text)`, opens a block on `line.strip().startswith("FINDINGS:")`, and returns `rows, bool(rows) or "FINDINGS" in text`. Main's `main()` has `if not findings:` then prints NONE, after the `if not parse_ok: ... return 2` check. Both are seen in the `git diff main...HEAD` hunks for `scripts/lite-review.py` (the `-` lines).

**Evidence:** `git show main:scripts/lite-review.py` (parse_findings, main)

---

## Claim 5: "`scripts/lite-review.py` is in neither the enforcement set nor the host-tool set (both are `devcontainer-config/` paths)"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:9`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two regexes. Does not establish other gates.
**Legibility-target:** for-orchestrator-synthesis

The enforcement set is `enforcement='^devcontainer-config/(Dockerfile|...|egress/)'` (`hooks/live-verify-gate.sh:116`) and the host-tool set is `host_tools='^devcontainer-config/(cc-exit-scan\.sh|...)'` (`:124`). Both are anchored at `devcontainer-config/`, so neither matches `scripts/lite-review.py`.

**Evidence:** `hooks/live-verify-gate.sh:113-126`

---

## Claim 6: Replay counts (30 envelopes, 84 parse, 14 counted, 98; two replies of four and two rows printed NONE)

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:13,19`; also `scripts/lite-review.py:42-44` and commit ac28c9f9
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the re-parse of the 30 `raw-envelope.json` results on `research/fix-drift-replay` (02b0d490) with the branch code. Does not establish the replay's other measurements.
**Legibility-target:** for-orchestrator-synthesis

The re-parse printed `total parsed 84 dropped 14 sum 98`. The rows in Haiku 5.5 run 9 (4) and Haiku 4.5 run 6 (2) are all dropped, and the old `n_findings` for both is 0. The replay doc also says "14 numbered rows were dropped" (research/fix-drift-replay:`docs/working/research-2026-12-15-fix-drift-replay.md:99`) and "14 of 98" (`:159`). The raw-reply path in the header resolves.

**Evidence:** `$R/replay-out.txt` (command `timeout 120 python3 replay.py $WT`, cwd `$R`, exit 0, 2026-12-15T03:50Z)

---

## Claim 7: Dropped shapes list (two or more locations or a note after the line number; a row label; four fields, no title, Haiku 4.5 run 6)

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:15-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 14 dropped rows. Does not establish shapes outside the replay.
**Legibility-target:** for-orchestrator-synthesis

The dropped rows include:
- `...override-log.md:80-83 and rubric C18 (line ~91)` and `...:102; docs/reviews/override-log.md...` (several locations);
- `...:30 (row A13)` (a note after the line number);
- `:C15`, `:row C12`, `:rows C3, C7`, `:find_harness comment` (row labels);
- Haiku 4.5 run 6, whose two rows have four fields each, for example `1. scripts/harness-feedback.py:25-28 | Low | unverified claim | Module docstring claims ...` with no title.

**Evidence:** `$R/replay-out.txt`

---

## Claim 8: "`test/cross-model-review-parse.bats` pins `FINDING_RE` byte-identical to `scripts/cross-model-review.py`"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:28`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the test exists and passes. Does not reconcile decision-log row 54's "no longer byte-identical" wording, which predates this branch.
**Legibility-target:** for-orchestrator-synthesis

The test is `@test "FINDING_RE is byte-identical to the owner's in lite-review.py"` (`test/cross-model-review-parse.bats:24`), with `[ "$own" = "$copy" ]`. It passed in the suite run.

**Evidence:** `test/cross-model-review-parse.bats:24-29`, `$R/suite-out.txt`

---

## Claim 9: "Kept rows are the line indices `_parse` reports (`parse_findings` now wraps it; `unparsed_rows` runs it again on the same text)"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33`
**Type:** Architectural
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the call path in `main()` at HEAD. Does not cover other callers of `unparsed_rows` (none exist in the repo besides `main()`).
**Legibility-target:** for-author

Since 03d8598e, `main()` parses once and passes the indices: `findings, parse_ok, kept = _parse(text)` and then `dropped = unparsed_rows(text, kept)` (`scripts/lite-review.py:286-287`). `unparsed_rows` runs `_parse` only `if kept is None:` (`:220-221`). The parenthetical describes 98e34605's two-parse design. 03d8598e changed this paragraph's neighbour (`:35`) but not this sentence. A precise version would be: "main() passes them from its one parse; unparsed_rows re-runs `_parse` only when called without them".

**Evidence:** `scripts/lite-review.py:198-223,284-287`; `git diff ae6c24ab 03d8598e -- docs/working/research-...md`

---

## Claim 10: Still missed: a row above the first mention, or numbered `1)`/`**1.**`; "none of the 30 replay replies has either shape"; "an existing grammar test pins that such a preamble is not parsed"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these shapes end to end and the replay grep. Does not establish shapes not named.
**Legibility-target:** for-orchestrator-synthesis

- **Missed shapes, end to end:** `paren_numbered`, `bold_numbered` and `row_above_NONE` each print `FINDINGS: NONE` with `n_unparsed=0`.
- **Replay grep:** the grep across the replay replies found `hits 0`.
- **Preamble test:** `@test "prose before the FINDINGS header is ignored, not parsed as rows"` exists (`test/lite-review-grammar.bats:70-78`).

**Evidence:** `$R/probe-out.txt`, `$R/shapes-out.txt`, `test/lite-review-grammar.bats:70-78`

---

## Claim 11: "`scripts/run-tests.sh` on [six suites]: 101 of 101 pass"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:57`
**Type:** Configuration
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of `@test` in the six suites at each commit and a HEAD run. Does not establish that the run was done through `scripts/run-tests.sh` (bats was run directly here).
**Legibility-target:** for-author

The six suites hold 101 tests at ac28c9f9 (when the line was written, per `git log -S'101 of 101'`), 102 at 98e34605 and 103 at 03d8598e. The HEAD run gives `1..103`, all ok. The line should read 103 of 103, or say it is as of ac28c9f9.

**Evidence:** `$R/suite-out.txt` (command `timeout 500 bats <six files>`, cwd worktree, exit 0, 2026-12-15T03:51Z)

---

## Claim 12: hermeticity-lint "140 files, no unstubbed network spawns"; confine-tests `--probe` "exit 3, first line ..."

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:58-59`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both commands at HEAD in this sandbox.
**Legibility-target:** for-orchestrator-synthesis

The lint prints `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.` and exits 0. The probe exits 3 and its first line is `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`

**Evidence:** `$R/lint-out.txt`, `$R/confine-out.txt`

---

## Claim 13: Decision-log rows 37 / 49 / 54 as described

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:53,67`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three rows' content. "Row 54 says the accept spec stays pinned" is read as row 54 stating that the accept set is unchanged and test-pinned.
**Legibility-target:** for-orchestrator-synthesis

- **Row 37** lists "Haiku default, custom `--system-prompt`, `--tools ""`, empty non-repo cwd" and has no `--strict-mcp-config` (`docs/decisions/log.md:61`).
- **Row 49:** "`scripts/lite-review.py` owns the FINDINGS grammar" (`:72`).
- **Row 54:** "A performance fix, not a grammar change: the accept spec ... unchanged ... pinned by a pipe-bearing time-bound test and an empty-path test" (`:77`).

**Evidence:** `docs/decisions/log.md:61,72,77`

---

## Claim 14: Roadmap line and the security review's suggested host check

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:69`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the cited roadmap line and security-review text exist. It also covers the "failure is loud" claim for the non-JSON and failed-envelope paths.
**Legibility-target:** for-orchestrator-synthesis

- **Roadmap:** `docs/roadmap.md:160` has "`scripts/lite-review.py` passes no `--strict-mcp-config`" and the precondition "after a live check that subscription auth still works with it".
- **Security review:** it suggests "one `claude -p --output-format stream-json --verbose --strict-mcp-config --tools ""` run, reading `mcp_servers` from the `system/init` event" (`docs/reviews/security-review-2026-12-15-lite-review-unparsed-rows.md:75`).
- **Failure is loud:** both failure paths exit non-zero via `sys.exit(f"lite-review: claude output was not JSON ...")` (`scripts/lite-review.py:248`) and `sys.exit(f"lite-review: call failed: ...")` (`:281`).

**Evidence:** `docs/roadmap.md:160`, security review `:75`, `scripts/lite-review.py:245-282`

---

## Claim 15: FINDING_RE "about 4x per doubling ... (0.77 s at 32 kB on main)"; "the grammar suite's 20 s bound at 8 kB"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:70`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the growth ratio on main and this sandbox's timing. Does not establish the timing on other hardware.
**Legibility-target:** for-orchestrator-synthesis

- **This run:** main measured `8 kB 0.044 s`, `16 kB 0.171 s`, `32 kB 0.698 s`, which is about 4x per doubling.
- **Source of the quoted number:** the performance review measured 0.765 s at 32 kB (`docs/reviews/performance-review-...md:41`).
- **20 s bound:** `timeout 20 python3 - ...` (`test/lite-review-grammar.bats:160`) with an 8000-space input (`:185`).

**Evidence:** `$R/perf-out.txt` (command `timeout 200 python3 perf.py lr_main.py.txt`, cwd `$R`, exit 0, 2026-12-15T03:51Z), `test/lite-review-grammar.bats:160,183-190`

---

## Claim 16: Header, when "FINDINGS: NONE" prints: "when the reply has no numbered line at or below its first mention of FINDINGS (a reply that never mentions FINDINGS is a PARSE FAILURE, exit 2)"

**Location:** `scripts/lite-review.py:27-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `main()`'s print branches (`:315-332`) for successful envelopes. Does not cover the empty-diff, oversized-diff or failed-envelope exits, which print other things.
**Legibility-target:** for-orchestrator-synthesis

NONE prints only `if not findings and not dropped:` (`:318`), after `if not parse_ok: ... return 2` (`:315-317`). This matches the header's condition exactly, for three reasons:
- every kept line is at or below `start`, because a block opens only on a line containing `FINDINGS:`;
- every kept line matches NUMBERED_RE (Claim 24);
- `dropped` is every other numbered line from `start` (`:222-223`).

Probes agree: `lowercase_only` gives exit 2 with `PARSE FAILURE`, and `paren_numbered` prints NONE.

**Evidence:** `scripts/lite-review.py:151-191,216-223,315-332`, `$R/probe-out.txt`

---

## Claim 17: Header, which rows are not kept: "two locations in the path field each with its lines, a row label in place of line numbers, a missing field, a row outside the block it reads"

**Location:** `scripts/lite-review.py:29-32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four shapes against FINDING_RE (`:132-137`) and `_parse`'s block logic. The list is illustrative, not exhaustive.
**Legibility-target:** for-orchestrator-synthesis

The path group `[^|:\s][^|:]*?` excludes `:`, and the lines group is `[\d\-, ]+` followed by `\s*\|`. So a `;`, a second `:`, a label or a parenthetical after the line numbers fails the match (`:133`). Rows need four pipes. The replay probe (Claim 7) and the end-to-end probes `crlf` (`g.md:2; h.md:3`) and `indented_numbered` (`g.md:a`) show each shape dropped. The bats R1 case covers a row outside the block.

**Evidence:** `scripts/lite-review.py:132-137,151-191`, `$R/probe-out.txt`, `$R/replay-out.txt`

---

## Claim 18: Header, output layout: "after the findings ... prints 'lite-review [MODE]: N numbered row(s) not parsed' on its own line, then those rows (stripped, with the model's own numbers; findings.json keeps them verbatim as unparsed_rows)"

**Location:** `scripts/lite-review.py:32-35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the print order and text and the JSON fields. "Verbatim" means one `str.splitlines()` line: a reply row that holds U+2028 or another splitlines separator is stored as two entries, not one verbatim row.
**Legibility-target:** for-orchestrator-synthesis

The status line is printed by `print(f"lite-review [{args.mode}]: {len(dropped)} numbered row(s) not parsed")` and each row by `print(f"  {row.strip()}")` (`:329-331`), after the findings loop (`:323-326`). The record has `"n_unparsed_rows": len(dropped), "unparsed_rows": dropped` (`:297-298`). Probe `indented_numbered` stores `'   7. g.md:a ...'` unstripped in the JSON and prints it stripped. Probe `u2028_in_row` splits one physical row into a kept row and `' 2. tail'`.

**Evidence:** `scripts/lite-review.py:289-332`, `$R/probe-out.txt`

---

## Claim 19: Header, "never prints 'FINDINGS: NONE' over them"

**Location:** `scripts/lite-review.py:35-36`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the NONE status line. A dropped row whose own text is `FINDINGS: NONE` is still echoed as a row line.
**Legibility-target:** for-orchestrator-synthesis

The NONE branch requires `not dropped` (`:318`). In probe `row_says_NONE` (`1. FINDINGS: NONE` under `FINDINGS:`), the script printed `0 finding(s):` and `1 numbered row(s) not parsed`, followed by the row `  1. FINDINGS: NONE`. That row is an echo of the reply, not the status line.

**Evidence:** `scripts/lite-review.py:318-331`, `$R/probe-out.txt`

---

## Claim 20: Header, limits: "the count can also hold a numbered line that is not a finding, and a row above the first mention, or numbered or marked another way ('1)', '**1.**', '- ', a table row), is still missed"

**Location:** `scripts/lite-review.py:37-39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the named shapes.
**Legibility-target:** for-orchestrator-synthesis

NUMBERED_RE is `^\s*\d+\.` (`:195`), which does not match `1)`, `**1.**`, `- ` or `|`. Probes:
- `prose_mention_then_block` counts `1. step one`, a numbered line that is not a finding;
- `paren_numbered`, `bold_numbered` and `row_above_NONE` print NONE.

**Evidence:** `scripts/lite-review.py:195,216-223`, `$R/probe-out.txt`

---

## Claim 21: Header, "The exit code stays 0 either way (Q-022: ...)"

**Location:** `scripts/lite-review.py:39-42`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exit codes with and without dropped rows when `parse_ok`. Q-022's rationale is checked against the archive entry.
**Legibility-target:** for-orchestrator-synthesis

Both branches `return 0` (`:321,332`), and every probe with dropped rows exited 0. Q-022's answer says "a clean lite review's only consequence is 'proceed to the full review'", and that [1] "adds a failure condition the review-fix loop must handle, and that loop is the only thing lite review exists to make cheaper" (`docs/working/questions-archive.md:653-658`).

**Evidence:** `scripts/lite-review.py:315-332`, `docs/working/questions-archive.md:649-658`, `$R/probe-out.txt`

---

## Claim 22: Header, the replay numbers (14 of 98; two replies of four rows and two)

**Location:** `scripts/lite-review.py:42-44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 6.
**Legibility-target:** for-orchestrator-synthesis

The executed re-parse gave 84 parsed and 14 counted, and the two replies that printed NONE on main held 4 and 2 rows, all dropped (paraphrased — no quote available because the evidence is probe output, quoted in Claim 6).

**Evidence:** `$R/replay-out.txt`

---

## Claim 23: Backend note, "--strict-mcp-config with no --mcp-config: --tools "" does not remove MCP servers (the account's connectors among them), and this flag loads none"

**Location:** `scripts/lite-review.py:57-58`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that no `--mcp-config` is passed and that the repo records the observation. Does not establish CLI behavior (no live `claude`).
**Legibility-target:** for-orchestrator-synthesis

The argv at `:230-240` has no `--mcp-config`. The effect matches the observation at `docs/working/checkpoint-skill-fixtures-batch4.md:16` (quoted in Claim 2). Execution was required but blocked: there is no live `claude`.

**Evidence:** `scripts/lite-review.py:226-249`, `docs/working/checkpoint-skill-fixtures-batch4.md:16`

---

## Claim 24: NUMBERED_RE comment, "FINDING_RE's own prefix, so every parsed row is one of these"

**Location:** `scripts/lite-review.py:194`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the current FINDING_RE. Does not cover future edits (see Claim 41).
**Legibility-target:** for-orchestrator-synthesis

FINDING_RE begins `r"^\s*\d+\.\s*(?P<path>..."` (`:133`) and NUMBERED_RE is `r"^\s*\d+\."` (`:195`). The prefix carries no quantifier or alternation, so any FINDING_RE match also matches NUMBERED_RE.

**Evidence:** `scripts/lite-review.py:132-137,195`

---

## Claim 25: parse_findings' public return is unchanged vs main; docstring "returns (findings, parse_ok)"

**Location:** `scripts/lite-review.py:145-148`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 200k random texts built from FINDINGS/row/pipe/newline atoms, plus a reading of the diff. Not an exhaustive proof.
**Legibility-target:** for-orchestrator-synthesis

`rows, parse_ok, _ = _parse(text)` then `return rows, parse_ok` (`:147-148`). The only changes in `_parse`'s body are the `kept` bookkeeping and the third tuple element. The fuzz printed `differences: 0`.

**Evidence:** `$R/diffparse-out.txt` (command `timeout 300 python3 diffparse.py ...`, cwd `$R`, exit 0, 2026-12-15T03:50Z)

---

## Claim 26: _parse docstring, "parse_findings' body; also returns the indices of the lines it kept"

**Location:** `scripts/lite-review.py:152`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `_parse` (`:151-191`). The indices are into `text.splitlines()`, which `unparsed_rows` also uses.
**Legibility-target:** for-orchestrator-synthesis

`for i, line in enumerate(text.splitlines()):` (`:158`) and `kept.add(i)` on a match (`:182`). Both return paths return the set (`:154,191`).

**Evidence:** `scripts/lite-review.py:151-191`

---

## Claim 27: unparsed_rows docstring, each sentence

**Location:** `scripts/lite-review.py:199-214`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each sentence against the function body (`:216-223`) and the probes. "Misses none that starts 'N.'" means NUMBERED_RE (leading whitespace allowed). Rows split by non-`\n` separators are counted per segment.
**Legibility-target:** for-orchestrator-synthesis

- **Start line:** `start = next((i for i, l in enumerate(lines) if "FINDINGS" in l), None)` (`:217`); a bold header counts (bats test 3).
- **Preamble:** a preamble above is not counted, and a list below prose is (probe `prose_mention_then_block`).
- **NONE short-circuit:** it returns `set()` (`:153-154`), so everything numbered from `start` counts (probes `nospace_NONE_then_row`, `row_says_NONE`).
- **One parse:** kept comes from `main()`'s one parse, or from `_parse` when absent (`:220-221`).
- **Row outside the block:** a valid row outside the read block counts (bats R1 case).
- **Pipe-less lines:** they count.
- **Unchanged:** neither FINDING_RE nor the exit code changes.

**Evidence:** `scripts/lite-review.py:198-223`, `$R/probe-out.txt`, `$R/bats.txt`

---

## Claim 28: run_claude comment, "--tools "" leaves MCP servers loaded; with no --mcp-config this loads none, account connectors included"

**Location:** `scripts/lite-review.py:237-238`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Same as Claim 23.
**Legibility-target:** for-orchestrator-synthesis

This is the same assertion as the header note (paraphrased — no quote available because it duplicates Claim 23's quoted evidence). Blocker: no live `claude`.

**Evidence:** `scripts/lite-review.py:237-239`, `docs/working/checkpoint-skill-fixtures-batch4.md:16`

---

## Claim 29: main() comments, "One parse: its kept line indices tell unparsed_rows what was kept"; "Exit 0 all the same (Q-022); the rows are printed so they are read"

**Location:** `scripts/lite-review.py:285,328`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `main()` (`:252-332`) in full.
**Legibility-target:** for-orchestrator-synthesis

`findings, parse_ok, kept = _parse(text)` and `dropped = unparsed_rows(text, kept)` (`:286-287`) are the only parse calls in `main()`, and `return 0` follows the row prints (`:332`).

**Evidence:** `scripts/lite-review.py:284-332`

---

## Claim 30: Stub comment, "Strict: accepts only the argv lite-review.py's run_claude() builds (any non-empty system prompt), so a changed or extra flag ... fails here"

**Location:** `test/lite-review-fix-drift-prompt.bats:16-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers argc, positions 0-10 and the system-prompt check. The stub does not pin the system prompt text or the `--model` value beyond the default.
**Legibility-target:** for-orchestrator-synthesis

The stub checks `[ "${#args[@]}" -eq 11 ]`, each of `expect`'s positions, `[ -n "${args[6]}" ]`, and `[ "${args[10]:-}" = "--strict-mcp-config" ]` (`:23-32`). The suite passes end to end.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:20-37`, `$R/bats.txt`

---

## Claim 31: --bare test comment, "Eleven argv, so the argc check passes and the --bare in place of --no-session-persistence is what gets refused"

**Location:** `test/lite-review-fix-drift-prompt.bats:76-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that test.
**Legibility-target:** for-orchestrator-synthesis

The call has 11 argv with `--bare` at index 9 and asserts `*"stub claude: argv[9]=--bare"*`. It passed.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:75-81`, `$R/bats.txt`

---

## Claim 32: strict-mcp test comment, "Eleven argv again ... the end-to-end cases above pass only because the script sends it"

**Location:** `test/lite-review-fix-drift-prompt.bats:84-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the swapped-flag case and the 10-argv case.
**Legibility-target:** for-orchestrator-synthesis

The test asserts `argv[10]=--mcp-config` and `unexpected argc 10`, and it passed.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:83-92`, `$R/bats.txt`

---

## Claim 33: stub_reply comment, "json.dumps does the quoting"

**Location:** `test/lite-review-fix-drift-prompt.bats:94`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the helper.
**Legibility-target:** for-orchestrator-synthesis

The helper calls `print(json.dumps({... "result": sys.argv[1], ...}))` with the reply as argv (`:97-99`).

**Evidence:** `test/lite-review-fix-drift-prompt.bats:95-100`

---

## Claim 34: "Two locations in the path field ...: the commonest dropped shape in the 2026-12-15 fix-drift replay, under any joiner"

**Location:** `test/lite-review-fix-drift-prompt.bats:103-104`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers a shape tally of the 14 dropped rows. The classification of one row decides the margin.
**Legibility-target:** for-author

Of the 14 dropped rows:
- 4 clearly hold two or more locations across paths (`and`, `;` ×3);
- 4 are row labels (`:C15`, `:row C12`, `:rows C3, C7`, `:find_harness comment`);
- 3 or 4 carry a note after the line number;
- 2 have four fields.

Haiku 5.5 run 9 row 4 (`build-loop-check.bats:1181, :1281, :1455, :1557 (cited ...)`) decides between "commonest" (5) and "tied with row labels" (4). The replay doc itself says "About half put two locations ... or a note after the line number". A precise version would say "the commonest dropped shape, tied with row labels".

**Evidence:** `$R/replay-out.txt`

---

## Claim 35: "Haiku 5.5's replay run 9 shape: a note after the line number on every row"

**Location:** `test/lite-review-fix-drift-prompt.bats:122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers run 9's four rows. Row 4 also holds several line locations.
**Legibility-target:** for-orchestrator-synthesis

The rows are `:30 (row A13)`, `:87 (row C11)`, `:4 (header Scope line)` and `:1181, :1281, :1455, :1557 (cited in the rubric ...)`. Each has a parenthetical note after its line numbers.

**Evidence:** `$R/replay-out.txt`

---

## Claim 36: "parse_findings returns no rows as soon as the text holds 'FINDINGS: NONE', and opens no block on `**FINDINGS:**`"

**Location:** `test/lite-review-fix-drift-prompt.bats:135-136`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `_parse` `:153-161`.
**Legibility-target:** for-orchestrator-synthesis

`if re.search(r"FINDINGS:\s*NONE", text): return [], True, set()` (`scripts/lite-review.py:153-154`), and the block opens only on `line.strip().startswith("FINDINGS:")` (`:159`), which `**FINDINGS:**` fails.

**Evidence:** `scripts/lite-review.py:151-163`

---

## Claim 37: R1 test comment, "parse_findings reads only the block a plain `FINDINGS:` line opens, so row 1 here is not kept although FINDING_RE accepts it ... (R1 in docs/reviews/code-review-rubric-...md)"

**Location:** `test/lite-review-fix-drift-prompt.bats:151-154`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test and the rubric row.
**Legibility-target:** for-orchestrator-synthesis

The test passes, with the expected `1 numbered row(s) not parsed\n  1. guide.md:2 ... Above`. Rubric row R1 says "`unparsed_rows` treats 'FINDING_RE matches' as 'was kept'" (`docs/reviews/code-review-rubric-2026-12-15-fix-lite-review-unparsed-rows.md:18`).

**Evidence:** `test/lite-review-fix-drift-prompt.bats:150-165`, rubric `:18`, `$R/bats.txt`

---

## Claim 38: workflows/review-fix-loop.md, "no MCP servers (`--strict-mcp-config`)", plus the not-parsed paragraph

**Location:** `workflows/review-fix-loop.md:152-161`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output line, the "can also count a numbered line that is not one" clause, never-NONE and exit 0. "No MCP servers" holds only as far as Claim 23. "Usually means" rests on the replay (every one of the 14 is a finding row).
**Legibility-target:** for-orchestrator-synthesis

The line text matches `:329` exactly with mode `fix-drift`. The probes cover the non-finding count, the absent NONE and exit 0 (paraphrased — no quote available because the evidence is probe output already quoted in Claims 18-21).

**Evidence:** `scripts/lite-review.py:318-332`, `$R/probe-out.txt`

---

## Claim 39: Commit ac28c9f9 message

**Location:** commit ac28c9f9
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message as of its own commit. Later commits changed the printed prefix and the JSON key name.
**Legibility-target:** for-orchestrator-synthesis

At ac28c9f9 the script printed `print(f"lite-review: {len(dropped)} numbered row(s) not parsed")` (`ac28c9f9:scripts/lite-review.py:305`) and recorded `"n_unparsed"` (`:273`). The 14/98 and two-reply numbers hold (Claim 6).

**Evidence:** `git show ac28c9f9:scripts/lite-review.py`

---

## Claim 40: Commit 98e34605 message, "unparsed_rows excluded every line FINDING_RE accepts, so a valid row under `**FINDINGS:**` above a later `FINDINGS:` block was neither kept nor counted"

**Location:** commit 98e34605
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the defect description. The rest of the message (wrapping `_parse`, the new bats case, doc fixes) is Verified.
**Legibility-target:** for-author

As rubric row A3 records, the drop happened only when the later block parsed at least one row (the "when some row parsed" qualifier the research doc carries at `:33`). The rubric marks this Won't-Fix because it would need a rebase (`docs/reviews/code-review-rubric-...md:30`). Nothing new to do. It is listed here for completeness.

**Evidence:** rubric `:30`, research doc `:33`

---

## Claim 41: NUMBERED_RE pin, test name "NUMBERED_RE is FINDING_RE's own prefix, so every parsed row is counted as numbered" and comment "If the accept spec ever widens its row prefix (say to `1)`), this pin fails"

**Location:** `test/lite-review-grammar.bats:217-220`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the `str.startswith` pin catches. It holds for the current regex and for a `[.)]` widening. It does not hold for every widening.
**Legibility-target:** for-author

The pin is `print(mod.FINDING_RE.pattern.startswith(mod.NUMBERED_RE.pattern))` (`:226`), a textual-prefix check, not a language-subset check:
- **Caught:** `^\s*\d+[.)]...` fails the pin, as the comment says.
- **Not caught:** `^\s*\d+\.?...` (dot made optional) and a top-level alternation `^\s*\d+\.\s*x|^\s*\d+\)\s*x` both pass the pin. Each accepts `1) x` or `1 x`, which NUMBERED_RE does not match.

A precise comment would say "fails for a widening that rewrites the prefix; a quantifier on the dot or a top-level alternation passes it". Claims 40 and 41 belong in the Claims Requiring Attention list below.

**Evidence:** `test/lite-review-grammar.bats:217-230`, `$R/pin-out.txt` (command `timeout 30 python3 pin.py`, cwd `$R`, exit 0, 2026-12-15T03:50Z)

---

Commits ae6c24ab and 03d8598e were also checked against the rubric (`docs/reviews/code-review-rubric-2026-12-15-fix-lite-review-unparsed-rows.md:28-29,38-45`). Each named item matches: A1, A2, R1, C1, C2, C4, C5, C6, C7 (Won't-Fix) and C8. The ae6c24ab claim "The new test cites R1 in the rubric" holds (`test/lite-review-fix-drift-prompt.bats:153-154`). All of these are Verified (Legibility-target: for-orchestrator-synthesis). They are counted in Claims 37-39's evidence base rather than numbered separately, so the total of 41 is unchanged.

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 9** (`docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33`): "`unparsed_rows` runs it again on the same text" describes 98e34605. Since 03d8598e, `main()` passes `kept` from one parse.
- **Claim 11** (`docs/working/research-2026-12-15-lite-review-unparsed-rows.md:57`): "101 of 101" was true at ac28c9f9. The six suites now hold 103 tests, and all pass.

### Mostly Accurate
- **Claim 34** (`test/lite-review-fix-drift-prompt.bats:103-104`): "commonest dropped shape" is a tie with row labels (4 and 4) unless run 9 row 4 counts as two locations.
- **Claim 40** (commit 98e34605): missing the "when a later block parses a row" qualifier. This is already Won't-Fix in rubric A3.
- **Claim 41** (`test/lite-review-grammar.bats:217-220`): the prefix pin does not fail for every widening (an optional dot or a top-level alternation passes it).

### Unverifiable
- **Claims 2, 23, 28** (`CLAUDE.md:10`, `scripts/lite-review.py:57-58,237-238`): the effect of `--strict-mcp-config` on MCP servers needs one live host call (stream-json `system/init` → `mcp_servers`). The repo's prior observation supports it.

## Goal-Alignment Note

The branch does what it set out to do:
- **Numbered rows are not lost.** End to end through `main()` with a strict stub, every numbered line at or below the first FINDINGS mention is either parsed or printed under `lite-review [MODE]: N numbered row(s) not parsed`, and recorded in findings.json.
- **NONE and exit codes.** `FINDINGS: NONE` never prints over such rows, and the exit code is unchanged.
- **Replay.** Re-parsing the replay reproduces 84 + 14 = 98 exactly, and both replies that printed NONE on main now report their rows.
- **Public return.** `parse_findings` keeps its public return (0 differences in 200k fuzzed texts).
- **Flag.** `--strict-mcp-config` is sent and pinned by the stub.

The residue is small:
- Two stale sentences in the research doc (a one-parse description and a test count). Neither misleads anyone about the code's behavior.
- Two Mostly-accurate test comments.
- The flag's live effect, which stays unverified until the host check filed in the research doc runs.

Known misses (`1)`, `**1.**`, bullets, table rows, rows above the first mention) are documented accurately, and none occurs in the 30 replay replies.
