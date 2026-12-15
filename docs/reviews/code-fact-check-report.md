Commit: ac28c9f9

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-lite-review-unparsed-rows (claude-workflows, branch fix/lite-review-unparsed-rows)
**Scope:** branch diff `git diff main...HEAD` (one commit, ac28c9f9): CLAUDE.md, docs/failure-patterns.md, docs/working/research-2026-12-15-lite-review-unparsed-rows.md, scripts/lite-review.py, test/lite-review-fix-drift-prompt.bats, workflows/review-fix-loop.md, plus the commit message
**Checked:** 2026-12-15
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 24
**Summary:** 11 verified, 9 mostly accurate, 0 stale, 2 incorrect, 2 unverifiable

Hallucination log `docs/reviews/hallucination-patterns.md` was read. The only related prior patterns are the test-count ones (lines 28, 30, 33: a commit or doc states a suite count the suites do not hold). Claim 10 matches that family and was re-counted; it holds. Neither Incorrect verdict is a fabrication (one is a miscount, one a logic-exactness claim), so no log entry is owed. Per the brief, no file was written.

Probe artifacts (scratch, all under `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-lite-review-unparsed-rows/fc1/`):
- `probe_edges.py`/`probe_edges.out`: the parser edge cases E1–E8. Command `timeout 30 python3 -I probe_edges.py <wt>/scripts/lite-review.py`, run in fc1, exit 0, at 2026-12-15T03:30:22Z.
- `probe_replay.py`/`probe_replay.out`: all 30 replay envelopes re-parsed with the new code and with `main:scripts/lite-review.py`. Exit 0, at 2026-12-15T03:30:34Z.
- `replay_rows.out`: the raw text of Haiku 4.5 run 6 and Haiku 5.5 run 9.
- `e2e/main_e2.out`, `e2e/main_ws.out`, `e2e/out_*/findings.json`: end-to-end `main()` runs with a strict PATH-stub `claude` (11 argv, `--strict-mcp-config` last). Exit 0, at 2026-12-15T03:32:15Z.
- `bats.out`: `timeout 300 bats` on the six suites, run in the worktree, exit 0, at 2026-12-15T03:30:58Z.
- `hermeticity.out`: `timeout 120 scripts/hermeticity-lint --root .`, run in the worktree, exit 0, at 2026-12-15T03:32:23Z.

All my processes ran in the foreground under `timeout` and had exited before this report. The bats processes still visible under the uid (PID 741534 and its children, a `scripts/run-tests.sh` over 25 suites) were not started by me and were left alone.

---

## Claim 1: "`--tools` does not remove account MCP connectors, `--strict-mcp-config` does;" (parenthetical "`scripts/lite-review.py` does not pass it yet" removed)

**Location:** `CLAUDE.md:10`
**Type:** Staleness / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers removing the "does not pass it yet" note: both named live callers now pass the flag. Does not establish the CLI semantics of `--strict-mcp-config` (see Claim 13).
**Legibility-target:** for-orchestrator-synthesis

lite-review's argv now ends `"--no-session-persistence",` … `"--strict-mcp-config",` (`scripts/lite-review.py:213-216`). The other named caller already passes it: `test/generate-reports.bats:122` pins `@test "every mode passes --strict-mcp-config --restricted --safe-mode"`. The removed parenthetical would now be false.

**Evidence:** `scripts/lite-review.py:203-225`, `test/generate-reports.bats:122-135`

---

## Claim 2: FP-211 entry follows the failure-pattern schema

**Location:** `docs/failure-patterns.md:353`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers field order, the next sequential ID, and that the cause/fix tokens are in the vocabulary. Does not establish that the vocabulary count tables (`docs/failure-patterns.md:58-103`) are current. They were already behind on main: `fail-open` shows 25 in the table against 31 entries.
**Legibility-target:** for-orchestrator-synthesis

The schema is `- **FP-NNN** YYYY-MM-DD symptom:<keywords> cause:<category> fix:<category> ref:<diagnosis-doc-or-commit>` (`docs/failure-patterns.md:19`). The entry is `- **FP-211** 2026-12-14 symptom:lite-review-dropped-…-over-a-reply-of-four-findings cause:fail-open fix:make-it-loud ref:docs/working/research-2026-12-15-lite-review-unparsed-rows.md`, and it follows FP-210. Both tokens are in the vocabulary: `| 25 | \`fail-open\` |` (`:60`) and `| 2 | \`make-it-loud\` | keep the behaviour, print what it did |` (`:103`). The date matches the commit's author date, `2026-12-14 19:29:09 -0800`. Like the script header, the symptom names only the four-row reply (see Claim 12d). It is a keyword field, so that is not a schema issue.

**Evidence:** `docs/failure-patterns.md:15-30`, `docs/failure-patterns.md:352-353`

---

## Claim 3: "`parse_findings` returns `[]` as soon as the reply contains `FINDINGS: NONE` anywhere, opens a block only on a line starting with `FINDINGS:` … Anything else is dropped without a word, and `main()` prints `FINDINGS: NONE` whenever no row survived."

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:7`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old (main) `parse_findings` and `main()` paths. Does not establish the no-FINDINGS-at-all case, which goes to PARSE FAILURE rather than NONE.
**Legibility-target:** for-author

`if re.search(r"FINDINGS:\s*NONE", text): return [], True` and `if line.strip().startswith("FINDINGS:"):` (`scripts/lite-review.py:144-151`) match the first two parts. "Whenever no row survived" is too broad. `return rows, bool(rows) or "FINDINGS" in text` (`:175`) feeds `if not parse_ok: print(... PARSE FAILURE ...); return 2` (`:291-293`), which runs before the NONE branch. A reply with no rows and no FINDINGS mention therefore exits 2 and prints the raw text. A more precise version would say: "prints FINDINGS: NONE whenever no row survived and the reply mentions FINDINGS."

**Evidence:** `scripts/lite-review.py:142-175`, `scripts/lite-review.py:291-297`

---

## Claim 4: "`scripts/lite-review.py` is in neither the enforcement set nor the host-tool set (both are `devcontainer-config/` paths), so no `Live-verified:` trailer is needed"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:9`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two path regexes the hook matches staged files against. Does not establish any other gate that might cover the file.
**Legibility-target:** for-orchestrator-synthesis

The two regexes are `enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|…|egress/)'` (`hooks/live-verify-gate.sh:116`) and `host_tools='^devcontainer-config/(cc-exit-scan\.sh|…|cc-first-open\.sh)'` (`:124`). Both are anchored to `devcontainer-config/`.

**Evidence:** `hooks/live-verify-gate.sh:13-14`, `hooks/live-verify-gate.sh:116-126`

---

## Claim 5: "84 rows parse, 14 are counted as not parsed, 98 in all … four fields, no title (Haiku 4.5 run 6, both rows) … Two replies, not one, printed `FINDINGS: NONE` over rows: Haiku 5.5 run 9 (four rows) and Haiku 4.5 run 6 (two rows; its `findings.json` has `n_findings: 0`)"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:13-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the re-parse of all 30 envelopes on `research/fix-drift-replay`, under both the new code and main's code, and the recorded `n_findings`. Does not establish that the replay is complete (that is the replay doc's claim).
**Legibility-target:** for-orchestrator-synthesis

The re-parse ended `TOTAL parsed 84 unparsed 14 sum 98`. It flagged exactly two replies where main's code printed NONE over rows: `claude-haiku-4-5-20251001/run6 … parsed 0 unparsed 2 rec_n 0 OLD-PRINTED-NONE OVER-ROWS` and `claude-haiku-5-5/run9 … parsed 0 unparsed 4 rec_n 0 OLD-PRINTED-NONE OVER-ROWS`. Run 6's rows have four fields, path | severity | domain | description, for example `1. scripts/harness-feedback.py:25-28 | Low | unverified claim | Module docstring claims exit 2 …` (`replay_rows.out`). The per-model split matches the replay doc's `Haiku 4.5 3 (runs 6 and 10), Haiku 5.5 9 (runs 1, 5, 8 and 9), Sonnet 5.5 2 (run 10)` (`research/fix-drift-replay:docs/working/research-2026-12-15-fix-drift-replay.md:99`).

Command: `timeout 60 python3 -I probe_replay.py <wt>/scripts/lite-review.py fc1/lite-review-main.py fc1/replay`, cwd fc1, exit 0, 2026-12-15T03:30:34Z.

**Evidence:** fc1/probe_replay.out, fc1/replay_rows.out, `research/fix-drift-replay:runs/fix-drift-replay-2026-12-15/*/run*/raw-envelope.json`

---

## Claim 6: "from the first line that mentions `FINDINGS` onward … a numbered preamble above the block is not counted … and the `**FINDINGS:**` and `FINDINGS: NONE` + rows cases are both caught. A pipe-less numbered line in the block counts too"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shapes in the tests (one bold header or one NONE line followed by rows) and the pipe-less case. Does not hold for a bold-header block followed by a later plain `FINDINGS:` block, or for a preamble below an earlier FINDINGS mention.
**Legibility-target:** for-author

These parts hold:
- E3 `FINDINGS: NONE` + a row gives `unparsed=['1. a.md:2 | Low | docs | T | D']`.
- E4 (a pipe-less line) gives `unparsed=['2. just prose no pipes']`.

Two cases depart from the claim:
- E2, `**FINDINGS:**` then a matching row, then `FINDINGS:` and another row, gives `kept=['b.md'] … unparsed=[]`. The first row is neither kept nor counted. Run through `main()` it prints only `lite-review [fix-drift]: 1 finding(s):` / `1. b.md:3 …` and records `json: 1 0 []` (`e2e/main_e2.out`).
- E5, prose that says "FINDINGS" above a numbered preamble, counts the preamble: `unparsed=['1. checked x', '2. checked y']`.

A more precise version would say: "caught when no later `FINDINGS:` block yields a parsed row."

**Evidence:** fc1/probe_edges.out, fc1/e2e/main_e2.out, `scripts/lite-review.py:182-200`

---

## Claim 7: "Output: the usual `N finding(s):` line (with `0 finding(s):` in place of `FINDINGS: NONE` when only dropped rows exist), then `lite-review: N numbered row(s) not parsed` on its own line and the rows verbatim. `findings.json` gains `n_unparsed` and `unparsed_rows`."

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:35`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed lines and the JSON keys. "Verbatim" holds for `findings.json` only, not for stdout.
**Legibility-target:** for-author

The code prints `print(f"  {row.strip()}")` (`scripts/lite-review.py:306-307`). The e2e run with the row `'    1. a.md:2; b.md:9 | Low | docs | T | D   '` printed `  1. a.md:2; b.md:9 | Low | docs | T | D`, so the whitespace was stripped and two spaces of indent added. `findings.json` kept the original line exactly: `json: 0 1 ['    1. a.md:2; b.md:9 | Low | docs | T | D   ']` (`e2e/main_ws.out`). The `0 finding(s):` line and the JSON keys are confirmed (`:273-274`, `:298`). Precise version: "the rows, stripped (verbatim in findings.json)".

**Evidence:** `scripts/lite-review.py:261-308`, fc1/e2e/main_ws.out

---

## Claim 8: "row 37 lists the call's flags (Haiku default, `--system-prompt`, `--tools ""`, empty cwd) and now lacks `--strict-mcp-config`; row 49 records lite-review owning the grammar; row 54 says the accept spec stays pinned"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the content of rows 37, 49 and 54 in `docs/decisions/log.md`. Does not establish whether other rows mention the flag list.
**Legibility-target:** for-orchestrator-synthesis

- Row 37: "headless `claude -p` (Haiku default, custom `--system-prompt`, `--tools ""`, empty non-repo cwd …; NOT `--bare`…)". It does not mention strict-mcp.
- Row 49: "**`scripts/lite-review.py` owns the FINDINGS grammar; `cross-model-review.py` is now the copy.**"
- Row 54: "the accept spec and every captured field … are unchanged … pinned by a pipe-bearing time-bound test and an empty-path test in `test/lite-review-grammar.bats`".

**Evidence:** `docs/decisions/log.md:61`, `docs/decisions/log.md:72`, `docs/decisions/log.md:77`

---

## Claim 9: "`test/cross-model-review-parse.bats` pins `FINDING_RE` byte-identical to `scripts/cross-model-review.py`"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test's assertion and that it passes on HEAD. Does not reconcile decision-log row 54, which says the two copies "are no longer byte-identical". That is a pre-existing log inconsistency outside this diff: they are identical now.
**Legibility-target:** for-orchestrator-synthesis

`@test "FINDING_RE is byte-identical to the owner's in lite-review.py"` compares the `sed -n '/^FINDING_RE = re.compile(/,/^)/p'` extracts: `[ "$own" = "$copy" ]` (`test/cross-model-review-parse.bats:24-29`). A `diff` of the two extracts printed `IDENTICAL`, and the test passed in the bats run (Claim 10).

**Evidence:** `test/cross-model-review-parse.bats:24-29`, fc1/bats.out

---

## Claim 10: "… 101 of 101 pass." / "`scripts/hermeticity-lint --root .`: 140 files, no unstubbed network spawns."

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:57-58`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six named suites run with `bats` directly and the lint over the worktree. Does not establish a run through `scripts/run-tests.sh`'s own wrapper, or a confined run (the doc itself says the confinement probe exited 3).
**Legibility-target:** for-orchestrator-synthesis

The bats run produced 101 `^ok` lines and no `not ok`; the last line was `ok 101 the import check names a root CLAUDE.md copy …`. The lint printed `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.` This claim is the kind the logged test-count miscount patterns describe (hallucination log lines 28, 30 and 33). It was re-counted and holds.

Commands:
- `timeout 300 bats test/lite-review-fix-drift-prompt.bats test/lite-review-grammar.bats test/cross-model-review-parse.bats test/hermeticity-lint.bats test/link-claude-home-wiring.bats test/agents-gemini-sync.bats`, cwd worktree, exit 0, 2026-12-15T03:30:58Z.
- `timeout 120 scripts/hermeticity-lint --root .`, exit 0, 2026-12-15T03:32:23Z.

**Evidence:** fc1/bats.out, fc1/hermeticity.out

---

## Claim 11: "the usage text is the header (`argparse` description)"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:47`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `--help` prints the module docstring. Does not establish the rendering.
**Legibility-target:** for-orchestrator-synthesis

`ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)` (`scripts/lite-review.py:231-232`).

**Evidence:** `scripts/lite-review.py:231-232`

---

## Claim 12a: "Output: the parsed findings, or "FINDINGS: NONE" when the reply has no numbered row at all."

**Location:** `scripts/lite-review.py:27-28`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the NONE branch's condition. Does not establish behavior when the reply has no FINDINGS mention, which is PARSE FAILURE with exit 2.
**Legibility-target:** for-author

NONE prints when `if not findings and not dropped:` (`:294`). `dropped` counts only numbered lines from the first FINDINGS mention on, so a reply whose numbered rows all sit above that line still prints NONE. The new test pins exactly that: `@test "a clean reply with a numbered preamble above the block still prints FINDINGS: NONE"` (`test/lite-review-fix-drift-prompt.bats:150-158`), and it passed. A more precise version would say: "no numbered row at or below the first line mentioning FINDINGS."

**Evidence:** `scripts/lite-review.py:182-200`, `scripts/lite-review.py:291-308`, fc1/bats.out

---

## Claim 12b: "A numbered row the parser could not read … is not dropped in silence: the script prints "lite-review: N numbered row(s) not parsed" on its own line, followed by those rows verbatim"

**Location:** `scripts/lite-review.py:28-31`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows FINDING_RE rejects and the all-dropped case. Does not hold for a FINDING_RE-valid row under `**FINDINGS:**` when a later `FINDINGS:` block parses a row (Claim 15b). "Verbatim" is not exact on stdout.
**Legibility-target:** for-author

The count line is its own `print` (`:305`), and the test asserts `$'\nlite-review: 1 numbered row(s) not parsed\n'`. Rows are printed as `row.strip()` with a two-space indent (`:306-307`), which is not verbatim; see Claim 7. The E2 reply is dropped in silence: `main()` printed only `1 finding(s):` with `b.md`, and the `a.md` row is absent from both stdout and `unparsed_rows` (`e2e/main_e2.out`, `json: 1 0 []`).

**Evidence:** `scripts/lite-review.py:298-308`, fc1/e2e/main_e2.out, fc1/e2e/main_ws.out

---

## Claim 12c: "and never prints "FINDINGS: NONE" over them. … The exit code stays 0 either way" (and the `:303` comment "Exit 0 all the same (Q-022); the rows are printed so they are read.")

**Location:** `scripts/lite-review.py:31-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows that `unparsed_rows` counts: NONE is suppressed and the exit is 0. Does not cover rows it fails to count (Claim 12b), or the PARSE FAILURE path, which exits 2 with no FINDINGS mention at all.
**Legibility-target:** for-orchestrator-synthesis

The NONE branch is guarded by `if not findings and not dropped:`, and both remaining paths `return 0` (`:294-308`). The bats cases "a reply whose every row is dropped never prints FINDINGS: NONE" and "rows under a FINDINGS: NONE line or a bold header…" passed with `[ "$status" -eq 0 ]`.

**Evidence:** `scripts/lite-review.py:291-308`, fc1/bats.out

---

## Claim 12d: "The fix-drift replay of 2026-12-15 (research/fix-drift-replay) found 14 of 98 rows dropped this way, and one reply of four rows printed as FINDINGS: NONE."

**Location:** `scripts/lite-review.py:34-36`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of replies printed as NONE over rows. The "14 of 98" part is correct (Claim 5).
**Legibility-target:** for-author

The re-parse found two such replies: `claude-haiku-4-5-20251001/run6 … OLD-PRINTED-NONE OVER-ROWS` (two rows) and `claude-haiku-5-5/run9 …` (four rows). The branch's own research doc says "Two replies, not one" (`docs/working/research-2026-12-15-lite-review-unparsed-rows.md:19`), and so does the commit message ("two replies with findings printed as clean"). The header carries the replay doc's undercount (replay doc `:99`). Precise version: "and two replies (four rows and two) printed as FINDINGS: NONE."

**Evidence:** fc1/probe_replay.out, `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:19`

---

## Claim 13: "--strict-mcp-config with no --mcp-config: --tools "" does not remove MCP servers (the account's connectors among them), and this flag loads none." (and the code comment "--tools "" leaves MCP servers loaded; with no --mcp-config this loads none, account connectors included.")

**Location:** `scripts/lite-review.py:49-50`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the argv carries the flag with no `--mcp-config`, and that repo records support the stated CLI effect. Does not establish live CLI behavior: no live `claude` is allowed, so execution was blocked.
**Legibility-target:** for-orchestrator-synthesis

What was checked:
- The argv includes `"--strict-mcp-config",` and no `--mcp-config` (`scripts/lite-review.py:207-216`).
- A repo observation supports the effect: "The claude.ai MCP connector (Claude Docs create/update/delete) leaks into every fixture run, including `--tools ""`. `--strict-mcp-config` removes it. [observed]" (`docs/working/checkpoint-skill-fixtures-batch4.md:16`).
- The same rule appears in `CLAUDE.md:10`.

To verify, run one host call with the flag and check that the envelope reports `subtype: success` and that no MCP tools are listed. The research doc already files this check (`:62`).

**Evidence:** `scripts/lite-review.py:203-225`, `docs/working/checkpoint-skill-fixtures-batch4.md:16`, `test/generate-reports.bats:122-135`

---

## Claim 14: "# A numbered row: FINDING_RE's own prefix, so every parsed row is one of these."

**Location:** `scripts/lite-review.py:178-179`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the regex prefix equivalence. Does not establish that NUMBERED_RE lines are all findings (it deliberately over-matches).
**Legibility-target:** for-orchestrator-synthesis

`NUMBERED_RE = re.compile(r"^\s*\d+\.")` (`:179`). The FINDING_RE pattern begins `r"^\s*\d+\.\s*(?P<path>…"` (`:122`), so any `FINDING_RE.match` line also matches NUMBERED_RE.

**Evidence:** `scripts/lite-review.py:121-126`, `scripts/lite-review.py:179`

---

## Claim 15a: "Counted from the first line that mentions FINDINGS (a markdown-wrapped `**FINDINGS:**` header too, which parse_findings does not open a block on, and the "FINDINGS: NONE" line, which ends parse_findings early), so a numbered preamble above the block is not counted. Every row parse_findings keeps is a numbered line at or below that point"

**Location:** `scripts/lite-review.py:183-188`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the start-line rule and the "at or below" invariant, which holds: the line parse_findings opens on itself contains FINDINGS, so `start` is at or above it. Does not hold for a preamble below an earlier FINDINGS mention, and "ends early" is loose.
**Legibility-target:** for-author

The start line is chosen by `start = next((i for i, l in enumerate(lines) if "FINDINGS" in l), None)` (`:194`). E5 ("My FINDINGS follow." / `1. checked x` / `2. checked y` / `FINDINGS: NONE`) counts both preamble lines: `unparsed=['1. checked x', '2. checked y']`. On "ends early": `parse_findings` does not stop at the NONE line. It returns `[]` before scanning if `re.search(r"FINDINGS:\s*NONE", text)` matches anywhere, including after valid rows. In E6 (rows, then a NONE line) it keeps nothing, and all the rows are counted as unparsed. Precise version: "a numbered preamble above any FINDINGS mention is not counted; a NONE line anywhere makes parse_findings keep nothing."

**Evidence:** `scripts/lite-review.py:142-145`, `scripts/lite-review.py:182-200`, fc1/probe_edges.out

---

## Claim 15b: "so the rows it dropped are the numbered lines there that FINDING_RE rejects, or all of them when it kept none."

**Location:** `scripts/lite-review.py:188-190`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exactness claim when parse_findings kept at least one row. In the all-dropped branch the claim holds.
**Legibility-target:** for-author

The conclusion does not follow from the premise. parse_findings keeps only rows after a line that `strip().startswith("FINDINGS:")` (`:150-152`), but `unparsed_rows` counts from the first line containing "FINDINGS" anywhere (`:194`). When findings is non-empty, it excludes every `FINDING_RE`-valid line in that range: `return [l for l in numbered if "|" not in l or not FINDING_RE.match(l)]` (`:199`, read to `:200`, end of function). A FINDING_RE-valid row between the first mention (for example `**FINDINGS:**`) and a later `FINDINGS:` line is therefore neither kept nor counted. E2, `**FINDINGS:**` / `1. a.md:2 | Low | docs | T | D` / `FINDINGS:` / `2. b.md:3 | …`, gives `kept=['b.md'] … unparsed=[]`. End to end, `main()` printed `1 finding(s):` with only `b.md`, and `findings.json` has `n_findings 1, n_unparsed 0` (`e2e/main_e2.out`). The dropped set is "numbered lines there that are not among the kept rows". It equals "lines FINDING_RE rejects" only when no valid row sits above the opening `FINDINGS:` line.

Run: `timeout 30 python3 -I probe_edges.py …`, exit 0, 2026-12-15T03:30:22Z; e2e `STUB_ENVELOPE=env_e2.json PATH=bin:$PATH timeout 30 python3 -I <wt>/scripts/lite-review.py --repo repo --range HEAD~1..HEAD --mode fix-drift --out out_e2`, cwd fc1/e2e, exit 0, 2026-12-15T03:32:15Z.

**Evidence:** `scripts/lite-review.py:142-175`, `scripts/lite-review.py:182-200`, fc1/probe_edges.out, fc1/e2e/main_e2.out, fc1/e2e/out_e2/findings.json

---

## Claim 15c: "Does not change the accept spec (FINDING_RE) or the exit code."

**Location:** `scripts/lite-review.py:191`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers FINDING_RE's text and the return codes in `main()`. Does not establish behavior beyond `main()`.
**Legibility-target:** for-orchestrator-synthesis

The diff does not touch `FINDING_RE` (`:121-126`). It is still byte-identical to the copy (Claim 9). The only return values remain `return 2` (parse failure) and `return 0` (`:291-308`).

**Evidence:** `scripts/lite-review.py:121-126`, `scripts/lite-review.py:291-308`

---

## Claim 16: "Strict: accepts only the argv lite-review.py's run_claude() builds, so a changed or extra flag (--bare above all …) fails here"

**Location:** `test/lite-review-fix-drift-prompt.bats:16-18`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the flag positions, the argc and the model. Does not cover the system-prompt value, which is checked only for being non-empty.
**Legibility-target:** for-author

The stub pins the argc with `[ "${#args[@]}" -eq 11 ]`, the first five argv with `expect=(-p --model claude-haiku-4-5-20251001 --output-format json)`, then `--tools ""`, `--no-session-persistence` and `[ "${args[10]:-}" = "--strict-mcp-config" ]`. For the prompt it checks only `[ "${args[5]}" = "--system-prompt" ] && [ -n "${args[6]}" ]`, so any non-empty system prompt passes (`:22-31`). The new `STUB_ENVELOPE` early exit comes after all argv checks (`:32-34`), so it does not loosen them. Every changed or extra flag fails, as claimed. "Only the argv" overstates by the prompt value.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:19-36`, `scripts/lite-review.py:207-216`

---

## Claim 17: "Eleven argv, so the argc check passes …" / "Eleven argv again, so the missing flag (here swapped for another) is what gets refused"

**Location:** `test/lite-review-fix-drift-prompt.bats:75`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both tests' argv counts (lines 75 and 83) and the refusals they assert. Does not cover other tests.
**Legibility-target:** for-orchestrator-synthesis

`-p --model claude-haiku-4-5-20251001 --output-format json --system-prompt x --tools "" --bare --strict-mcp-config` has 11 elements, with `--bare` at index 9. `… --tools "" --no-session-persistence --mcp-config` has 11, with `--mcp-config` at index 10 (`:77`, `:85`). Both tests passed. They assert `argv[9]=--bare` and `argv[10]=--mcp-config`, and the 10-argv call yields `unexpected argc 10`.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:74-91`, fc1/bats.out

---

## Claim 18: "Two locations joined by `;` in the path field: the commonest dropped shape in the 2026-12-15 fix-drift replay."

**Location:** `test/lite-review-fix-drift-prompt.bats:102-103`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers a shape count over the 14 dropped rows. The categorization is judgment-dependent.
**Legibility-target:** for-author

Of the 14 dropped rows printed in `probe_replay.out`:
- 3 have `;`-joined locations (Sonnet run 10 ×2; Haiku 5.5 run 5 row 7).
- 4 have a row label in place of line numbers (`:C15`, `:find_harness comment`, `:row C12`, `:rows C3, C7`).
- 3 have a note after the line number (Haiku 5.5 run 9 rows 1–3).
- 2 lack a title.

Multiple locations under any joiner (`;`, "and", commas) number 5 and are the commonest. `;` specifically is not. Precise version: "Two locations in the path field (here joined by `;`): the commonest dropped shape."

**Evidence:** fc1/probe_replay.out

---

## Claim 19: "Haiku 5.5's replay run 9 shape: a note after the line number on every row."

**Location:** `test/lite-review-fix-drift-prompt.bats:120`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four rows of that reply. Does not cover row 4's additional multi-location form.
**Legibility-target:** for-orchestrator-synthesis

The rows read `…every-pass.md:30 (row A13) |`, `…:87 (row C11) |`, `…:4 (header Scope line) |` and `test/scripts/build-loop-check.bats:1181, :1281, :1455, :1557 (cited in the rubric A11 and override-log rows) |` (`replay_rows.out`). Each carries a parenthetical after its line numbers.

**Evidence:** fc1/replay_rows.out

---

## Claim 20: "parse_findings returns no rows as soon as the text holds "FINDINGS: NONE", and opens no block on `**FINDINGS:**`; either way the rows are not lost."

**Location:** `test/lite-review-fix-drift-prompt.bats:133-134`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two single-block replies this test sends. "The rows are not lost" does not extend to a bold header followed by a parsable `FINDINGS:` block (Claim 15b).
**Legibility-target:** for-orchestrator-synthesis

`if re.search(r"FINDINGS:\s*NONE", text): return [], True` and `if line.strip().startswith("FINDINGS:")` (`scripts/lite-review.py:144-151`). `"**FINDINGS:**".strip()` does not start with `FINDINGS:`. E3 returned `kept=[] … unparsed=['1. a.md:2 …']`, and the bats test passed for both replies.

**Evidence:** `scripts/lite-review.py:142-152`, fc1/probe_edges.out, fc1/bats.out

---

## Claim 21: "no MCP servers (`--strict-mcp-config`)"

**Location:** `workflows/review-fix-loop.md:152`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the script passes the flag (`scripts/lite-review.py:216`). Does not establish the live effect; no live `claude` is allowed (same blocker as Claim 13).
**Legibility-target:** for-orchestrator-synthesis

The argv carries `"--strict-mcp-config",` (`scripts/lite-review.py:216`). The effect rests on the observation recorded at `docs/working/checkpoint-skill-fixtures-batch4.md:16` (quoted in Claim 13). To verify, run one subscription call on a host.

**Evidence:** `scripts/lite-review.py:207-216`, `docs/working/checkpoint-skill-fixtures-batch4.md:16`

---

## Claim 22: "A line `lite-review: N numbered row(s) not parsed`, followed by the rows, means the model wrote findings in a shape the parser does not accept; they are findings all the same, and the script then never prints `FINDINGS: NONE` (it still exits 0)."

**Location:** `workflows/review-fix-loop.md:157-159`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the NONE suppression and exit 0, which are Verified (Claim 12c). "Means the model wrote findings" overstates what the count captures.
**Legibility-target:** for-author

The count includes any numbered line at or below the first FINDINGS mention. E4 counted a pipe-less prose line in the block (`'2. just prose no pipes'`). E5 counted a numbered preamble below prose that mentions FINDINGS. It also counts well-formed rows when a NONE line appears anywhere (E6). The research doc accepts this over-count (":33 … over-reporting costs a printed line"). The workflow line states it as certain. Precise version: "usually means … (a numbered non-finding line can also be counted)."

**Evidence:** `scripts/lite-review.py:182-200`, fc1/probe_edges.out

---

## Claim 23: Commit message ac28c9f9: "the fix-drift replay lost 14 of 98 rows, and two replies with findings printed as clean. lite-review now counts the numbered rows below the first FINDINGS line that the parser did not keep, prints … and never prints FINDINGS: NONE over them. Exit code unchanged (Q-022). The accept spec (FINDING_RE) is unchanged. The headless call adds --strict-mcp-config, so no MCP server loads"

**Location:** `git show -s ac28c9f9`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the replay numbers, the exit code and accept-spec invariance, the NONE suppression and the counting rule. "No MCP server loads" is not live-checked (Claim 13).
**Legibility-target:** for-author

These are verified:
- 14 of 98 and "two replies" (Claim 5).
- The exit code and FINDING_RE are unchanged (Claim 15c).
- NONE is suppressed for counted rows (Claim 12c).

"Counts the numbered rows below the first FINDINGS line that the parser did not keep" is not exact. A not-kept row that FINDING_RE accepts and that sits above the opening `FINDINGS:` line, below a `**FINDINGS:**` header, is not counted (E2; Claim 15b).

**Evidence:** fc1/probe_replay.out, fc1/e2e/main_e2.out, `scripts/lite-review.py:182-200`

---

## Claims Requiring Attention

### Incorrect
- **Claim 12d** (`scripts/lite-review.py:34-36`): the header says "one reply of four rows printed as FINDINGS: NONE". The replay had two such replies: Haiku 5.5 run 9 (four rows) and Haiku 4.5 run 6 (two rows), as the branch's own research doc and commit message say. The FP-211 symptom carries the same one-reply framing.
- **Claim 15b** (`scripts/lite-review.py:188-190`): the docstring calls the dropped set exact, and it is not. When at least one row parses, a FINDING_RE-valid row between the first FINDINGS mention (for example `**FINDINGS:**`) and the opening `FINDINGS:` line is neither kept nor counted. It is dropped in silence, as shown end to end in `e2e/main_e2.out`. Either fix the filter at `:199` (for example, exclude only rows that are actually in `findings`), or narrow the docstring.

### Stale
(none)

### Mostly Accurate
- **Claim 3** (`docs/working/research-…unparsed-rows.md:7`): "main() prints NONE whenever no row survived" holds only when the reply mentions FINDINGS. Otherwise the output is PARSE FAILURE with exit 2.
- **Claim 6** (`docs/working/research-…unparsed-rows.md:33`): "`**FINDINGS:**` … caught" fails when a later `FINDINGS:` block parses a row (E2). A preamble below an earlier FINDINGS mention is counted (E5).
- **Claim 7** (`docs/working/research-…unparsed-rows.md:35`): stdout prints the rows stripped and re-indented, not verbatim. Only `findings.json` is verbatim.
- **Claim 12a** (`scripts/lite-review.py:27-28`): NONE also prints when numbered rows sit above the first FINDINGS mention (a new test pins this). "No numbered row at all" overstates.
- **Claim 12b** (`scripts/lite-review.py:28-31`): "not dropped in silence … verbatim" has the E2 exception, and the rows are stripped on stdout.
- **Claim 15a** (`scripts/lite-review.py:183-188`): a preamble below an earlier FINDINGS mention is counted. The NONE check matches anywhere in the text; it does not "end early" at the line.
- **Claim 16** (`test/lite-review-fix-drift-prompt.bats:16-18`): the stub accepts any non-empty system prompt, so "only the argv run_claude() builds" overstates by that value.
- **Claim 18** (`test/lite-review-fix-drift-prompt.bats:102`): `;`-joined rows are 3 of 14. Multiple locations under any joiner (5) is the commonest shape; row labels are 4.
- **Claim 22** (`workflows/review-fix-loop.md:157-159`): the count can include numbered non-finding lines, so "means the model wrote findings" should be hedged.
- **Claim 23** (commit ac28c9f9): the counting rule has the E2 exception.

### Unverifiable
- **Claim 13** (`scripts/lite-review.py:49-50`, `:213-215`) and **Claim 21** (`workflows/review-fix-loop.md:152`): to verify "`--strict-mcp-config` with no `--mcp-config` loads no MCP server", run one host `claude -p` call. The repo's recorded observation (`docs/working/checkpoint-skill-fixtures-batch4.md:16`) supports it. No live `claude` was available here.

## Goal-Alignment Note

The PR's goal is to stop silently dropping unparsed finding rows and stop printing "FINDINGS: NONE" over them, while keeping exit 0, recording the rows in findings.json and adding `--strict-mcp-config`. It is largely met. On all 30 replay replies the new code counts every dropped row (84 + 14 = 98), and neither NONE-over-rows reply would print NONE. The flag is in the argv, the stub pins it, and the six suites pass (101/101).

One residual silent-drop route contradicts the goal's "not dropped in silence" claim: a FINDING_RE-valid row under a `**FINDINGS:**` header, followed by a plain `FINDINGS:` block that parses at least one row (Claim 15b). The cause is the filter at `scripts/lite-review.py:199`, which treats "FINDING_RE matches" as "was kept". The shape is uncommon (none of the 30 replay replies has it), but it is the exact family this PR exists to close, and the docstring presents the rule as exact.

The header's "one reply" count (Claim 12d) disagrees with the branch's own research doc and commit message. The rest is wording precision: "verbatim", "no numbered row at all" and "means findings".

The `--strict-mcp-config` part rests on a recorded observation and still owes the one live host run that the research doc files for the dev cycle.
