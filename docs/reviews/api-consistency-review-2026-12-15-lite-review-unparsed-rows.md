Commit: ae6c24ab

# API Consistency Review: fix/lite-review-unparsed-rows

**Scope:** `git diff main...HEAD` in /workspace/.worktrees/wt-2026-12-15-lite-review-unparsed-rows (commits ac28c9f9, 98e34605, ae6c24ab). Files: `scripts/lite-review.py`, `test/lite-review-fix-drift-prompt.bats`, `workflows/review-fix-loop.md`, `CLAUDE.md`, `docs/failure-patterns.md`, `docs/working/research-2026-12-15-lite-review-unparsed-rows.md`. `docs/reviews/` excluded.
**Date:** 2026-12-14
**Based on:** the orchestrator's fact-check summary for passes 1 and 2 (no Incorrect verdicts open; `parse_findings` return is identical to main on 23 probes and 30 replay replies; the live effect of `--strict-mcp-config` is unverifiable).

## Baseline Conventions

- **Stdout lines in lite-review.py.** Result lines carry the mode: `lite-review [{mode}]: FINDINGS: NONE (...)` and `lite-review [{mode}]: N finding(s):` (lite-review.py:312, 315). Status and error lines use a bare `lite-review:` prefix: empty diff (263), diff too large (266), call failed (275), not JSON (242), PARSE FAILURE (309). Parsed rows print renumbered from 1, as `  i. loc | Sev | domain | title`, with the description on a second line (316-319).
- **Exit codes.** 0 means clean or findings (Q-022: unparsed rows never stop the loop). 2 means PARSE FAILURE. A `sys.exit(str)` (exit 1) means a call or input failure.
- **Record schema (findings.json).** Snake_case. Count and list come as a pair named `n_<list>` + `<list>`: `n_findings` / `findings` (lite-review.py:288-289; cross-model-review.py:550-551 uses the same pair). Every key is always present.
- **Parser API.** `parse_findings(text) -> (rows, parse_ok)` in both lite-review.py:141 and cross-model-review.py:320. `test/lite-review-grammar.bats:22-30` loads the module by path, because the file name has a hyphen.
- **Regex constants.** Uppercase `*_RE` at module level (`FINDING_RE`; cross-model also has `FINDINGS_NONE_RE` and `FINDINGS_HEADER_RE`).
- **Headless flag set.** `test/skills/generate-reports.bash:228` already passes `--strict-mcp-config` (`--strict-mcp-config --restricted --safe-mode)`). The commented flag rationale at 76-90 is the house pattern; lite-review's "Backend notes" header follows it.
- **Consumers found.** No script or test outside lite-review's own suites reads its stdout or findings.json. I grepped scripts/, skills/, workflows/, test/, hooks/, guides/ and the `research/fix-drift-replay` branch. That branch's `findings.json*` readers are cross-model `findings.jsonl` readers. The callers are LLM agents following workflows/pr-prep.md:252-255 and workflows/review-fix-loop.md:128-160.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `unparsed_rows(text)` | function | `parse_findings`, `stage1_candidates`, `jaccard` | `scripts/lite-review.py:141`, `scripts/cross-model-review.py:348,374` | Consistent: lower_snake, takes `text` like `parse_findings`, and noun-phrase helpers exist in the sibling script |
| `_parse(text)` | function (private) | none: no `def _` in `scripts/*.py` besides this one | none, searched `rg '^def _' scripts/*.py` | Private helper, standard Python convention; no consumer-facing name, so no finding |
| `NUMBERED_RE` | module constant | `FINDING_RE`, `FINDINGS_NONE_RE`, `FINDINGS_HEADER_RE` | `scripts/lite-review.py:~122`, `scripts/cross-model-review.py:153` | Consistent: `*_RE` shape |
| `n_unparsed` | record field | `n_findings`; `"unparseable"` (cross-model `excluded`) | `scripts/lite-review.py:288`, `scripts/cross-model-review.py:551,627` | Inconsistent pairing: `n_<list>` precedent gives `n_unparsed_rows`; see F2 |
| `unparsed_rows` | record field | `findings`; `unparsed` (local var for parse_ok=false runs) | `scripts/lite-review.py:289`, `scripts/cross-model-review.py:580-583` | Name OK on its own, but it does not pair with `n_unparsed`, and "unparsed" means a whole failed run in the sibling harness; see F2 |
| `lite-review: N numbered row(s) not parsed` | stdout line | `lite-review [mode]: N finding(s):`; `lite-review: PARSE FAILURE - raw output:` | `scripts/lite-review.py:309,312,315` | Uses the status/error prefix for a result line; see F1 |
| `lite-review [mode]: 0 finding(s):` | stdout line (new value) | same line with N≥1 | `scripts/lite-review.py:315` | Consistent shape; N=0 is a new value, documented in header and review-fix-loop.md |
| `--strict-mcp-config` | CLI flag passed | same flag in generate-reports | `test/skills/generate-reports.bash:228` | Consistent with the other live headless call and with CLAUDE.md's rule |
| `STUB_ENVELOPE`, `stub_reply` | test env var / helper | `STUB_PROMPT` | `test/lite-review-fix-drift-prompt.bats:14` | Consistent: `STUB_*` |

## Findings

#### F1. The not-parsed count line uses the status/error prefix, not the result prefix

**Severity:** Minor
**Location:** `scripts/lite-review.py:320-324`
**Move:** 2 (naming against the grain), 7 (asymmetry)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: result lines carry `lite-review [{args.mode}]:` and status/error lines carry bare `lite-review:`, both used in scripts/lite-review.py:242,263,266,275,309 (bare) and 312,315 (moded).

Evidence (scripts/lite-review.py:309, 312, 315, 322):
```
        print(f"lite-review: PARSE FAILURE - raw output:\n{text}")
        print(f"lite-review [{args.mode}]: FINDINGS: NONE "
    print(f"lite-review [{args.mode}]: {len(findings)} finding(s):")
        print(f"lite-review: {len(dropped)} numbered row(s) not parsed")
```
The not-parsed line belongs to the result block: it follows the `finding(s):` header and the workflow tells the reader to treat its rows as findings. But it takes the prefix every failure line uses (PARSE FAILURE, call failed, not JSON). An agent skimming loop output could read it as an error, and the mode is missing from the only line that says rows were lost. This is probably deliberate, since a distinct prefix is easy to grep, and the tests and review-fix-loop.md:157 pin the exact text. Changing it now costs a test edit and a doc edit; after merge, every caller project's habit of reading it. Low consumer impact either way.

**Recommendation:** Either use `lite-review [{mode}]: N numbered row(s) not parsed` (and update the four test assertions and review-fix-loop.md:157), or keep it and add one clause to the header's "Output:" paragraph saying it is a result line despite the bare prefix.

#### F2. findings.json count/list pair breaks the `n_<list>` naming, and "unparsed" means something else in the sibling harness

**Severity:** Minor
**Location:** `scripts/lite-review.py:290-291`
**Move:** 2, 7
**Confidence:** High
**Legibility-target:** for-author

Precedent: count and list named `n_<list>` + `<list>`, used in scripts/lite-review.py:288-289 and scripts/cross-model-review.py:550-551.

Evidence (scripts/lite-review.py:288-291):
```
        "n_findings": len(findings),
        "findings": findings,
        "n_unparsed": len(dropped),
        "unparsed_rows": dropped,
```
Evidence (scripts/cross-model-review.py:580-581, 627):
```
    unparsed = [r for r in runs if r.get("parse_ok") is False]
    if unparsed:
               "excluded": {"errored": len(errored), "unparseable": len(unparsed)},
```
The existing pair is `n_findings`/`findings`, so the new pair by that grammar is `n_unparsed_rows`/`unparsed_rows`. A consumer guessing one key from the other gets it wrong. In the harness that copies this grammar, "unparsed" also names runs with `parse_ok == false`, a whole-reply failure, while here it names rows inside a reply that parsed. Anyone merging records across the two (the harness is headed for the SWRBench fork) could conflate the two meanings. No programmatic consumer exists yet, so renaming before merge is free. After merge, the keys sit in on-disk artifacts.

**Recommendation:** Rename to `n_unparsed_rows` (keep `unparsed_rows`) before merge, and update the one bats assertion (`r["n_unparsed"]`) and the header/research mentions.

#### F3. The documented list of missed shapes omits bulleted and table rows, which still print "FINDINGS: NONE"

**Severity:** Minor
**Location:** `scripts/lite-review.py:27-36`; `workflows/review-fix-loop.md:157-160`
**Move:** 3 (consumer contract: documentation drift), 8
**Confidence:** High (probed)
**Legibility-target:** for-author

Evidence (scripts/lite-review.py:34-36):
```
never prints "FINDINGS: NONE" over them. Read them as findings; the count can
also hold a numbered line that is not one, and a row above the first
mention or numbered another way ("1)", "**1.**") is still missed. The exit code stays 0 either way
```
Evidence (test/lite-review-grammar.bats:93-94, the existing contract note this output still violates for these shapes):
```
  # parse_ok stays true because the block was emitted, but no rows survive —
  # callers must not read "no rows" as "clean" without checking the raw text.
```
I ran the branch's `parse_findings` and `unparsed_rows` in a scratch dir. `FINDINGS:\n- a.py:3 | High | bug | T | D`, the same row with `* `, and a markdown-table row `| 1 | a.py:3 | High | ...` each give 0 parsed rows and `unparsed_rows == []`. So `main()` prints `FINDINGS: NONE` over a well-formed finding in a bullet or a table. The header's sentence that it prints NONE only when there is "no numbered line" is literally true. But the list of shapes "still missed" names only `1)` and `**1.**`, and review-fix-loop.md:157-160 says nothing about missed shapes at all. A reader may take the new line as covering every dropped row. None of the 30 replay replies used these shapes, so this is a documentation gap, not a regression: main behaved the same.

**Recommendation:** Add bullets (`-`/`*`) and table rows to the header's "still missed" parenthetical. Optionally add one clause to review-fix-loop.md ("a bulleted or table-formatted reply can still print FINDINGS: NONE"). Widening `NUMBERED_RE` is a separate decision; the research doc's follow-up unit is the right place for it.

#### F4. Unparsed rows keep the model's numbering, so a printed "1." can appear twice

**Severity:** Informational
**Location:** `scripts/lite-review.py:316-324`
**Move:** 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

Evidence (scripts/lite-review.py:316-318, 323-324):
```
    for i, f in enumerate(findings, 1):
        loc = f"{f['path']}:{f['lines']}" if f["lines"] else f["path"]
        print(f"  {i}. {loc} | {f['severity']} | {f['domain']} | {f['title']}")
        for row in dropped:
            print(f"  {row.strip()}")
```
Parsed rows are renumbered from 1, while dropped rows print the model's own number at the same two-space indent. The branch's own R1 test (test/lite-review-fix-drift-prompt.bats:161-163) produces `  1. guide.md:3 | Low | docs | Below` and then `  1. guide.md:2 | Low | docs | Above | D`. The two blocks also lay out differently (title, then description on a second line, against one raw line). The header line separates them, so the impact is small: an agent citing "finding 1" is ambiguous.

**Recommendation:** Optional. Print dropped rows under a distinct marker (e.g. `  ? <row>`) or continue the numbering. Leave as is if the verbatim echo is the point.

#### F5. NUMBERED_RE depends on FINDING_RE's prefix by a comment only

**Severity:** Informational
**Location:** `scripts/lite-review.py:190-191`
**Move:** 1, 3
**Confidence:** Medium
**Legibility-target:** for-author

Evidence (scripts/lite-review.py:190-191):
```
# A numbered row: FINDING_RE's own prefix, so every parsed row is one of these.
NUMBERED_RE = re.compile(r"^\s*\d+\.")
```
The repo's convention for a regex shared across a contract is a test pin: test/cross-model-review-parse.bats:24 pins `FINDING_RE` byte-identical to the owner's copy. Here, if a later accept-spec change (the research doc's own follow-up unit) widens `FINDING_RE`'s prefix, say to `1)`, rows of the new shape that still fail would not be counted. Nothing would fail. Today the two match, and the line-index `kept` set prevents double counting.

**Recommendation:** When the follow-up accept-spec unit lands, add a grammar test asserting that every line `FINDING_RE` matches also matches `NUMBERED_RE`. It is cheap now too.

#### F6. Recorded flag lists and the roadmap's precondition for this flag are now out of step

**Severity:** Informational
**Location:** `docs/decisions/log.md:61` (row 37); `docs/roadmap.md:160`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence (docs/decisions/log.md:61, excerpt of row 37):
```
| 37 | 2026-08-20 | **The lite review path's loop consumer runs on the Claude subscription, not OpenRouter.** New `scripts/lite-review.py`: headless `claude -p` (Haiku default, custom `--system-prompt`, `--tools ""`, empty non-repo cwd → no CLAUDE.md discovery, ~7.5k-token harness overhead vs ~33k default; NOT `--bare`, which disables OAuth).
```
Evidence (docs/roadmap.md:160):
```
- **`scripts/lite-review.py` passes no `--strict-mcp-config`.** Signal: the self-improvement removal loop's review (branch `chore/retire-self-improvement`, Q-428) found that account MCP connectors stay reachable from the diff the lite reviewer reads; the branch's reworded headless rule names the gap. Would change: the call adds `--strict-mcp-config` (a line and a test), after a live check that subscription auth still works with it.
```
- Row 37's flag list now lacks `--strict-mcp-config`. The research doc already records this. I am reporting it, not proposing a docs/decisions edit.
- Rows 48 and 49 still hold: `parse_findings`' signature and return are unchanged, so row 49's contract tests stand.
- Row 54 still holds: `FINDING_RE` is unchanged.
- The roadmap revisit trigger made this flag conditional on a prior live check. The branch ships the flag first and files the live check as "not a gate". The downside is bounded: a rejected flag or an auth failure gives a non-JSON stdout (`sys.exit`, lite-review.py:242) or a failed envelope (`sys.exit`, 275). Either is a loud non-zero exit in caller projects, never a silent "FINDINGS: NONE".
- Once merged, roadmap:160 describes a closed gap.
- The CLAUDE.md edit (dropping "does not pass it yet") is now accurate for both live calls: generate-reports.bash:228 already passes the flag.

**Recommendation:** For synthesis: note that the roadmap precondition was waived, and why that is fail-loud. Retire roadmap:160 at the cycle and queue row 37's addendum and the live check with Q-470 (the open model-pin question), as the research doc suggests.

## What Looks Good

- **Backward compatibility.**
  - `parse_findings` keeps its `(findings, parse_ok)` signature by wrapping `_parse`, so `test/lite-review-grammar.bats` and anything else loading by path see no change.
  - The exit codes are unchanged (Q-022 honored).
  - The new findings.json keys are additive and always present (no nullability gap).
  - The PARSE FAILURE path is unaffected: no `FINDINGS` mention gives `[]` from `unparsed_rows`.
- **Semantic change in the right direction.** `0 finding(s):` in place of `FINDINGS: NONE` when rows were dropped is the one deliberate output change. Agents treat `FINDINGS: NONE` as clean, so turning false-clean into not-clean is the safe direction. The header, review-fix-loop.md:157-160 and FP-211 all document it.
- **Flag choice and test.** `--strict-mcp-config` sits last, with a rationale comment, mirroring generate-reports.bash. The exact-argv stub now refuses both the 10-argument call and a substituted 11th flag. That is a strict stub, per the repo's test rule.
- **Count by line index.** Counting dropped rows by line index rather than by regex (R1 fix) keeps "kept" defined by one source of truth.
- **Naming.** `NUMBERED_RE`, `unparsed_rows`, `STUB_ENVELOPE` and `stub_reply` follow their neighbors' shapes.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | Not-parsed line uses the status/error prefix, not `lite-review [mode]:` | Minor | `scripts/lite-review.py:320-324` | Medium |
| F2 | `n_unparsed`/`unparsed_rows` breaks the `n_<list>` pair; "unparsed" means failed runs in cross-model | Minor | `scripts/lite-review.py:290-291` | High |
| F3 | Missed-shape list omits bullets and tables, which still print FINDINGS: NONE | Minor | `scripts/lite-review.py:27-36`, `workflows/review-fix-loop.md:157-160` | High |
| F4 | Dropped rows keep the model's numbers; "1." can appear twice | Informational | `scripts/lite-review.py:316-324` | High |
| F5 | NUMBERED_RE tied to FINDING_RE's prefix by comment only | Informational | `scripts/lite-review.py:190-191` | Medium |
| F6 | Decision-log row 37 flag list and roadmap:160 precondition out of step | Informational | `docs/decisions/log.md:61`, `docs/roadmap.md:160` | High |

## Overall Assessment

The change is consistent with lite-review's API and backward compatible for every consumer I could find. The Python parser API, the exit codes and the existing stdout and findings.json shapes are preserved. The additions are always-present fields and one new stdout line, and the one changed behavior (no `FINDINGS: NONE` over dropped rows) moves false-clean output toward not-clean, which is the intended fix. No consumer inside the repo parses the output, and the callers in other projects are agents following review-fix-loop.md, which the branch updated. Nothing is Breaking or Inconsistent. The three Minor items can be fixed in place before merge, and F2 is the only one whose cost rises after merge, since the key names reach on-disk artifacts. F6 is for the cycle record, not a fix round.

## Goal-Alignment Note

- **Success criterion (restated verbatim):** "An API-consistency review structured per the api-consistency-reviewer skill, returned in full as your final message."
- **Answered:** I reviewed the full `main...HEAD` diff, excluding docs/reviews/. I traced consumers of stdout and findings.json across scripts, skills, workflows, test, test/skills, guides, hooks, cross-model-review.py with its tests, and the `research/fix-drift-replay` branch. I checked decision-log rows 37, 48, 49 and 54 and CLAUDE.md's headless-call rule against the change.
- **Out of scope:** whether `--strict-mcp-config` works live (no live claude here); security and performance of `unparsed_rows`, which runs `_parse` twice on the same text, a trivial cost; consumers in other projects, which I cannot read.
- **Escalate:** none blocking. F6's waived roadmap precondition (a live check before adding the flag) is worth one line in the synthesis.
- **Decisions I made:**
  - I treated `_parse` as private and filed no finding for it.
  - I rated F1 Minor rather than Inconsistent, because the bare prefix may be deliberate for grepping.
  - My only probe was a pure-function check in /tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-lite-review-unparsed-rows/api, run under `timeout`. It has exited, and no process I started is still running. No repo files were edited.
