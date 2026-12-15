Commit: 98e34605

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-lite-review-unparsed-rows (claude-workflows, branch fix/lite-review-unparsed-rows)
**Scope:** fix range `git diff ac28c9f9..98e34605` (one commit, 98e34605): docs/failure-patterns.md, docs/working/research-2026-12-15-lite-review-unparsed-rows.md, scripts/lite-review.py, test/lite-review-fix-drift-prompt.bats, workflows/review-fix-loop.md, plus the commit message. docs/reviews/ files in the range were left out as review artifacts. ac28c9f9 was read as context only.
**Checked:** 2026-12-15
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 23
**Summary:** 18 verified, 5 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

I read the hallucination log `docs/reviews/hallucination-patterns.md`. The closest logged family is the test-tally and measured-value entries, where a commit cites a count the artifacts do not hold. Two claims here cite counts: Claim 10 (the header's 14/98 and "two replies") and Claim 22 (the commit's 84/14). I re-counted both and both hold. No verdict is Incorrect, so no log entry is owed. Following the brief, I wrote no file to the repo.

All probe artifacts are scratch files under `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-lite-review-unparsed-rows/fc2/`:
- `probe/probe.py` and `probe/probe.out` (run 2026-12-15T03:38:43Z, cwd `fc2/probe`, `timeout 120 python3 -I probe.py "$S"`, exit 0). The probe loads main's `scripts/lite-review.py`, the HEAD version and the ac28c9f9 version side by side. It runs 23 adversarial inputs and the 30 replay replies from `research/fix-drift-replay:runs/fix-drift-replay-2026-12-15/*/run*/raw-envelope.json`, copied to `fc2/replay/`.
- `probe/rows.py` and `probe/rows.out`: the 14 counted replay rows.
- `e2e/*.out`, `e2e/out_*/findings.json` and `e2e/ts.txt` (2026-12-15T03:39:32Z, cwd `fc2/e2e`). This runs `lite-review.py` end to end with a strict argv PATH stub `claude` and a temp git repo. Each case ran under `timeout 60`.
- `bats-head.out` and `bats-ts.txt` (2026-12-15T03:38:23Z, cwd = worktree, `timeout 300 bats test/lite-review-fix-drift-prompt.bats`, exit 0, 10/10 ok).
- `bats-old.out`: the new test run against ac28c9f9's script in `fc2/oldtree`. It exits 1 and fails at the "not parsed" assertion.

None of my processes is still running. All were under `timeout` and have exited. No network was used and no live `claude` was run.

---

## Claim 1: "symptom:lite-review-dropped-numbered-finding-rows-it-could-not-parse-without-notice-and-printed-FINDINGS-NONE-over-replies-that-held-findings"

**Location:** `docs/failure-patterns.md:353`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the plural "replies": on main, two replay replies print NONE while holding numbered finding rows. Does not establish that those rows are true findings about the code, which is a judgment on the model's output.

On main's parser, two replay replies give `findings == []` with `parse_ok` True, and each holds finding-shaped rows: `claude-haiku-4-5-20251001__run6.json` (2 rows) and `claude-haiku-5-5__run9.json` (4 rows). Four other replies (Haiku 4.5 runs 1, 4, 5, 8) also print NONE on main, but they hold 0 such rows (`probe/probe.out`, "replies main printed NONE" list). Main's `main()` prints NONE in exactly this state:

```python
# git show main:scripts/lite-review.py :247-251
if not parse_ok:
    print(f"lite-review: PARSE FAILURE - raw output:\n{text}")
    return 2
...
    print(f"lite-review [{args.mode}]: FINDINGS: NONE "
```

**Evidence:** `docs/failure-patterns.md:353`, fc2/probe/probe.out, fc2/probe/probe.py
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "`main()` prints `FINDINGS: NONE` whenever no row survived and the reply mentions FINDINGS (a reply with no mention is a PARSE FAILURE, exit 2)."

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:7`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's (pre-branch) `parse_findings` and `main()`. Does not establish anything about case: "mentions FINDINGS" is a case-sensitive substring test, so a reply containing only lowercase `findings:` is a PARSE FAILURE.

The parser's `parse_ok` is `bool(rows) or "FINDINGS" in text`, and the NONE regex returns `True` early. That is unchanged from main, quoted here from HEAD:

```python
# scripts/lite-review.py:153-154, :186
    if re.search(r"FINDINGS:\s*NONE", text):
        return [], True, set()
...
    return rows, bool(rows) or "FINDINGS" in text, kept
```

Main's `main()` returns 2 on `not parse_ok` and otherwise prints NONE when `findings` is empty (main `:247-251`, quoted in Claim 1). The probe confirmed that `lowercase_findings` and `no_mention` give `parse_ok: false` (`probe/probe.out`).

**Evidence:** `scripts/lite-review.py:146-186`, main `scripts/lite-review.py:221-251`, fc2/probe/probe.out
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "Kept rows are known by line index from the same parse (`_parse`, which `parse_findings` now wraps), not by re-running the regex: the first version excluded every line `FINDING_RE` accepts, which silently lost a valid row under `**FINDINGS:**` above a later `FINDINGS:` block (review pass 1, R1)."

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how kept rows are identified now and how ac28c9f9 filtered them. Does not establish anything beyond the R1 shape. The two qualifiers below are the residue.

The mechanism and the conclusion are both right, with two imprecisions.

(a) "Not by re-running the regex" overstates the change. `unparsed_rows` calls `_parse(text)` a second time, which runs `FINDING_RE` again. It is not main's own parse result passed through:

```python
# scripts/lite-review.py:211-213
    _, _, kept = _parse(text)
    return [l for i, l in enumerate(lines)
            if i >= start and i not in kept and NUMBERED_RE.match(l)]
```

`main()` separately calls `parse_findings(text)` and then `unparsed_rows(text)` (`:275-276`). Because `_parse` is a pure function of `text`, the second call gives the same kept set. What changed is that the filter is now "kept by the parser" rather than "matches FINDING_RE".

(b) "Excluded every line FINDING_RE accepts" held only when at least one row parsed. At ac28c9f9, when `findings` was empty, every numbered line was returned:

```python
# git show ac28c9f9:scripts/lite-review.py (unparsed_rows tail)
    if not findings:
        return numbered
    return [l for l in numbered if "|" not in l or not FINDING_RE.match(l)]
```

So R1 needs the later `FINDINGS:` block to parse a row. That holds in the R1 shape, and the probe `dup_above_bold` reproduces it: ac28 gives `[]`, HEAD gives the row.

A precise version would say: "kept rows are the line indices `_parse` reports (re-run on the same text), not every line FINDING_RE accepts; when some row parsed, the first version lost …".

**Evidence:** `scripts/lite-review.py:193-213`, `scripts/lite-review.py:274-276`, fc2/probe/probe.out (`dup_above_bold`)
**Legibility-target:** for-author

---

## Claim 4: "A numbered list above any mention of FINDINGS is not counted (an existing grammar test pins that such a preamble is not parsed); one below a mention in prose is. A pipe-less numbered line counts too"

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counting rule and the existence of the grammar preamble test. Does not establish that a numbered line above the first mention is never a finding. It can be one (see Claim 15b).

The grammar test exists:

```
# test/lite-review-grammar.bats:72
1. This numbered line is preamble, not a finding | High | x | y | z
```

It asserts `[[ "${lines[1]}" != *'preamble'* ]]` at `:77`. The probes behave as the claim says:
- `preamble_above_block`: `"1. thing"` above `FINDINGS:` is not counted.
- `prose_mention`: `"No FINDINGS here but:\n1. some list item"` counts the item.
- `crlf`, `vt` and the other split-character probes: the pipe-less `"2. bad"` is counted.

The output for all of these is in `probe/probe.out`.

**Evidence:** `test/lite-review-grammar.bats:72-77`, `scripts/lite-review.py:207-213`, fc2/probe/probe.out
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "then `lite-review: N numbered row(s) not parsed` on its own line and the rows, stripped (verbatim in `findings.json`)."

**Location:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md:35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stdout and `findings.json` for one CRLF row with leading and trailing spaces. "Verbatim" means the line content after `str.splitlines()`: line terminators such as `\r\n` are not kept.

```python
# scripts/lite-review.py:323-327
    if dropped:
        # Exit 0 all the same (Q-022); the rows are printed so they are read.
        print(f"lite-review: {len(dropped)} numbered row(s) not parsed")
        for row in dropped:
            print(f"  {row.strip()}")
```

The record stores the unstripped `dropped` list (`"unparsed_rows": dropped`, `:286`). In the end-to-end case `crlf_trailing`, stdout shows `  2. f:2; g:3 | Low | docs | T | D$`. `findings.json` holds `['  2. f:2; g:3 | Low | docs | T | D   ']` (`e2e/crlf_trailing.out`; repr printed in the run).

**Evidence:** `scripts/lite-review.py:278-327`, fc2/e2e/crlf_trailing.out, fc2/e2e/out_crlf_trailing/findings.json
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "Output: the parsed findings, or "FINDINGS: NONE" when the reply has no numbered line at or below its first mention of FINDINGS (a reply that never mentions FINDINGS is a PARSE FAILURE, exit 2)."

**Location:** `scripts/lite-review.py:27-29`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exact condition for NONE and the no-mention exit code. "Numbered line" means `^\s*\d+\.` (`NUMBERED_RE`). A row numbered as `**1.**` or `1)` is not a numbered line, so it neither prevents NONE nor gets counted.

NONE is printed when `parse_ok and not findings and not dropped`:

```python
# scripts/lite-review.py:312-316
    if not parse_ok:
        print(f"lite-review: PARSE FAILURE - raw output:\n{text}")
        return 2
    if not findings and not dropped:
        print(f"lite-review [{args.mode}]: FINDINGS: NONE "
```

Every kept line is a numbered line inside a block that opens on a line containing "FINDINGS", so it sits at or below `start`. That makes "no findings and no dropped" equivalent to "no `NUMBERED_RE` line at or below the first mention".

End to end:
- `no_mention` → `PARSE FAILURE`, exit 2.
- `preamble_then_none` (valid row above `FINDINGS: NONE`) → NONE, exit 0.
- `bold_numbered` (`**1.** f:2 | Low | …`) → NONE, exit 0.

**Evidence:** `scripts/lite-review.py:146-213`, `scripts/lite-review.py:274-327`, fc2/e2e/no_mention.out, fc2/e2e/preamble_then_none.out, fc2/e2e/bold_numbered.out
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "A numbered row the parser did not keep (two locations in the path field, a row label in place of line numbers, a missing field, a row outside the block it reads) is not dropped in silence: the script prints "lite-review: N numbered row(s) not parsed" … and never prints "FINDINGS: NONE" over them."

**Location:** `scripts/lite-review.py:29-34`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers rows at or below the first FINDINGS mention, including the R1 shape. Does not hold for a row above the first mention, which is also "outside the block it reads". Not every two-location row is rejected either: some are kept.

Two qualifiers are missing.

First, a not-kept numbered row above the first mention of FINDINGS is dropped in silence. In end-to-end case `preamble_then_none`, the reply `1. f:2 | Low | docs | T | D\nFINDINGS: NONE` prints `lite-review [fix-drift]: FINDINGS: NONE (1 out-tokens)` with exit 0. The cause is the `start` cut in `unparsed_rows`:

```python
# scripts/lite-review.py:207-209
    lines = text.splitlines()
    start = next((i for i, l in enumerate(lines) if "FINDINGS" in l), None)
    if start is None:
```

The paragraph's first sentence implies this limit, and the docstring states it. The list item "a row outside the block it reads" does not.

Second, "two locations in the path field" is not always a not-kept shape. `1. a.md, b.md:3 | Low | …` is accepted, with path `a.md, b.md` (probe `comma_two_paths`: findings 1, unparsed []). Only locations that each carry `:lines` are rejected.

A precise version of the list item: "a row outside the block it reads but below the first FINDINGS mention".

**Evidence:** `scripts/lite-review.py:127-132`, `scripts/lite-review.py:193-213`, fc2/e2e/preamble_then_none.out, fc2/probe/probe.out (`comma_two_paths`, `dup_above_bold`)
**Legibility-target:** for-author

---

## Claim 8: "then those rows (stripped; findings.json keeps them verbatim)"

**Location:** `scripts/lite-review.py:33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stdout stripping plus a two-space indent, and the unstripped JSON value. "Verbatim" excludes line terminators, which `splitlines()` removes.

This is the same evidence as Claim 5: `print(f"  {row.strip()}")` (`:327`) and `"unparsed_rows": dropped` (`:286`). The end-to-end JSON value keeps the leading `"  "` and the trailing `"   "`.

**Evidence:** `scripts/lite-review.py:286`, `scripts/lite-review.py:327`, fc2/e2e/crlf_trailing.out
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: "Read them as findings; the count can also hold a numbered line that is not one. The exit code stays 0 either way"

**Location:** `scripts/lite-review.py:34-35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exit 0 whenever `parse_ok` holds, whether or not rows were dropped, and that non-finding numbered lines can be counted. Does not cover the no-mention case, which exits 2. The header states that case separately.

The `main()` tail returns 0 on both the NONE path and the rows path (`:316-328`, ending `return 0`). End to end, `crlf_trailing` (dropped only) exits 0. Probe `prose_mention` counts `"1. some list item"`, which is a line that is not a finding (`probe/probe.out`).

**Evidence:** `scripts/lite-review.py:312-328`, fc2/e2e/crlf_trailing.out, fc2/probe/probe.out
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "The fix-drift replay of 2026-12-15 (research/fix-drift-replay) found 14 of 98 rows dropped this way, and two replies (of four rows and two) printed as FINDINGS: NONE."

**Location:** `scripts/lite-review.py:37-39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the re-parse of all 30 replay envelopes with both main's and HEAD's code. Does not establish that the replay set is complete, which is the replay doc's claim.

The probe reports: `replay: files 30 parse diffs vs main 0 parsed 84 counted 14`, which is 98 in all. The replies that printed NONE on main while holding rows are Haiku 4.5 run 6 (2 rows) and Haiku 5.5 run 9 (4 rows). That matches "of four rows and two". This claim matches the test-tally family in the hallucination log, and it was re-counted.

**Evidence:** fc2/probe/probe.out, fc2/probe/rows.out
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: `parse_findings` "returns (findings, parse_ok)" unchanged; `_parse` is "parse_findings' body; also returns the indices of the lines it kept."

**Location:** `scripts/lite-review.py:140-186`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `parse_findings`' return value matching main on 23 adversarial probes and 30 replay replies, and `kept` holding `splitlines()` indices of appended rows. Does not establish equality on every possible input. The code diff is the only change: a wrapper, `enumerate`, `kept.add(i)` and the extra tuple element.

```python
# scripts/lite-review.py:140-149
def parse_findings(text):
    """Parse the FINDINGS block; returns (findings, parse_ok)."""
    rows, parse_ok, _ = _parse(text)
    return rows, parse_ok


def _parse(text):
    """parse_findings' body; also returns the indices of the lines it kept."""
```

`kept.add(i)` sits directly before `rows.append` under `if m:` (`:176-177`). Main and HEAD gave the same result on every probe (`same_as_main: true` for all 23) and on 0 of 30 replay diffs.

**Evidence:** `scripts/lite-review.py:140-186`, fc2/probe/probe.out
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: "Counted from the first line that mentions FINDINGS (a markdown-wrapped `**FINDINGS:**` header too, which parse_findings opens no block on), so a numbered list above any mention of FINDINGS is not counted, though one below a mention in prose is."

**Location:** `scripts/lite-review.py:196-199`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `start` cut and the block-open rule. Does not establish anything about mentions in other cases: the test is a case-sensitive substring match, so lowercase `findings` does not count as a mention.

`start` is the first line with `"FINDINGS" in l` (`:208`, quoted in Claim 7). A block opens only on `line.strip().startswith("FINDINGS:")` (`:157`), which `**FINDINGS:**` fails. Probes `preamble_above_block` (not counted), `prose_mention` (counted) and `dup_above_bold` (bold header row counted) confirm this.

**Evidence:** `scripts/lite-review.py:155-160`, `scripts/lite-review.py:207-213`, fc2/probe/probe.out
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: "A "FINDINGS: NONE" line anywhere makes parse_findings keep nothing, so every numbered line counts then."

**Location:** `scripts/lite-review.py:199-200`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "keeps nothing" half. Does not hold for "every numbered line": lines above the first FINDINGS mention are not counted. The "line" wording is also loose, since the regex is not line-anchored.

The parser keeps nothing when the regex matches anywhere:

```python
# scripts/lite-review.py:153-154
    if re.search(r"FINDINGS:\s*NONE", text):
        return [], True, set()
```

`\s*` crosses newlines and nothing anchors the match. So `FINDINGS:\nNONE` and `FINDINGS: NONEXISTENT issues` trigger it as well (probes `none_newline` and `nonexistent`: findings 0, row counted). It is not limited to a "FINDINGS: NONE" line.

"Every numbered line counts" is limited by the `start` cut. In probe `preamble_then_none` (`R + "\nFINDINGS: NONE"`), the row is not counted. End to end, that reply prints `FINDINGS: NONE` over a FINDING_RE-valid row (`e2e/preamble_then_none.out`).

A precise version: "A `FINDINGS:\s*NONE` match anywhere makes parse_findings keep nothing, so every numbered line from the first FINDINGS mention on counts."

**Evidence:** `scripts/lite-review.py:153-154`, `scripts/lite-review.py:207-213`, fc2/probe/probe.out, fc2/e2e/preamble_then_none.out
**Legibility-target:** for-author

---

## Claim 14: "The kept rows are known by line, from the same parse, so a valid row that sat outside the block parse_findings read (under `**FINDINGS:**`, above a later `FINDINGS:`) counts too."

**Location:** `scripts/lite-review.py:200-202`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the R1 shape and index alignment between `_parse` and `unparsed_rows`, under every `splitlines()` separator probed. "Same parse" is verified as the same deterministic function on the same text. It is a second invocation, not main's own parse result (see Claim 3).

Both functions split with `text.splitlines()`: `_parse` uses `enumerate(text.splitlines())` (`:156`), and `unparsed_rows` uses `lines = text.splitlines()` (`:207`). Indices line up under every separator probed, with `kept` and the counted lines consistent in all six probes: `\r\n` (`crlf`), `\x0b` (`vt`), `\x1c` (`fs`), U+2028 (`u2028`), `\x85` (`u0085`) and bare `\r` (`cr_only`). Each kept `[1]` and counted `"2. bad…"`.

Probe `dup_above_bold` (identical valid rows above and below) gives kept `[3]`, with the upper copy counted. ac28 gives `[]`. Duplicates inside one block are both kept (`dup_identical`: kept `[1, 2]`, unparsed `[]`). Two plain `FINDINGS:` lines both parse (`two_findings_lines`). The bats case for this shape passes on HEAD and fails on ac28c9f9 (`bats-old.out`).

**Evidence:** `scripts/lite-review.py:156`, `scripts/lite-review.py:207-213`, fc2/probe/probe.out, fc2/bats-old.out
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15a: "A pipe-less numbered line counts"

**Location:** `scripts/lite-review.py:202-203`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pipe-less numbered lines at or below `start`. Does not cover lines above `start`.

`_parse` skips pipe-less lines (`if "|" not in line: continue`, `:173-174`), so they are never in `kept`. `NUMBERED_RE = re.compile(r"^\s*\d+\.")` (`:190`) requires no pipe. Probes `crlf`, `vt` and the others count `"2. bad"`.

**Evidence:** `scripts/lite-review.py:173-174`, `scripts/lite-review.py:190`, fc2/probe/probe.out
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15b: "the count may hold a line that is not a finding, never miss one that is."

**Location:** `scripts/lite-review.py:203-204`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** True by construction for every `NUMBERED_RE` line at or below the first FINDINGS mention. Does not hold for a finding row above the first mention, or for a finding row numbered in other markup. In both cases the script prints FINDINGS: NONE.

The mechanism holds within the counted region: every `NUMBERED_RE` line at index ≥ `start` that is not in `kept` is returned (`:212-213`). The absolute "never miss" does not hold. End to end, two finding rows are missed and NONE is printed:
- `preamble_then_none`: a valid row above `FINDINGS: NONE`.
- `bold_numbered`: `FINDINGS:\n**1.** f:2 | Low | docs | T | D`.

The probe gives the same result for `paren_numbered` (`1) …`) and `bullet` (`- …`): unparsed `[]`, findings 0.

The first gap is the preamble rule the docstring states two sentences earlier. The markup gap is not stated anywhere. None of the 30 replay replies has either shape: every counted replay row starts `N.`.

A precise version: "never miss a `N.`-numbered line at or below the first FINDINGS mention".

**Evidence:** `scripts/lite-review.py:190`, `scripts/lite-review.py:207-213`, fc2/e2e/preamble_then_none.out, fc2/e2e/bold_numbered.out, fc2/probe/probe.out, fc2/probe/rows.out
**Legibility-target:** for-author

---

## Claim 16: "Does not change the accept spec (FINDING_RE) or the exit code."

**Location:** `scripts/lite-review.py:205`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `FINDING_RE` being untouched in this range and `unparsed_rows` feeding no return path. Does not establish anything about ac28c9f9's own changes, which are outside this range.

`git diff ac28c9f9..98e34605 -- scripts/lite-review.py | grep -c FINDING_RE.compile` returns 0, so the regex definition (`:127-132`) is untouched. `dropped` is used only in the record (`:285-286`), the NONE condition (`:315`) and printing (`:323-327`). Every return after parsing is `2` (on `not parse_ok`) or `0` (`:312-328`).

**Evidence:** `scripts/lite-review.py:127-132`, `scripts/lite-review.py:274-328`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: "Strict: accepts only the argv lite-review.py's run_claude() builds (any non-empty system prompt), so a changed or extra flag … fails here"

**Location:** `test/lite-review-fix-drift-prompt.bats:16-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stub's argv checks against `run_claude`'s 11-element argv. Does not establish that the system prompt's content is checked: any non-empty value passes, which is what the parenthesis says.

```bash
# test/lite-review-fix-drift-prompt.bats:27
[ "${args[5]}" = "--system-prompt" ] && [ -n "${args[6]}" ] || { echo "stub claude: no system prompt" >&2; exit 64; }
```

`run_claude` builds exactly those 11 argv: `-p`, `--model`, model, `--output-format`, `json`, `--system-prompt`, `SYSTEM_PROMPT`, `--tools`, `""`, `--no-session-persistence`, `--strict-mcp-config` (`scripts/lite-review.py:220-229`). The suite passes 10/10 (`bats-head.out`).

**Evidence:** `test/lite-review-fix-drift-prompt.bats:20-36`, `scripts/lite-review.py:216-239`, fc2/bats-head.out
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "Two locations in the path field (here joined by `;`): the commonest dropped shape in the 2026-12-15 fix-drift replay, under any joiner."

**Location:** `test/lite-review-fix-drift-prompt.bats:103-104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers a shape tally over the 14 counted replay rows. The categorization is a judgment call. If "path:line (row A13)" notes are merged with row labels, labels become the commonest.

Tally of the 14 counted rows (paraphrased — no quote available because the tally sums 14 rows spread over 8 replay files; the rows themselves are in `probe/rows.out`):
- Multiple locations under any joiner: 5. These are Sonnet 5.5 run 10 ×2 (`;`), Haiku 5.5 run 5 #7 (`;`), Haiku 5.5 run 5 #6 ("and"), and Haiku 5.5 run 9 #4 (`:1181, :1281, …`).
- Row label in place of lines: 4 (`:C15`, `:find_harness comment`, `:row C12`, `:rows C3, C7`).
- Note after the line number: 3 (Haiku 5.5 run 9 #1–3).
- No title field: 2 (Haiku 4.5 run 6).

Under that grouping, multiple locations is the largest group. This matches pass 1's tally (5/4/3/2).

**Evidence:** `test/lite-review-fix-drift-prompt.bats:103-104`, fc2/probe/rows.out
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "parse_findings reads only the block a plain `FINDINGS:` line opens, so row 1 here is not kept although FINDING_RE accepts it; the count is by line kept, not by whether the regex matches (fact-check claim 15b, 2026-12-15)." (and the test's four assertions)

**Location:** `test/lite-review-fix-drift-prompt.bats:150-163`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comment's mechanism, the assertions passing on HEAD and failing on ac28c9f9, and the existence of the referenced claim. The reference is fragile: the comment names no path, and the claim lives in `docs/reviews/code-fact-check-report.md`, the standalone output path that a later fact-check run overwrites.

"Block a plain `FINDINGS:` line opens" matches `line.strip().startswith("FINDINGS:")` (`scripts/lite-review.py:157`). An indented `FINDINGS:` line also opens a block (probe `indented_header`), and that fits the word "plain".

The test passes on HEAD (`ok 8`). Against ac28c9f9's script it fails at the `not parsed\n  1. guide.md:2 | Low | docs | Above | D` assertion, exit 1 (`bats-old.out`), so the test discriminates the R1 defect. "fact-check claim 15b" exists at `docs/reviews/code-fact-check-report.md:335` (`## Claim 15b: "so the rows it dropped are the numbered lines there that FINDING_RE rejects, …"`) as committed at 98e34605.

**Evidence:** `test/lite-review-fix-drift-prompt.bats:150-163`, `scripts/lite-review.py:155-160`, `docs/reviews/code-fact-check-report.md:335`, fc2/bats-head.out, fc2/bats-old.out
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20: "A line `lite-review: N numbered row(s) not parsed`, followed by the rows, usually means the model wrote findings in a shape the parser does not accept (it can also count a numbered line that is not one); read them as findings. The script then never prints `FINDINGS: NONE` (it still exits 0)."

**Location:** `workflows/review-fix-loop.md:157-160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the forward direction: when the line prints, NONE does not print and the exit is 0. Does not establish the converse, that a printed `FINDINGS: NONE` means no finding row was lost (see Claims 7 and 15b). It also does not establish anything for R1-shaped rows: those are valid rows in the wrong place rather than an unaccepted shape, and the "usually" hedge covers them.

The not-parsed line is printed only when `dropped` is non-empty. The NONE branch requires `not dropped` (`scripts/lite-review.py:315`, quoted in Claim 6). Both branches return 0 (`:316-328`). In the end-to-end case `crlf_trailing`, the not-parsed line printed, NONE did not, and the exit was 0.

**Evidence:** `workflows/review-fix-loop.md:157-160`, `scripts/lite-review.py:312-328`, fc2/e2e/crlf_trailing.out
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: Commit message 98e34605: "unparsed_rows excluded every line FINDING_RE accepts, so a valid row under `**FINDINGS:**` above a later `FINDINGS:` block was neither kept nor counted."

**Location:** `98e34605` (commit message, paragraph 1)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ac28c9f9's filter. Does not hold when the later block parses no row: ac28 then returned every numbered line, including the upper row.

The statement needs the qualifier "when at least one row parsed". ac28's `if not findings: return numbered` (quoted in Claim 3) counted the upper row whenever the later `FINDINGS:` block yielded no valid row. Probe `dup_above_bold` (later block parses a row) shows the loss under ac28: `unparsed_ac28: []`.

A precise version: "…above a later `FINDINGS:` block that parses a row was neither kept nor counted."

**Evidence:** ac28c9f9 `scripts/lite-review.py` (`unparsed_rows`), fc2/probe/probe.out
**Legibility-target:** for-author

---

## Claim 22: Commit message 98e34605: "parse_findings now wraps _parse, which also returns the indices of the lines it kept, and unparsed_rows counts the numbered lines it did not keep. New bats case for that shape. … the header now says two replies printed FINDINGS: NONE, that rows print stripped (verbatim in findings.json), and the review-fix-loop line hedges that a counted line is usually a finding; FP-211 symptom and research doc match. … replay re-parse unchanged (84 parsed, 14 counted)."

**Location:** `98e34605` (commit message)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed change being present in the diff and the replay tally. Does not establish anything about the wording precision of those edits, which Claims 3, 7, 13 and 15b cover. "Unchanged" here means relative to ac28c9f9's counts: `unparsed_rows` equals ac28's output on all 30 replies.

The diff contains each listed edit: `_parse` wrapper (`scripts/lite-review.py:140-186`), the new test (`test/lite-review-fix-drift-prompt.bats:150-163`), the header (`:27-39`), `workflows/review-fix-loop.md:157-160`, `docs/failure-patterns.md:353` and the research doc (`:7`, `:33`, `:35`). The probe reports `parsed 84 counted 14 u differs from ac28 in []`.

**Evidence:** `scripts/lite-review.py:27-39`, `scripts/lite-review.py:140-213`, fc2/probe/probe.out
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 3** (`docs/working/research-2026-12-15-lite-review-unparsed-rows.md:33`): two fixes.
  - "Not by re-running the regex" overstates the change: `unparsed_rows` re-runs `_parse`, which re-runs FINDING_RE. The real change is that the filter is now "kept by the parser" rather than "matches FINDING_RE".
  - "Excluded every line FINDING_RE accepts" held only when at least one row parsed.
- **Claim 7** (`scripts/lite-review.py:29-34`): two fixes.
  - "A row outside the block it reads" is not dropped in silence only when it sits below the first FINDINGS mention. A valid row above `FINDINGS: NONE` still prints NONE (end to end).
  - "Two locations in the path field" is not always rejected: `a.md, b.md:3` parses.
- **Claim 13** (`scripts/lite-review.py:199-200`): "every numbered line counts" should say "from the first FINDINGS mention on". Also, the NONE trigger is an unanchored `FINDINGS:\s*NONE` match, not a line.
- **Claim 15b** (`scripts/lite-review.py:203-204`): "never miss one that is" holds only for `N.`-numbered lines at or below the first mention. A finding row above it, or numbered as `**1.**`, `1)` or a bullet, is missed and NONE is printed.
- **Claim 21** (commit 98e34605): the R1 loss needed the later `FINDINGS:` block to parse a row. ac28 counted everything when none parsed.

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report per the skill's format, returned in full as your final message.
- Answered: yes. All five focus areas were checked:
  - The docstring sentences (Claims 12–16).
  - The header Output paragraph (Claims 6–10).
  - parse_findings' public behaviour against main on 23 probes plus 30 replays, with 0 differences (Claim 11).
  - The bats comments and assertions: the new test fails on ac28c9f9 (Claims 17–19).
  - The workflow sentence, FP-211, the research doc and the commit message (Claims 1–5, 20–22).

  The R1 fix is correct. Indices line up under CRLF, `\x0b`, `\x1c`, U+2028, `\x85` and bare `\r`. Duplicate rows and multiple `FINDINGS:` lines behave sensibly.
- Out of scope: docs/reviews/ files in the range (review artifacts, per the brief). ac28c9f9's own changes, except where needed to verdict the "first version" claims.
- Escalate: one residual silent path, for the orchestrator to decide whether it is in this PR's scope. It is a wording problem against the docstring's absolute "never miss", not a regression: main and ac28 behave the same. A FINDING_RE-valid row above the first FINDINGS mention (for example a row above a `FINDINGS: NONE` line), or a row numbered as `**1.**` or `1)`, is neither kept nor counted, and the script prints `FINDINGS: NONE` (end to end, exit 0). None of the 30 replay replies has either shape. The fix is either to narrow the docstring, header and research wording (Claims 7, 13, 15b), or to accept the gap knowingly. Separately, the new test comment cites "fact-check claim 15b" with no path, and the file it lives in (`docs/reviews/code-fact-check-report.md`) is overwritten by later standalone runs.
- Decisions I made: I counted "two locations" in Claim 18 using pass 1's grouping (5/4/3/2), with notes after the line number kept apart from row labels, and verdicted it Verified at Medium confidence. I read "from the same parse" in the docstring (Claim 14) as "same deterministic function on the same text" and verdicted it Verified with that residue named. The research doc's stronger "not by re-running the regex" got Mostly accurate (Claim 3).
