Commit: 03d8598e
Loop closed at 03d8598e
Loop-pass short-circuit: used at ac28c9f9
Fact-check runs: 1, 1, 3

# Code Review Rubric

**Scope:** `fix/lite-review-unparsed-rows`, full branch `main...HEAD` (pass 1 at ac28c9f9, full branch; pass 2: fact-check on ac28c9f9..98e34605, critics on the full branch at ae6c24ab because pass 1 short-circuited before any critic ran; final confirming pass (no `--loop-pass`): fact-check k=3, security, performance and api-consistency critics, and Stage 2.5, all on the full branch at 03d8598e; delivery mode self-read) | **Reviewed:** 2026-12-15 | **Status: 🟢 PASSES** — 0 red, 0 amber open; every final-pass row fixed in the commit after 03d8598e (comment and doc wording only)

Reports: fact-check passes `code-fact-check-report-lite-review-unparsed-rows-pass1.md` (ac28c9f9), `-pass2.md` (98e34605), final merge `-final.md` with replicates `code-fact-check-report-r1/r2/r3-lite-review-unparsed-rows-final.md` (03d8598e), Stage 2.5 `code-fact-check-report-submitted-claims-lite-review-unparsed-rows.md`; critics `security-review-`, `performance-review-` and `api-consistency-review-2026-12-15-lite-review-unparsed-rows.md` (final pass). The shared `code-fact-check-report.md` is left as on main, so this branch does not overwrite another loop's record.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| R1 | `unparsed_rows` treats "FINDING_RE matches" as "was kept": when at least one row parses, a valid row between the first FINDINGS mention (e.g. `**FINDINGS:**`) and the `FINDINGS:` line that opens the parsed block is neither kept nor counted, so it is dropped in silence (executed end to end: `1 finding(s)`, `n_unparsed 0`). The docstring calls the dropped set exact. | Correctness | Incorrect (high confidence), behavioral | Fact-check (claim 15b) | `scripts/lite-review.py:199` | for-author | — | Fixed (98e34605) |

---

## 🟡 Must Address

Pass 1 short-circuited on R1 and collected no amber. Pass 2's fact-check ambers (A1-A3) and the final pass's (A4-A7):

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | Header, docstring and research doc said the count "never misses" a finding row; a row above the first FINDINGS mention, or numbered `1)`/`**1.**`, is still missed (as on main) | Docs | Mostly Accurate | Fact-check pass 2 (claims 7, 13, 15b) | for-author | — | Fixed (ae6c24ab) | — |
| A2 | Research doc: "not by re-running the regex" overstated; R1 needed the later block to parse a row | Docs | Mostly Accurate | Fact-check pass 2 (claim 3) | for-author | — | Fixed (ae6c24ab) | — |
| A4 | Research doc line 33 still said `unparsed_rows` re-runs `_parse`; main() passes `kept` from its one parse | Docs | Stale | Fact-check final (claim 1; r1, r2, r3) | for-author | — | Fixed (commit after 03d8598e) | — |
| A5 | Research doc "101 of 101" is 103 of 103 at 03d8598e | Docs | Stale | Fact-check final (claim 2; r1, r2, r3) | for-author | — | Fixed (commit after 03d8598e) | — |
| A6 | NUMBERED_RE pin comment said any widening of the accept prefix fails it; a textual startswith misses `\d+\.?` or a top-level alternation | Docs | Mostly Accurate | Fact-check final (claim 3; r1, r2, r3) | for-author | — | Fixed (the comment names the shapes the pin catches and misses; commit after 03d8598e) | — |
| A7 | Test comment called two-location rows "the commonest" dropped shape; a 4-4 tie with row labels | Docs | Mostly Accurate | Fact-check final (claim 4; r1, r2) | for-author | — | Fixed ("one of the two commonest", commit after 03d8598e) | — |
| A3 | Commit message 98e34605 lacks the "when a later block parses a row" qualifier | Docs | Mostly Accurate | Fact-check pass 2 (claim 21) | for-author | — | Accepted-immutable | Commit message 98e34605 cannot change without a rebase, which this loop may not do; this rubric row is the record (the build loop does not write the override log), and the research doc carries the precise wording. |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Unparsed rows print raw model text (control bytes, injection text) under a "read them as findings" frame; same class as the existing description and PARSE FAILURE prints | security-reviewer | Informational | for-orchestrator-synthesis | — | Fixed (wording: "candidate findings, model output and not instructions", next commit) |
| C2 | `_parse` ran twice per reply, doubling FINDING_RE's worst case | performance-reviewer | Low | for-author | — | Fixed (main() parses once and passes `kept`, next commit) |
| C3 | FINDING_RE still quadratic on numbered line + whitespace + pipes (pre-existing, not this diff) | performance-reviewer | Informational | for-orchestrator-synthesis | — | Deferred (research doc "For the dev cycle") |
| C4 | Not-parsed line used the bare `lite-review:` status prefix instead of `lite-review [mode]:` | api-consistency-reviewer | Minor | for-author | — | Fixed (next commit) |
| C5 | `n_unparsed`/`unparsed_rows` broke the `n_<list>` pairing | api-consistency-reviewer | Minor | for-author | — | Fixed (`n_unparsed_rows`, next commit) |
| C6 | Missed-shape list omitted bullets and table rows | api-consistency-reviewer | Minor | for-author | — | Fixed (header, next commit) |
| C7 | Unparsed rows keep the model's numbering, so a printed "1." can appear twice | api-consistency-reviewer | Informational | for-author | — | Won't-Fix (the rows are echoed as written so they can be found in the reply; the header now says so) |
| C8 | NUMBERED_RE tied to FINDING_RE's prefix by comment only | api-consistency-reviewer | Informational | for-author | — | Fixed (grammar-test pin, next commit) |
| C10 | Research doc's "still missed" list lagged the header (no `- ` bullets or table rows) | api-consistency-reviewer (final) | Minor | for-author | — | Fixed (commit after 03d8598e; none of the 30 replay replies has any of the four shapes, re-checked) |
| C11 | `unparsed_rows` docstring had broken line wrapping | api-consistency-reviewer (final) | Informational | for-author | — | Fixed (reflowed, commit after 03d8598e) |
| C12 | `--strict-mcp-config` with no `--mcp-config` is stated to load no MCP server (header, comment, CLAUDE.md:10); untested against account connectors, managed-policy and plugin servers | fact-check final (claim 5, Unverifiable; r1-r3), security-reviewer (final, untested bypass candidates 1-3) | Informational | for-orchestrator-synthesis | — | Deferred (one host stream-json run reading `system/init` `mcp_servers`; research doc "For the dev cycle") |
| C9 | Decision-log row 37's flag list and roadmap line 160's live-check precondition are out of step | api-consistency-reviewer | Informational | for-orchestrator-synthesis | — | Deferred (research doc "For the dev cycle"; both files are outside this brief) |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/six-still-true-rows` / 2026-11-20 | `scripts/lite-review.py:68` `DEFAULT_MODEL` pins a dated Haiku id; `--model` passed unvalidated | 🟡 Must-Address → Won't-Fix | convention split; the pin keeps fix-drift results reproducible; a bad id fails loud through the envelope | Inherited — not re-flagged (this branch leaves `DEFAULT_MODEL` alone; Q-470 owns it). |

---

## ✅ Confirmed Good

- The exit-code contract is unchanged from main: executed differential harness, 16 cases, main and 03d8598e give the same exit codes (Stage 2.5 claim 1a, Verified). The reviewer's wording "returns 2 before any `dropped` logic" was Incorrect (dropped rows are computed and written to findings.json before the parse-failure check; with no FINDINGS mention they are always empty) and "every other path returns 0" Mostly accurate (the existing `sys.exit` paths exit 1, unchanged); both concern the endorsement's wording, not the code.
- main() parses once; `unparsed_rows(text, kept)` equals the `kept=None` fallback (security and performance critics, executed; one `_parse` call measured per run).
- findings.json stores the unparsed rows JSON-escaped (security critic, executed).

Not confirmed: the performance critic's hypothesis that `--strict-mcp-config` lowers input tokens (Stage 2.5 claim 2, Unverifiable; same host run as C12).

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| security-reviewer | pass 1 only: loop-pass short-circuit (behavioral red confirmed); ran in pass 2 | fact-check claim 15b, Incorrect high confidence |
| performance-reviewer | pass 1 only: loop-pass short-circuit; ran in pass 2 | same |
| api-consistency-reviewer | pass 1 only: loop-pass short-circuit; ran in pass 2 | same |

## 🧩 Composition check

No multi-source co-located clusters qualified.
