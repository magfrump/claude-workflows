Commit: 03d8598e

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-lite-review-unparsed-rows (branch fix/lite-review-unparsed-rows)
**Scope:** `git diff main...HEAD` (ac28c9f9, 98e34605, ae6c24ab, 03d8598e) and the four commit messages. Files under docs/reviews/ were skipped, but the review-result claims were checked against them. Replicate 2 of k=3.
**Checked:** 2026-12-15
**Total claims checked:** 33
**Summary:** 28 verified, 2 mostly accurate, 2 stale, 0 incorrect, 1 unverifiable

Execution provenance: every executed run below ran under `timeout`, and no process from these runs is still alive. Captured output is in `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-lite-review-unparsed-rows/fcfinal-r2/` (shortened to `$S/` below). The end-to-end probes use a strict PATH stub at `$S/bin/claude`: it requires exactly 11 argv with `--strict-mcp-config` at argv[10] and returns `$STUB_ENVELOPE`. No live `claude` and no network were used. `docs/reviews/hallucination-patterns.md` was read, and no logged pattern matches any claim here.

---

## Claim 1: "`--tools` does not remove account MCP connectors, `--strict-mcp-config` does;" (the "(`scripts/lite-review.py` does not pass it yet)" clause removed)

**Location:** `CLAUDE.md:10`
**Type:** Staleness / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that deleting the "does not pass it yet" clause is correct because the script now passes the flag. It does not establish the flag's runtime effect on connectors (see Claim 18).
**Legibility-target:** for-orchestrator-synthesis

The script passes the flag. At `scripts/lite-review.py:236-239`: `"--no-session-persistence", # --tools "" leaves MCP servers loaded; ... "--strict-mcp-config",`. That makes the removed clause false, so removing it is correct.

**Evidence:** `scripts/lite-review.py:229-244`, `CLAUDE.md:10`

---

## Claim 2: FP-211 "2026-12-14 symptom:lite-review-dropped-numbered-finding-rows-...-printed-FINDINGS-NONE-over-replies-that-held-findings cause:fail-open fix:make-it-loud ref:docs/working/research-2026-12-15-lite-review-unparsed-rows.md"

**Location:** `docs/failure-patterns.md:353`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the date, the vocabulary tokens, the plural "replies" and that the ref file exists. It does not establish that the entry passes any FP lint.
**Legibility-target:** for-orchestrator-synthesis

- The date matches ac28c9f9's commit date (`2026-12-14 19:29:09 -0800`).
- `fail-open` is in the cause vocabulary: `docs/failure-patterns.md:60` reads "`| 25 | `fail-open` | an error path, empty input or missing value was treated as success`".
- `make-it-loud` is in the fix vocabulary: `:103` reads "`| 2 | `make-it-loud` | keep the behaviour, print what it did`".
- "Replies", plural, matches the two NONE-over-rows replies found in the replay (Claim 5).
- The ref file exists.

**Evidence:** `docs/failure-patterns.md:19,60,103,353`; `$S/reparse-out.txt`

---

## Claim 3: "`parse_findings` returns `[]` as soon as the reply contains `FINDINGS: NONE` anywhere, opens a block only on a line starting with `FINDINGS:` (not `**FINDINGS:**`) ... `main()` prints `FINDINGS: NONE` whenever no row survived and the reply mentions FINDINGS (a reply with no mention is a PARSE FAILURE, exit 2)."

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:7`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's pre-branch `parse_findings` and `main()` tail. It does not establish behaviour for a null `result` (pre-existing, FP-074).
**Legibility-target:** for-orchestrator-synthesis

In `git show main:scripts/lite-review.py`:
- `parse_findings` has `if re.search(r"FINDINGS:\s*NONE", text): return [], True` and `if line.strip().startswith("FINDINGS:")`.
- It ends with `return rows, bool(rows) or "FINDINGS" in text`.
- `main()` has `if not parse_ok: ... return 2` and then `if not findings: print(... FINDINGS: NONE ...)`.

**Evidence:** `$S/main-lite-review.py` (a copy of main's script), the `parse_findings` and `main` functions

---

## Claim 4: "`scripts/lite-review.py` is in neither the enforcement set nor the host-tool set (both are `devcontainer-config/` paths)"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:9`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two path regexes in the gate. It does not establish other trailer rules outside `hooks/live-verify-gate.sh`.
**Legibility-target:** for-orchestrator-synthesis

The two sets are `hooks/live-verify-gate.sh:116` `enforcement='^devcontainer-config/(Dockerfile|...|egress/)'` and `:124` `host_tools='^devcontainer-config/(cc-exit-scan\.sh|...)'`. Neither matches `scripts/`.

**Evidence:** `hooks/live-verify-gate.sh:116,124`

---

## Claim 5: "All 30 raw envelopes ... re-parsed with the new code: 84 rows parse, 14 are counted as not parsed, 98 in all, matching the replay doc's count exactly" and "Two replies, not one, printed `FINDINGS: NONE` over rows: Haiku 5.5 run 9 (four rows) and Haiku 4.5 run 6 (two rows; its `findings.json` has `n_findings: 0`)"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:13,19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts under HEAD's `_parse`/`unparsed_rows` over the 30 envelopes on `research/fix-drift-replay`. It does not establish that the replay's own key is correct.
**Legibility-target:** for-orchestrator-synthesis

The re-parse printed `parsed 84 dropped 14 total 98`. Two replies have zero parsed rows and some counted:
- `claude-haiku-4-5-20251001/run6`: 0 parsed, 2 counted, `old_n_findings= 0`
- `claude-haiku-5-5/run9`: 0 parsed, 4 counted

The replay doc (`research/fix-drift-replay:docs/working/research-2026-12-15-fix-drift-replay.md:159`) says "14 of 98 here".

Command: `timeout 60 python3 -I $S/reparse.py <wt>/scripts/lite-review.py $S/replay`. cwd `$S`, exit 0, 2026-12-15T03:50Z.

**Evidence:** `$S/reparse-out.txt`, `$S/reparse.py`

---

## Claim 6: Dropped shapes: "two or more locations in the path field ... or a note after the line number"; "a row label instead of line numbers (`:C15`, `:row C12`, `:rows C3, C7`, `:find_harness comment`)"; "four fields, no title (Haiku 4.5 run 6, both rows)"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:15-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 14 printed rows. It does not establish shapes in replies other than these 30.
**Legibility-target:** for-orchestrator-synthesis

The 14 rows in `$S/reparse-out.txt` include every quoted example verbatim:
- `...every-pass.md:C15 |`, `:row C12`, `:rows C3, C7`, `board-collect.sh:find_harness comment |`
- `:30 (row A13)`, `override-log.md:80-83 and rubric C18 (line ~91)`, `...md:102; docs/reviews/override-log.md:957`
- run 6's two four-field rows, e.g. `1. scripts/harness-feedback.py:25-28 | Low | unverified claim | Module docstring claims ...`

**Evidence:** `$S/reparse-out.txt` (same command as Claim 5)

---

## Claim 7: "`test/cross-model-review-parse.bats` pins `FINDING_RE` byte-identical to `scripts/cross-model-review.py`"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:28`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the pin exists and passes at HEAD. It does not establish the other two out-of-scope reasons in that table row.
**Legibility-target:** for-orchestrator-synthesis

`test/cross-model-review-parse.bats:24-28` reads `@test "FINDING_RE is byte-identical to the owner's in lite-review.py" { own=$(sed -n '/^FINDING_RE = re.compile(/,/^)/p' ...) ... [ "$own" = "$copy" ]`. It passed (`ok 27`).

Command: `timeout 300 bats test/lite-review-fix-drift-prompt.bats test/lite-review-grammar.bats test/cross-model-review-parse.bats`. cwd = worktree, exit 0, 2026-12-15T03:50:12Z.

**Evidence:** `test/cross-model-review-parse.bats:24-29`; `$S/bats-out.txt`

---

## Claim 8a: "Kept rows are the line indices `_parse` reports (`parse_findings` now wraps it; `unparsed_rows` runs it again on the same text)"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33`
**Type:** Behavioral / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the production call path in `main()`. It does not cover a direct call to `unparsed_rows(text)` with no `kept`, which does re-run `_parse`.
**Legibility-target:** for-author

The line was last written in ae6c24ab, per `git blame`. 03d8598e then made `main()` parse once. `scripts/lite-review.py:285-287` reads `# One parse: ...`, `findings, parse_ok, kept = _parse(text)` and `dropped = unparsed_rows(text, kept)`. `_parse` re-runs only `if kept is None:` (`:220-221`). The research doc should say that `main()` passes the indices from its one parse, and that `unparsed_rows` re-runs `_parse` only when called without them.

**Evidence:** `scripts/lite-review.py:198-223,284-287`; `git blame -L33,33` → ae6c24ab

---

## Claim 8b: "Still missed, as on main: a row above the first mention of FINDINGS ... and a row numbered `1)` or `**1.**`; none of the 30 replay replies has either shape."

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both missed shapes end to end and their absence from the 30 replies. It does not establish that no other missed shape exists in other replies.
**Legibility-target:** for-orchestrator-synthesis

- Probe `H_paren_bold` (`1) ...`, `**2.** ...`, `- ...`, a table row) printed `FINDINGS: NONE (1 out-tokens)` with `n_unparsed_rows 0`.
- Probe `I_above` (a valid row above `FINDINGS: NONE`) did the same.
- A scan of the 30 replies for `1)`, `**N`, rows above the first mention, and bullets or table rows found none (paraphrased, no quote available because the claim is about the absence of matches; the scan printed only `done`).

Commands: `bash e2e.sh $S` (cwd `$S`, exit 0, 2026-12-15T03:51:21Z) and an inline `timeout 60 python3 -I - replay` scan (exit 0).

**Evidence:** `$S/e2e-out.txt`, `$S/e2e.sh`, `$S/cases.py`

---

## Claim 9: Decision-log rows: "row 37 lists the call's flags (Haiku default, `--system-prompt`, `--tools ""`, empty cwd) and now lacks `--strict-mcp-config`; row 49 records lite-review owning the grammar; row 54 says the accept spec stays pinned"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:53`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the content of rows 37, 49 and 54. "Stays pinned" is read as row 54's "the accept spec ... unchanged". This does not establish other rows that name the flags.
**Legibility-target:** for-orchestrator-synthesis

- Row 37: "headless `claude -p` (Haiku default, custom `--system-prompt`, `--tools ""`, empty non-repo cwd ...". It has no `--strict-mcp-config`.
- Row 49: "`scripts/lite-review.py` owns the FINDINGS grammar".
- Row 54: "A performance fix, not a grammar change: the accept spec and every captured field ... are unchanged."

**Evidence:** `docs/decisions/log.md` rows 37, 49, 54

---

## Claim 10: "`scripts/run-tests.sh` on [six bats files]: 101 of 101 pass."

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:57`
**Type:** Configuration / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test count and pass status at HEAD. It does not establish a run through `scripts/run-tests.sh` (bats was invoked directly).
**Legibility-target:** for-author

The line dates from ac28c9f9, when the six files held 101 `@test`s. 98e34605 added one test and 03d8598e added another (counts 101 → 102 → 102 → 103 by commit). At HEAD the six files run `1..103` and 103 pass. The line should say 103 of 103.

Command: `timeout 500 bats test/lite-review-fix-drift-prompt.bats test/lite-review-grammar.bats test/cross-model-review-parse.bats test/hermeticity-lint.bats test/link-claude-home-wiring.bats test/agents-gemini-sync.bats`. cwd = worktree, exit 0, 2026-12-15T03:50:18Z.

**Evidence:** `$S/bats-six.txt`; `git blame -L57,57` → ac28c9f9

---

## Claim 11: "`scripts/hermeticity-lint --root .`: 140 files, no unstubbed network spawns." / "`scripts/confine-tests.sh --probe`: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:58-59`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both outputs in this sandbox at HEAD. It does not establish confinement on another host.
**Legibility-target:** for-orchestrator-synthesis

- The lint printed `hermeticity-lint: 140 test file(s) checked, no unstubbed network spawns.` (exit 0).
- The probe printed `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` (exit 3).

Run in the worktree at 2026-12-15T03:50Z.

**Evidence:** `$S/herm.txt`, `$S/confine.txt`

---

## Claim 12: Roadmap line "`scripts/lite-review.py` passes no `--strict-mcp-config`" asked for a live auth check first; performance: "`FINDING_RE` still growing about 4x per doubling ... (0.77 s at 32 kB on main) ... the grammar suite's 20 s bound at 8 kB would not catch quadratic growth"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:69-70`
**Type:** Reference / Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the roadmap text, the growth ratio, the order of magnitude of the time, and the test bound. The exact 0.77 s is machine-dependent: 0.68 s here, and the performance review does not quote 0.77 either.
**Legibility-target:** for-orchestrator-synthesis

- `docs/roadmap.md:160` reads "`scripts/lite-review.py` passes no `--strict-mcp-config`. ... after a live check that subscription auth still works with it."
- Timing main's FINDING_RE on `1.` + spaces + pipes gave 4 kB 0.012 s, 8 kB 0.05 s, 16 kB 0.181 s, 32 kB 0.679 s. That is about 3.6–4.3x per doubling.
- `test/lite-review-grammar.bats:160` uses `timeout 20` with `printf '%8000s'` (`:173`).

Command: `timeout 120 python3 -I - main-lite-review.py`. cwd `$S`, exit 0, about 2026-12-15T03:51Z.

**Evidence:** `$S/perf.txt`; `docs/roadmap.md:160`; `test/lite-review-grammar.bats:160,173,183`

---

## Claim 13: "Output: the parsed findings, or "FINDINGS: NONE" when the reply has no numbered line at or below its first mention of FINDINGS (a reply that never mentions FINDINGS is a PARSE FAILURE, exit 2)."

**Location:** `scripts/lite-review.py:27-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the NONE and PARSE FAILURE branches for the probed replies: empty, lowercase "findings: none", NONE split across lines, a numbered prose list, and rows above or below the mention. It does not establish null `result` handling (pre-existing).
**Legibility-target:** for-orchestrator-synthesis

The branches are at `scripts/lite-review.py:315-321`: `if not parse_ok: ... return 2` and `if not findings and not dropped: print(... FINDINGS: NONE ...)`.
- Probes `B_empty` and `C_lower` gave `PARSE FAILURE`, exit 2.
- `I_above` gave NONE, exit 0.
- `J_prose_mention_numbered` (numbered lines below a prose mention) and `D_none_split` (`FINDINGS:\nNONE` then a row) both gave `0 finding(s)` and a not-parsed count, with no NONE.

The kept rows sit below a `FINDINGS:` line, so they are at or below the first mention as well (paraphrased, no quote available because this is inferred from `_parse`'s `in_block` gating at `:158-163` together with `unparsed_rows`' `start` at `:217`).

**Evidence:** `scripts/lite-review.py:151-191,216-223,315-321`; `$S/e2e-out.txt`

---

## Claim 14: "A row the parser did not keep (two locations in the path field each with its lines, a row label in place of line numbers, a missing field, a row outside the block it reads) is not dropped in silence when it starts "N." at or below that first mention: after the findings, the script prints "lite-review [MODE]: N numbered row(s) not parsed" on its own line, then those rows (stripped, with the model's own numbers; findings.json keeps them verbatim as unparsed_rows), and never prints "FINDINGS: NONE" over them."

**Location:** `scripts/lite-review.py:29-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed shape, the line text and position, strip vs verbatim, and the absence of the script's own NONE line. "Never prints FINDINGS: NONE" holds for the script's verdict line only: a dropped row whose own text is `1. FINDINGS: NONE` is echoed as written (probe `E_echo_none`). "Verbatim" excludes the line terminators that `splitlines` removes.
**Legibility-target:** for-orchestrator-synthesis

The printing code is at `:327-331`: `if dropped: print(f"lite-review [{args.mode}]: {len(dropped)} numbered row(s) not parsed")`, `for row in dropped: print(f"  {row.strip()}")`. It runs after the findings loop at `:322-326`. The record is built at `:297-298`: `"n_unparsed_rows": len(dropped), "unparsed_rows": dropped`.

Probe results:
- `F_indented_dropped` printed `  3. a.md:C1 | ...` (stripped, the model's own number) while the JSON kept `'   3. a.md:C1 | Low | d | t | x   '`.
- `G_crlf` printed 1 finding, then the not-parsed line, then row `2.`.
- The bats cases at `test/lite-review-fix-drift-prompt.bats:102-164` pass: `;`-joined locations, a row label with a note, a missing title in the replay, and a valid row under `**FINDINGS:**` above the block.

**Evidence:** `scripts/lite-review.py:284-332`; `$S/e2e-out.txt`; `$S/bats-out.txt`

---

## Claim 15: "the count can also hold a numbered line that is not a finding, and a row above the first mention, or numbered or marked another way ("1)", "**1.**", "- ", a table row), is still missed."

**Location:** `scripts/lite-review.py:37-39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed shapes. It does not claim the list is exhaustive. Other unlisted prefixes, such as a numeral without a period, are also missed.
**Legibility-target:** for-orchestrator-synthesis

`NUMBERED_RE = re.compile(r"^\s*\d+\.")` (`:195`) does not match `1)`, `**1.`, `- ` or `| `. Probes:
- `H_paren_bold`: NONE, 0 counted
- `I_above`: NONE, 0 counted
- `J_prose_mention_numbered`: counted `1. the guide`, `2. the comment`, which are non-findings

**Evidence:** `scripts/lite-review.py:195,222-223`; `$S/e2e-out.txt`

---

## Claim 16: "The exit code stays 0 either way (Q-022: a clean lite check only means "go on to the full review", so a new parse-failure stop would cost the tokens the check saves)."

**Location:** `scripts/lite-review.py:39-42`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exit 0 with and without dropped rows, and that Q-022 exists with that reasoning. It does not change the exit 2 for PARSE FAILURE, which stays as on main.
**Legibility-target:** for-orchestrator-synthesis

- Every probe with dropped rows exited 0 (`exit=0` in `$S/e2e-out.txt`).
- `:332` reads `return 0`.
- The Q-022 archive entry (`docs/working/questions-archive.md:652-655`) reads "a clean lite review's only consequence is "proceed to the full review" ...".

**Evidence:** `scripts/lite-review.py:315-332`; `docs/working/questions-archive.md:649-655`; `$S/e2e-out.txt`

---

## Claim 17: "The fix-drift replay of 2026-12-15 (research/fix-drift-replay) found 14 of 98 rows dropped this way, and two replies (of four rows and two) printed as FINDINGS: NONE."

**Location:** `scripts/lite-review.py:42-44`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts under the re-parse and that the raw replies exist at `git show research/fix-drift-replay:runs/fix-drift-replay-2026-12-15/<model>/run<N>/raw-envelope.json` (30 such files). It does not establish the replay doc's own wording, which said "one run printed FINDINGS: NONE"; the branch's "two" is the corrected count.
**Legibility-target:** for-orchestrator-synthesis

The figures match Claim 5: `parsed 84 dropped 14 total 98`, with haiku-5-5 run9 (4 rows) and haiku-4-5 run6 (2 rows) at zero parsed. `git ls-tree` lists 30 `raw-envelope.json` files at the brief's path.

**Evidence:** `$S/reparse-out.txt`

---

## Claim 18: "--strict-mcp-config with no --mcp-config: --tools "" does not remove MCP servers (the account's connectors among them), and this flag loads none." (and the matching code comment)

**Location:** `scripts/lite-review.py:57-58`, `scripts/lite-review.py:237-239`
**Type:** Behavioral / Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that the flag is passed with no `--mcp-config`. It does not establish the runtime effect, including whether managed-policy or plugin MCP servers also stay out, or that subscription auth still succeeds with the flag.
**Legibility-target:** for-orchestrator-synthesis

The argv at `:230-240` has `"--strict-mcp-config"` and no `--mcp-config`. The repo's recorded observation is `docs/working/checkpoint-skill-fixtures-batch4.md:16`: "The claude.ai MCP connector ... leaks into every fixture run, including `--tools ""`. `--strict-mcp-config` removes it. [observed]".

Verifying the effect needs one live host call. The blocker here is that no live `claude` is allowed (brief and H3). The research doc names the cheapest check: `claude -p --output-format stream-json --verbose --strict-mcp-config --tools ""`, then read `mcp_servers` in `system/init`.

**Evidence:** `scripts/lite-review.py:226-249`; `docs/working/checkpoint-skill-fixtures-batch4.md:16`

---

## Claim 19: `parse_findings` "returns (findings, parse_ok)", and its public return is unchanged versus main

**Location:** `scripts/lite-review.py:145-148`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers return-value equality with main's `parse_findings` on 200,000 random compositions of 18 adversarial fragments (NONE forms, bold headers, `1)`, CR/LF, U+2028, pipe-less lines, `;`-joined locations) plus all 30 replay replies. It does not establish equality on inputs outside that space, though the diff only adds `kept` bookkeeping.
**Legibility-target:** for-orchestrator-synthesis

`:147-148` reads `rows, parse_ok, _ = _parse(text)` and `return rows, parse_ok`. `_parse`'s only changes are `kept.add(i)` and the third tuple element (`:154,182,191`). The fuzz reported `diffs 0`.

Command: `timeout 300 python3 -I diff-fuzz.py main-lite-review.py <wt>/scripts/lite-review.py replay`. cwd `$S`, exit 0, 2026-12-15T03:51:30Z.

**Evidence:** `$S/fuzz-out.txt`, `$S/diff-fuzz.py`

---

## Claim 20: "parse_findings' body; also returns the indices of the lines it kept."

**Location:** `scripts/lite-review.py:152`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `_parse`'s third return value. The indices are into `text.splitlines()`, the same split `unparsed_rows` uses. It does not establish anything about callers other than `parse_findings` and `main`.
**Legibility-target:** for-orchestrator-synthesis

`_parse` iterates with `for i, line in enumerate(text.splitlines()):`, records `if m: kept.add(i)`, and returns `return rows, bool(rows) or "FINDINGS" in text, kept` (`:158,181-182,191`). The NONE short-circuit returns `set()` (`:154`).

**Evidence:** `scripts/lite-review.py:151-191`

---

## Claim 21: "A numbered row: FINDING_RE's own prefix, so every parsed row is one of these."

**Location:** `scripts/lite-review.py:194`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers HEAD's two patterns. It does not establish that the invariant survives future edits (see Claim 28 on the pin's limits).
**Legibility-target:** for-orchestrator-synthesis

`NUMBERED_RE = re.compile(r"^\s*\d+\.")` (`:195`), and FINDING_RE begins `r"^\s*\d+\.\s*(?P<path>..."` (`:133`) with no top-level alternation. Any line FINDING_RE matches therefore matches NUMBERED_RE.

**Evidence:** `scripts/lite-review.py:132-137,195`

---

## Claim 22: `unparsed_rows` docstring, sentence by sentence (first-mention start incl. `**FINDINGS:**`; prose mention counts; NONE anywhere → every numbered line from the first mention counts; kept rows = `_parse` indices, passed from main's one parse, else `_parse` runs again; valid row outside the block counts; pipe-less line counts; "misses none that starts "N." at or below the first mention"; does not change the accept spec or exit code)

**Location:** `scripts/lite-review.py:199-214`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every sentence against the code and end-to-end probes. "Starts "N."" means after optional leading whitespace (`^\s*`). It does not establish the docstring's `\s` escape behaviour under Python ≥3.12 (this sandbox is 3.11.2).
**Legibility-target:** for-orchestrator-synthesis

The code is at `:216-223`: `start = next((i for i, l in enumerate(lines) if "FINDINGS" in l), None)`, `if kept is None: _, _, kept = _parse(text)`, and `if i >= start and i not in kept and NUMBERED_RE.match(l)`. The `**FINDINGS:**` line contains "FINDINGS", so it starts the count, while `_parse`'s `line.strip().startswith("FINDINGS:")` is False for it.

Probes:
- `D_none_split`: a NONE match spanning lines, row counted.
- `J_prose_mention_numbered`: prose mention, counted.
- `I_above`: rows above the mention not counted.
- Bats `a valid row under a bold header above the parsed block is counted` passes.
- `J`: a pipe-less line is counted.

**Evidence:** `scripts/lite-review.py:198-223`; `$S/e2e-out.txt`; `$S/bats-out.txt`

---

## Claim 23: "One parse: its kept line indices tell unparsed_rows what was kept." / "Exit 0 all the same (Q-022); the rows are printed so they are read."

**Location:** `scripts/lite-review.py:285`, `scripts/lite-review.py:328`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `main()`'s single `_parse` call and the exit 0 after printing. It does not establish whether a reader acts on the printed rows.
**Legibility-target:** for-orchestrator-synthesis

- `:286-287` reads `findings, parse_ok, kept = _parse(text)` and `dropped = unparsed_rows(text, kept)`. `kept` is not None, so `unparsed_rows` skips its own `_parse` (`:220`).
- `:332` reads `return 0`.
- The probes with dropped rows exited 0.

**Evidence:** `scripts/lite-review.py:284-332`; `$S/e2e-out.txt`

---

## Claim 24: Stub comments: "Strict: accepts only the argv lite-review.py's run_claude() builds (any non-empty system prompt), so a changed or extra flag ... fails here" and "A test that needs another reply writes a whole envelope to $STUB_ENVELOPE."

**Location:** `test/lite-review-fix-drift-prompt.bats:16-19,34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers argc 11 and the per-position checks against `run_claude`'s list. It does not establish acceptance of a non-default `--model`; the stub pins `claude-haiku-4-5-20251001`, which is stricter than the comment.
**Legibility-target:** for-orchestrator-synthesis

- The stub checks `[ "${#args[@]}" -eq 11 ]`, positions 0-4, `[ -n "${args[6]}" ]`, `args[8] = ""`, `args[9] = --no-session-persistence` and `args[10] = --strict-mcp-config`.
- `if [ -n "${STUB_ENVELOPE:-}" ]; then cat -- "$STUB_ENVELOPE"; exit 0; fi` is what `stub_reply` writes to.
- All bats cases pass.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:16-37,96-100`; `$S/bats-out.txt`

---

## Claim 25: "Eleven argv, so the argc check passes and the --bare in place of --no-session-persistence is what gets refused." / "Eleven argv again, so the missing flag (here swapped for another) is what gets refused; the end-to-end cases above pass only because the script sends it."

**Location:** `test/lite-review-fix-drift-prompt.bats:76-77,84-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two refusal paths and that end-to-end cases (`:54`, `:67`) precede these tests. It does not establish detection of a reordered argv, which the positional checks would also refuse.
**Legibility-target:** for-orchestrator-synthesis

The `--bare` call has 11 tokens, and the test asserts `*"stub claude: argv[9]=--bare"*`. The swap test asserts `argv[10]=--mcp-config` and `unexpected argc 10`. Both pass. The e2e cases at `:54-73` call `lite-review.py` through this stub.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:54-93`; `$S/bats-out.txt`

---

## Claim 26: "Two locations in the path field (here joined by `;`): the commonest dropped shape in the 2026-12-15 fix-drift replay, under any joiner."

**Location:** `test/lite-review-fix-drift-prompt.bats:103-104`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers a shape tally of the 14 dropped rows. It does not establish an authoritative shape classification, because one row (haiku-5-5 run 9 row 4) is ambiguous.
**Legibility-target:** for-author

Tally from `$S/reparse-out.txt`:
- Rows with two files in the path field: 4. Two are in haiku-5-5 run 5 (`... and rubric C18`, `...; rubric C11 and C18`) and two in sonnet run 10 (`;`).
- Row-label rows: 4 (`:C15`, `:find_harness comment`, `:row C12`, `:rows C3, C7`).
- Note rows: 3 (run 9 rows 1-3).
- Missing-field rows: 2.
- Haiku-5-5 run 9 row 4 is `build-loop-check.bats:1181, :1281, :1455, :1557 (cited ...)`: one file with several line refs and a note.

Two locations is the commonest shape only if that row counts as one, which brings it to 5. Otherwise it ties with row labels at 4. A precise version would say "one of the two commonest dropped shapes", or "multiple locations or line refs in the path field".

**Evidence:** `$S/reparse-out.txt`

---

## Claim 27: "Haiku 5.5's replay run 9 shape: a note after the line number on every row." / "parse_findings returns no rows as soon as the text holds "FINDINGS: NONE", and opens no block on `**FINDINGS:**`" / the R1 citation "docs/reviews/code-review-rubric-2026-12-15-fix-lite-review-unparsed-rows.md"

**Location:** `test/lite-review-fix-drift-prompt.bats:121,134-135,151-154`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the run 9 rows, the `_parse` short-circuit and block opening, and that R1 exists in the cited rubric with the described defect. Run 9 row 4 also carries several line refs, not only a note.
**Legibility-target:** for-orchestrator-synthesis

- All four run 9 rows end their location with a parenthetical note, e.g. `...:30 (row A13) |` and `...:1557 (cited in the rubric A11 and override-log rows) |`.
- `scripts/lite-review.py:153-154` reads `if re.search(r"FINDINGS:\s*NONE", text): return [], True, set()`.
- The rubric's line 18 is `| R1 | `unparsed_rows` treats "FINDING_RE matches" as "was kept" ... | Fixed (98e34605) |`.

**Evidence:** `$S/reparse-out.txt`; `scripts/lite-review.py:153-160`; `docs/reviews/code-review-rubric-2026-12-15-fix-lite-review-unparsed-rows.md:18`

---

## Claim 28: Test "NUMBERED_RE is FINDING_RE's own prefix, so every parsed row is counted as numbered", with the comment "If the accept spec ever widens its row prefix (say to `1)`), this pin fails, so the count is widened with it instead of silently missing the new shape."

**Location:** `test/lite-review-grammar.bats:217-219`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the textual `startswith` pin detects. It does not establish semantic containment of FINDING_RE in NUMBERED_RE.
**Legibility-target:** for-author

The pin is `print(mod.FINDING_RE.pattern.startswith(mod.NUMBERED_RE.pattern))`, a string-prefix check. The cited `1)` widening (`\d+[.)]`) and a `(?:\*\*)?` widening both fail it, as the comment says. Two other widenings pass it while accepting rows NUMBERED_RE does not match:
- `^\s*\d+\.?...`: pin True, matches `1 x`
- a top-level alternation `^\s*\d+\.\s*x|^\s*\d+\)\s*x`: pin True, matches `1) x`

So "ever widens" overclaims. A precise version would say the pin fails when the literal prefix text changes, not on every widening. The title's "every parsed row is counted as numbered" is also loose: parsed rows are excluded from the count by line index, and what the pin protects is that NUMBERED_RE matches every FINDING_RE match.

Command: inline `timeout 30 python3 -I -` probe. cwd `$S`, exit 0, about 2026-12-15T03:51Z.

**Evidence:** `test/lite-review-grammar.bats:217-230`; `$S/pin-probe.txt`

---

## Claim 29: "no MCP servers (`--strict-mcp-config`)" and "A line `lite-review [fix-drift]: N numbered row(s) not parsed`, followed by the rows, usually means the model wrote findings in a shape the parser does not accept (it can also count a numbered line that is not one); read them as candidate findings ... The script then never prints `FINDINGS: NONE` (it still exits 0)."

**Location:** `workflows/review-fix-loop.md:152-161`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output-line text, the never-NONE behaviour (the verdict line, not echoed model text) and exit 0. "Usually" rests on the replay: 14 counted rows, all findings. The runtime "no MCP servers" effect is Unverifiable (Claim 18) and is not covered here.
**Legibility-target:** for-orchestrator-synthesis

The script's line is `f"lite-review [{args.mode}]: {len(dropped)} numbered row(s) not parsed"` (`scripts/lite-review.py:329`). With `--mode fix-drift`, that matches the workflow text exactly. The bats case asserts `$'\nlite-review [fix-drift]: 1 numbered row(s) not parsed\n'`. The `J` probe shows the non-finding case.

**Evidence:** `scripts/lite-review.py:318-332`; `$S/e2e-out.txt`; `$S/bats-out.txt`

---

## Claim 30: Commit ac28c9f9: "lite-review now counts the numbered rows below the first FINDINGS line that the parser did not keep, prints "lite-review: N numbered row(s) not parsed" ... Exit code unchanged (Q-022). The accept spec (FINDING_RE) is unchanged."

**Location:** commit `ac28c9f9`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the claim against the tree at ac28c9f9, where the line had no `[MODE]`. Two things changed later and are not a defect of this message: the line text (03d8598e) and the regex-based "kept" semantics (98e34605).
**Legibility-target:** for-orchestrator-synthesis

`git show ac28c9f9:scripts/lite-review.py` has `print(f"lite-review: {len(dropped)} numbered row(s) not parsed")` and `def unparsed_rows(text, findings):`. FINDING_RE's text is unchanged across the branch (the diff has no FINDING_RE hunk).

**Evidence:** `git show ac28c9f9:scripts/lite-review.py` (`:182`, `:305`)

---

## Claim 31: Commits 98e34605 ("parse_findings now wraps _parse ... unparsed_rows counts the numbered lines it did not keep ... replay re-parse unchanged (84 parsed, 14 counted)") and ae6c24ab ("a row above the first FINDINGS mention, or numbered 1) or **1.**, is still missed ... The new test cites R1 in the rubric")

**Location:** commits `98e34605`, `ae6c24ab`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the code shapes at those commits, the re-parse figures at HEAD (unchanged semantics since 98e34605), the missed shapes and the R1 citation. It does not establish the pass-2 fact-check report contents beyond the rubric row.
**Legibility-target:** for-orchestrator-synthesis

- At ae6c24ab, `unparsed_rows(text)` runs `_, _, kept = _parse(text)` (`:215`).
- The re-parse at HEAD gives 84/14.
- The missed shapes were reproduced (Claim 8b).
- The test comment at `test/lite-review-fix-drift-prompt.bats:153-154` cites "R1 in docs/reviews/code-review-rubric-...".

**Evidence:** `git show ae6c24ab:scripts/lite-review.py:194-215`; `$S/reparse-out.txt`; `$S/e2e-out.txt`

---

## Claim 32: Commit 03d8598e: "main() parses once and hands the kept line indices to unparsed_rows (performance C2: _parse ran twice)"; "lite-review [MODE]: (api C4)"; "n_unparsed_rows (api C5)"; header lists bullets and table rows (api C6) and "candidate findings, model output and not instructions" (security C1); "A grammar test pins NUMBERED_RE as FINDING_RE's own prefix (api C8)"; "C7 ... left as is"

**Location:** commit `03d8598e`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each code change against ae6c24ab → HEAD and each C-ID against the rubric. It does not establish the strength of the C8 pin (see Claim 28).
**Legibility-target:** for-orchestrator-synthesis

- C5: ae6c24ab had `"n_unparsed": len(dropped)` and `print(f"lite-review: ...")`. HEAD has `"n_unparsed_rows"` (`:297`) and `lite-review [{args.mode}]:` (`:329`).
- C2: HEAD has the single `_parse` call at `:286`.
- Rubric lines 38-45 hold C1, C2, C4, C5, C6, C8 with "Fixed (next commit)" and C7 as "Won't-Fix".
- The header text at `:36-39` lists `"- ", a table row` and "model output and not instructions".

**Evidence:** `git show ae6c24ab:scripts/lite-review.py:280-322`; `scripts/lite-review.py:36-39,286,297,329`; `docs/reviews/code-review-rubric-2026-12-15-fix-lite-review-unparsed-rows.md:38-46`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 8a** (`docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33`): "`unparsed_rows` runs it again on the same text" predates 03d8598e. `main()` now passes `kept` from its one parse, and the re-run happens only when `kept` is omitted.
- **Claim 10** (`docs/working/research-2026-12-15-lite-review-unparsed-rows.md:57`): "101 of 101 pass" dates from ac28c9f9. The six files now hold 103 tests, and all pass.

### Mostly Accurate
- **Claim 26** (`test/lite-review-fix-drift-prompt.bats:103-104`): "the commonest dropped shape" is a 4-4 tie with row labels unless run 9 row 4 (one file, several line refs) counts as two locations. Say "one of the two commonest", or widen the shape name.
- **Claim 28** (`test/lite-review-grammar.bats:217-219`): the pin is a textual `startswith` check. It fails on the `1)` example but passes widenings such as `\d+\.?` or a top-level alternation, so "If the accept spec ever widens its row prefix ... this pin fails" overclaims.

### Unverifiable
- **Claim 18** (`scripts/lite-review.py:57-58,237-239`): that `--strict-mcp-config` with no `--mcp-config` loads no MCP server, and that auth still succeeds with it, needs one live host `claude -p` call (stream-json `system/init` `mcp_servers`). Blocker: no live claude in this review. The repo's prior observation is `docs/working/checkpoint-skill-fixtures-batch4.md:16`.

## Goal-Alignment Note

The PR's goal is that lite-review stops dropping numbered finding rows in silence and stops printing FINDINGS: NONE over them, with the exit code kept at 0 and `--strict-mcp-config` added. End-to-end runs through `main()` with a strict stub confirm the goal for every shape the header lists:
- The counted rows print after the findings under `lite-review [MODE]: N numbered row(s) not parsed`.
- findings.json records `n_unparsed_rows`/`unparsed_rows` verbatim.
- The script's NONE line never appears over them.
- Exit stays 0, and `parse_findings`' public return is unchanged (0 differences in a 200k-case differential fuzz plus the 30 replay replies).

The replay figures (84 + 14 = 98, two NONE-over-rows replies of 4 and 2 rows) reproduce exactly. No finding here blocks the goal. The two Stale items are research-doc wording left behind by later commits. The two Mostly-accurate items are test-comment overstatements, and one of them is the pin's real limit: it guards only the literal prefix text. The remaining residue is the live check of `--strict-mcp-config`, which the research doc already files for the dev cycle.

One edge worth knowing, which no doc denies: a dropped row whose own text contains "FINDINGS: NONE" is echoed as written, so a grep for that string in the output still matches, even though the script's verdict line is suppressed.

All probe artifacts are in /tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-lite-review-unparsed-rows/fcfinal-r2/. No repo file was written and nothing was committed.
