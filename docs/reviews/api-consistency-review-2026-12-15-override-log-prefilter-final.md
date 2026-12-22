Commit: aa3530c3

# API Consistency Review: feat/override-log-prefilter (iteration 5, final confirming pass)

**Scope:** `git diff refs/heads/main...aa3530c3`, the whole branch. Under review: `scripts/override-log-prefilter.py` (its CLI: flags, exit codes and the output format Step 3.5 parses), `skills/code-review/SKILL.md` Step 3.5 plus lines 73 and 1348-1350, the `Scan:` line in `skills/code-review/references/rubric.md` and the golden fixture, `test/scripts/override-log-prefilter.bats`, `workflows/review-fix-loop.md`, and the branch's commit messages. Earlier passes' review reports are context only.
**Date:** 2026-12-15
**Based on:** the Stage-1 merged fact-check summary (k=3, `docs/reviews/code-fact-check-report-2026-12-15-override-log-prefilter-final.md`), and the earlier API reviews `docs/reviews/api-consistency-review-2026-12-14-override-log-prefilter-pass2.md` and `-final.md`.

## Baseline Conventions

I re-checked the baseline at aa3530c3. It is unchanged from the 2026-12-14 passes:

- **Sibling Python CLIs** (`scripts/canon-instance.py`, `scripts/lite-review.py`, `scripts/cross-model-review.py`, `scripts/harness-feedback.py`):
  - flags are long and kebab-case;
  - the diff-range flag is `--range` (`lite-review.py:264`, `cross-model-review.py:397`);
  - each script starts its stderr refusal line with `<script>: ` (`canon-instance.py:259,262`);
  - `main(argv)` returns the exit code to `sys.exit`.
- **Installed skills** call tools as `~/.claude/scripts/<name>`.
- **Machine-read rubric lines** (`Commit:`, `Fact-check runs:`) are `Label: value` lines whose grammar `references/rubric.md` states. `Fact-check runs:` is also pinned by `test/skills/code-review-format-contract.bats:42-56` and parsed by `scripts/lib/rubric-check.sh:111-112`.
- **Line splitting inside this script.** Since R6's fix (36a87982), the diff side reads git output as bytes and splits only on `\n` (`scripts/override-log-prefilter.py:64`, `:80`). So for this script's own inputs, "a line" means a `\n`-terminated line.

### Do the earlier API findings still hold?

| Earlier finding | Status at aa3530c3 |
|---|---|
| Pass-2 F1: repo-relative script path | **Holds.** SKILL.md:173 calls `python3 ~/.claude/scripts/override-log-prefilter.py`. |
| Pass-2 F5 (`<rules>`) and F7 (`--help`, metavar `RANGE`) | **Hold.** |
| Pass-2 F3, F4, F6: exit codes, no `--repo`, tag names | Won't-Fix (C9). Not re-raised; the facts have not changed. |
| Final F1: `Scan:` grammar and contract case | **Grammar fixed.** rubric.md:131-132 now says the line "has exactly two forms", and this branch's own rubric (line 78, `Scan: pre-filter, 357 of 1052 rows`) now uses one of them. The contract test is Deferred (C13) and not re-raised. |
| Final F2: Step 3.5 never passed `--branch` | **Holds.** SKILL.md:173 now passes `--branch <branch under review>`. |

## Name-Pattern Audit

Since 3a725bde the branch adds no new public names. The table below re-audits every public name the branch introduces, so this pass stands on its own.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `override-log-prefilter.py` | script name | `canon-instance.py`, `lite-review.py`, `cross-model-review.py` | `scripts/*.py` | Consistent (kebab-case; `claude_config_audit.py` is the lone snake_case outlier) |
| `--range RANGE` | CLI flag | `--range` in lite-review and cross-model-review | `scripts/lite-review.py:264`, `scripts/cross-model-review.py:397` | Consistent. It takes the same A..B / A...B forms as SKILL.md Step 1's `--range abc123..def456` |
| `--log PATH` | CLI flag | none | none: searched `scripts/` for `--log` | New. The name is plain and fits the kebab-case flag style |
| `--branch NAME` | CLI flag | none | none: searched `scripts/` for `--branch` (only `git check-ref-format --branch` in `scripts/lib/dev-cycle-read.sh:532`) | New. Step 3.5 now passes it |
| `override-log-prefilter: <gap>` (stderr) | error message | `canon-instance: refused: …`, `lite-review: …` | `scripts/canon-instance.py:259-262`, `scripts/lite-review.py:256` | Consistent |
| `# override-log-prefilter: N of M rows (…)` / `# no row reaches this diff by any rule` | stdout summary lines | none (no sibling prints a `#` summary for a skill to parse) | none: searched `scripts/*.py` | New. Step 3.5 and the `Scan:` line read it consistently |
| `L<line> <rules>` row prefix; tags `path`, `subsystem`, `mention`, `ident`, `branch`, `commit`, `nopath` | output field and enum | Step 3.5's location, category and substantive rules | `skills/code-review/SKILL.md:175-177` | Tag names: C9 Won't-Fix. The meaning of `<line>` drifts (F1) |
| Exit 0 / 1 / 2 | exit codes | canon-instance (1 = refused, 2 = usage) | `scripts/canon-instance.py:239,260,263` | C9 Won't-Fix, not re-raised |
| `Scan: pre-filter, <N> of <M> rows` / `Scan: full read (<…>)` | rubric line | `Commit:`, `Fact-check runs:` | `skills/code-review/references/rubric.md:20,31` | Consistent in shape. The parenthetical's content is undefined for two exits (F2) |

## Findings

#### F1. The log is split into lines differently from the diff, so `L<line>` stops matching the file's line numbers and a `|---`-led row tail is dropped with exit 0

**Severity:** Minor
**Location:** `scripts/override-log-prefilter.py:125-126`, `:139`; the contract is at `:9`, `:24-28`; compare `:64`, `:80`
**Move:** 7 (asymmetry: one input splits on `\n`, the other on every Unicode line boundary), 3 (consumer contract: the exit list and the `L<line>` field)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
```
scripts/override-log-prefilter.py:64:        # Bytes: text mode would turn a stray \r inside a line into a newline.
scripts/override-log-prefilter.py:80:    for line in diff_text.split("\n"):  # not splitlines(): \f or \r inside a line
scripts/override-log-prefilter.py:125:        with open(log_path, encoding="utf-8") as fh:
scripts/override-log-prefilter.py:126:            lines = fh.read().splitlines()
scripts/override-log-prefilter.py:139:        elif line.strip() and not line.startswith("|---"):
scripts/override-log-prefilter.py:24: Exit 0: a `#` summary line (and `# no row reaches...` if none), the table
scripts/override-log-prefilter.py:25: header, the rows; --help also exits 0. Exit 2 (bad arguments or range, git
scripts/override-log-prefilter.py:26: failed, an empty diff, an unreadable log, a table line above the header, an
scripts/override-log-prefilter.py:27: undated table line): a stderr line names the gap; the caller reads the log in
scripts/override-log-prefilter.py:28: full, as on exit 1 (a crash). Unread input is never "no rows" (FP-070, FP-120).
```
(`read_rows`, `:123-146`, was read whole. The lines not quoted are the `## Entries` and header checks and the final `return header, rows`.)

R6's fix set the rule for this script: a line ends only at `\n`. The log side still uses text-mode universal newlines and then `str.splitlines()`. That breaks a line at `\r`, `\f`, `\v`, `\x1c`-`\x1e`, U+0085, U+2028 and U+2029. Two parts of the documented interface change as a result.

**1. `L<line>` drifts.** The research doc says the prefix lets "a rubric … cite the log line", and readers check that line with `grep -n` or an editor. Probe (scratch repo; the log's row on file line 7 ends in `|\f`):

```
grep -n:   8:| 2026-01-02 | `b` | names `scri…
prefilter: L9 path | 2026-01-02 | `b` | names `scripts/tool.sh:1` | x | y | z |
```

Every later row is off by one. The stderr line number in refusals is off by one too (fact-check Claim 1, r1).

**2. A row is lost with exit 0.** If a row has U+2028 followed by `|---`, the part after the break is skipped as if it were the table separator. Probe: a single row ``on `elsewhere/q.sh`<U+2028>|--- and `scripts/tool.sh:4` …``, with `scripts/tool.sh` changed:

```
rc=0
# override-log-prefilter: 0 of 1 rows (log 171 bytes, rows below 66 bytes); range main...HEAD, 1 cha…
# no row reaches this diff by any rule
```

The header promises the opposite on both counts: an undated table line exits 2, and "Unread input is never 'no rows'". Step 3.5 trusts exit 0 plus the summary line, so it would write `Scan: pre-filter, 0 of 1 rows` and the sentinel. The fact-check reached the same mechanism (Claim 1, r2 E7) and escalated it to security and the orchestrator. My angle here is the contract: the script now has two meanings of "line", and the one consumers see (`L<line>`) is the one that disagrees with the file.

Impact today is nil. The fact-check found none of these characters in the live log. The log takes pasted text, though, and U+2028 and a stray `\r` are the copy-paste shapes R6 was fixed for.

**Recommendation:** Read the log the way the diff is read: `open(..., encoding="utf-8", newline="")` (or bytes) and `.split("\n")`, dropping one trailing `\r` per line. Accept `|---` only on the line directly after the `| Date |` header; any other `|---` line should exit 2 like an undated line. A golden-case line with `\f` at a row's end would pin both.

#### F2. The `Scan: full read (…)` form leaves its parenthetical undefined for a crash (exit 1) and for a run that prints no stderr

**Severity:** Informational
**Location:** `skills/code-review/references/rubric.md:131-132`; `skills/code-review/SKILL.md:173`
**Move:** 3 (consumer contract), 8 (the "absent value" case)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
skills/code-review/references/rubric.md:131: The `Scan:` line stays either way and has exactly two forms: `Scan: pre-filter, <N> of <M> rows`
skills/code-review/references/rubric.md:132: from its summary line, or `Scan: full read (<its stderr line, or the scope>)` (SKILL.md Step 3.5).
skills/code-review/SKILL.md:173: … or when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary (do not pipe it or drop its stderr, which names what it could not read; a missing installed copy fails the same way). Either way, the rubric's `## ↩️ Considered Overrides` section opens with one line saying how the scan ran: `Scan: pre-filter, <N> of <M> rows` (from the summary line), or `Scan: full read (<the stderr line, or the scope>)`. … [the rest of the paragraph introduces the three match checks]
```

"The stderr line" fits exit 2, which always writes exactly one `override-log-prefilter: …` line. It also fits a missing installed copy, where python3 prints one line. Step 3.5 sends two other cases to a full read, and the grammar does not say what goes in the parentheses for either:

- **Exit 1 (a crash).** Stderr is a multi-line traceback. The fact-check's E9 case (`PYTHONIOENCODING=ascii`) is one: the summary line is printed, then the traceback.
- **No stderr at all.** A run the Bash tool kills at its timeout prints nothing, which is the case override-log row C15 relies on.

The scope is a git range in both cases, so "or the scope" does not apply. Whoever writes the rubric has to improvise, and "exactly two forms" then fails quietly. This is a grammar gap, not the missing contract test that C13 defers. No parser reads the line today.

**Recommendation:** Name the fallbacks in rubric.md, for example: "the last stderr line, or `exit <N>` when stderr is empty". Or relax "exactly two forms" to "two forms; the parenthetical is free text".

#### F3. Only the rubric gets the `Scan:` line; Deliverable 1's `Considered overrides` section still cannot tell a pre-filtered "none matched" from a full read

**Severity:** Informational
**Location:** `skills/code-review/SKILL.md:173-174` (the `Scan:` line is required only in the rubric); `skills/code-review/references/chat-synthesis.md:15-26` (unchanged by this branch)
**Move:** 7 (asymmetry between the two deliverables that SKILL.md:73-74 says must carry the same override result)
**Confidence:** High on the fact, Low on the impact
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
skills/code-review/SKILL.md:73: Scan `docs/reviews/override-log.md` during Step 3.5 of "Before You Begin" (through its pre-filter script) and surface every
skills/code-review/SKILL.md:74: matching row in both deliverables. When the scan returns nothing, emit the "no prior overrides
skills/code-review/references/chat-synthesis.md:26: If Step 3.5 found no matching rows, render the section with the single line: "No prior overrides matched this diff." The heading must still appear so absence is auditable across runs.
```

SKILL.md:73-75 explains the sentinel this way: without it "nobody can tell a clean scan from a skipped one". The pre-filter adds a third state, a narrowed scan. The branch records that state only in the rubric. The chat deliverable renders the same sentinel with no indication of how the scan ran. The rubric is the durable record, so leaving the chat out is defensible. But nothing says the choice was deliberate.

**Recommendation:** Add one clause to chat-synthesis.md ("…and the rubric's `Scan:` line"), or say in SKILL.md:173 that the `Scan:` line belongs to the rubric only.

## What Looks Good

- **Earlier API findings are closed.** The installed-copy call, `--branch` passed explicitly, `L<line> <rules>`, the full `--help` text, and a `Scan:` grammar stated as two exact forms.
- **R6's diff-side fix is a clean contract fix.** Reading bytes and splitting on `\n` makes "a changed line" mean what git means by it. All three fact-check replicates confirmed it holds across every probed shape (cluster V-diff), and the mutation runs show the golden test fails if either half of the fix is removed (V-tests).
- **The failure surface is uniform and fails closed.** Every refusal is one `override-log-prefilter: …` stderr line, exit 2, with empty stdout. The `refuses` helper pins this for eleven inputs (`test/scripts/override-log-prefilter.bats:645-677`). Step 3.5's "non-zero or no summary line" rule also catches the crash path, so the summary-then-traceback E9 case still ends in a full read.
- **The documentation changes are additive.** They do not break the format suites:
  - The `Scan:` line contains no `|` pair and no `fact-check runs` text, so neither `code-review-format.bats:102-105` (table-or-sentinel) nor `rubric-check.sh:111` (the `Fact-check runs` attempt pattern) can misread it.
  - Headings and table headers are unchanged.
  - The review-fix-loop sentence drops "in full" without changing meaning.
- **The flag name and range forms match their siblings and Step 1.** `--range` accepts exactly A..B / A...B, and one-revision ranges are refused.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The log side splits on all Unicode line boundaries while the diff side splits on `\n`: `L<line>` drifts, and a `\|---`-led tail is dropped with exit 0, against the documented exit list | Minor | `scripts/override-log-prefilter.py:125-126`, `:139` | High |
| 2 | `Scan: full read (…)` leaves its parenthetical undefined for exit 1 (traceback) and for a run with no stderr (timeout) | Informational | `skills/code-review/references/rubric.md:131-132`; `SKILL.md:173` | Medium |
| 3 | The `Scan:` line is required only in the rubric; the chat deliverable's sentinel does not show which kind of scan ran | Informational | `skills/code-review/SKILL.md:173`; `references/chat-synthesis.md:26` | High (fact) / Low (impact) |

## Overall Assessment

The public surface is consistent with the codebase:

- `--range` and the stderr prefix follow their siblings.
- The installed-path call follows the installed-skill convention.
- The fail-closed exit-2 contract is uniform and tested.
- Both Minor findings from the 2026-12-14 final pass are closed, apart from the C13 test that was deliberately deferred.

One Minor contract inconsistency remains, F1. R6 fixed line splitting for the diff but not for the log, so the same script has two meanings of "line". The one consumers see, `L<line>` and the exit-2 list, disagrees with the file when a row holds `\f`, `\r` or U+2028. No live row does, and the fix is a few lines in `read_rows`.

F2 and F3 are Informational documentation gaps around the new `Scan:` line. None of the three breaks an existing consumer. F1 is the only one that can produce a wrong `0 of N rows` with exit 0, and the fact-check has already escalated it to the security reviewer and the orchestrator.

## Goal-Alignment Note
- Success criterion (verbatim): "a markdown report saved to docs/reviews/api-consistency-review-2026-12-15-override-log-prefilter-final.md, structured per the api-consistency-reviewer skill, with a `Commit: aa3530c3` line at the top and a Goal-Alignment Note at the end."
- Answered: yes. The report covers the whole branch at aa3530c3, re-checks every earlier API finding, gives a full name-pattern audit, and files three findings (one Minor, two Informational). Each finding has Severity, Location, verbatim Evidence, Confidence and a Legibility-target.
- Out of scope:
  - C9 (exit codes, `--repo`, tag names) and C13 (the `Scan:` contract test): already decided, facts unchanged, not re-raised.
  - C8/A11 (mention and bare-name widening) and C14/C15 (size and timing).
  - Hostile-author concerns (S1).
  - The doc-wording claims the fact-check owns (Claims 2-10), including SKILL.md:73's parenthetical that omits the fallback (Claim 4).
- Escalate: F1 overlaps the fact-check's Claim 1 escalation (security-reviewer / orchestrator). The orchestrator should merge the two into one rubric row, not count them twice.
- Decisions I made:
  - I rated F1 Minor rather than Inconsistent: no live row triggers it, and the common shapes either exit 2 or only shift line numbers.
  - I filed it anyway because R6's fix created an in-script precedent that the log side does not follow, and because `L<line>` is a documented output field.
  - I filed F2 separately from C13 because it is a gap in the grammar, not a missing test.
  - My probes ran in a scratch directory under the session scratchpad, which I removed afterwards. No repo file other than this report was modified.
