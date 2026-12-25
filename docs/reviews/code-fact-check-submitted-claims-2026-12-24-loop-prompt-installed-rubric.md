Commit: f70833eb

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-loop-prompt-installed-rubric
**Scope:** three endorsement claims submitted by security-reviewer; nothing harvested from the diff
**Checked:** 2026-12-24
**Total claims checked:** 3
**Summary:** 2 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

All execution logs are under `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-loop-prompt-installed-rubric/sub2/`, called `SUB2` below. That is session scratch: copy the logs if the report must outlive it. `claude` was a PATH stub in every probe.

---

## Submitted Claims

## Claim 35: "The installed lite-review.py exits non-zero on failed calls."

**Submitted by:** security-reviewer
**Location:** `scripts/lite-review.py:245-330`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers failures of the call or its envelope (`is_error`, non-`success` or missing subtype, non-JSON or empty output, timeout, missing `claude`, unreadable list or null envelope), plus an oversized diff, a bad range and a reply that never mentions FINDINGS; does not establish that exit 0 means the diff was checked (four exit-0 cases below), nor how the real `claude` shapes its failures, since only a stub was run.
**Legibility-target:** for-orchestrator-synthesis

The installed file is `/opt/claude-workflows/scripts/lite-review.py`. Its sha256 equals the branch copy's, so the line numbers apply to both.

The verdict on a call is read here:

```python
# scripts/lite-review.py:317-319
    if env.get("is_error") or env.get("subtype") != "success":
        sys.exit(f"lite-review: call failed: is_error={env.get('is_error')} "
                 f"subtype={env.get('subtype')} result={str(env.get('result'))[:500]}")
```
(excerpt ends :319; enclosing `main()` continues to :369 — read)

Observed exits (paraphrased — no quote available because the results come from 21 separate runs, all in the log):

| Case | Exit |
|---|---|
| `is_error` true; subtype `error_max_turns`; subtype missing | 1 |
| Non-JSON output with `claude` exit 0; empty output with `claude` exit 1 | 1 |
| **Timeout** (not tried by the critic): uncaught `TimeoutExpired` traceback | 1 |
| **List envelope with no result element** (not tried by the critic); list with two; list whose one result is an error; JSON `null` | 1 |
| **Oversized diff** (not tried by the critic): `sys.exit` before any call | 1 |
| Bad git range; `claude` not on PATH; `result` null: uncaught tracebacks | 1 |
| Reply with no FINDINGS; empty `result`; no `result` key | 2 |

Four cases exit 0 without being contrary to the claim:
- **Success envelope while `claude` itself exits 1:** exit 0. The code says this is deliberate: `# judge by the envelope, not the exit code` (`scripts/lite-review.py:316`).
- **A refusal that contains the word "FINDINGS":** exit 0, printed as `FINDINGS: NONE`. The cause is `return rows, bool(rows) or "FINDINGS" in text, kept` (`scripts/lite-review.py:208`).
- **Empty diff:** `print("lite-review: empty diff, nothing to review")` then `return 0` (`scripts/lite-review.py:305-306`); no call is made.
- **Unparsed rows:** `# Exit 0 all the same (Q-022); the rows are printed so they are read.` (`scripts/lite-review.py:365`). Read, not run.

Provenance: command `bash p35.sh`; cwd `SUB2` (the script changes to `SUB2/p35`); exit 0; 2026-12-24T23:27:32Z. Each case's own exit code is in the log.

**Evidence:** `scripts/lite-review.py:157-159`, `scripts/lite-review.py:168-208`, `scripts/lite-review.py:242-283`, `scripts/lite-review.py:286-373`, `SUB2/p35.log`, `SUB2/p35.sh`

---

## Claim 36: "Adding a `Skill file:` line and a `Fix-commit drift check:` line under Scope leaves rubric_parse's output unchanged."

**Submitted by:** security-reviewer
**Location:** `skills/code-review/references/rubric.md:61-66`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two lines, each written as one line directly under `**Scope:**`, on 231 rubrics (the worked example and those in `docs/reviews/` with a line-initial `**Scope:**`); does not establish the same for a reason that spans lines (three multi-line shapes change the output, below) or for the other output of `rubric_lines`.
**Legibility-target:** for-author

**Precise version:** the rows, their classes and the fact-check-runs value are unchanged; line numbers in records that carry one move down by the number of lines added.

With both lines added, output was byte-identical for 222 of 231 rubrics. For the other 9, the only difference was the line number in `bad` records, for example `bad 63 row A14 has 11 cells…` became `bad 65 …` (paraphrased — no quote available because this is run output, in the log). The new numbers are the correct ones for the edited file. The cause is that the parser counts every line and prints the count:

```perl
# scripts/lib/rubric-check.sh:179
      if (@c != $hdr) { push @bad, "$n\trow $c[0] has " . scalar(@c) . " cells where its header has $hdr"; next; }
```
(excerpt ends :179; enclosing `rubric_parse` continues to :231 — read)

Neither line can become a record itself. Outside a fence, a line that is not a heading or a table line only resets the table state, and neither line matches the start-anchored fact-check-runs pattern:

```perl
# scripts/lib/rubric-check.sh:161
      if ($l !~ /^\s*\|/) { $hdr = undef; next; }
# scripts/lib/rubric-check.sh:111
    my $FCA = qr/^[\s>*_`#\x80-\xFF-]*fact-check runs[*_`]*\s*:/i;   # an attempt at the Fact-check runs line
```
(excerpts are single lines; enclosing `rubric_parse` :99-231 — read)

The critic's untried cases, each run on all 231 rubrics (paraphrased — no quote available because these are aggregated run results):

| Reason text | Effect on the output |
|---|---|
| Names row IDs, a Q-ID or "Fact-check runs:" mid-line; holds a `\|`; wraps to a plain second line | None beyond line numbers |
| Followed by a **closed** code fence, or by a stray table row | None beyond line numbers |
| Followed by an **unclosed** code fence | Changes all 231: the lines after it are not read, and a `bad` record says so |
| A second line that **starts** with "fact-check runs:" | Changes all 231: the runs record reads repeated or malformed |
| Followed by a "Must Fix" heading and a table | Changes all 231: an extra `bad` record |

The form the branch prescribes is a single line, `Fix-commit drift check: not done, <reason>` (`workflows/review-fix-loop.md`, "Which copy runs"), so the three changing shapes need a departure from it. In the inspected example of each, the change added a visible `bad` or `runs malformed` record.

Provenance: command `timeout 500 python3 -I p36.py`; cwd `SUB2` (the script changes to `SUB2/p36`); exit 0; 2026-12-24T23:27:37Z. Input: `docs/reviews/` in the worktree at that time.

**Evidence:** `scripts/lib/rubric-check.sh:99-231`, `skills/code-review/references/rubric.md:61-66`, `SUB2/p36.log`, `SUB2/p36.py`

---

## Claim 37: "The new prompt sentences appear on both --start and --prompt, and the new test for them passes."

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:2479`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed text of both modes at f70833eb and all 17 tests of `test/scripts/build-loop-dispatch.bats`; does not establish that a loop obeys the sentences, that the installed skill has the "No installed copy" section they point to, that the copy of `build-loop.sh` a dev cycle runs already has them, or that other suites pass.
**Legibility-target:** for-orchestrator-synthesis

Both modes go through one function, `dispatch`, whose last line prints the prompt with no branch on the mode:

```bash
# scripts/build-loop.sh:2296
  loop_prompt "$a" "$stem" "$ct" "$n" "$tip"
```
(last statement of `dispatch()`, which was read)

The sentences are in that prompt's review line:

```text
# scripts/build-loop.sh:2479 (part of the line)
Take the rules that judge your work (severity, the words that close a row) from that installed file, never from a copy in your worktree, which your branch can change. If the code-review skill is not installed, follow its "No installed copy" rule and put the "Skill file: ..." line it gives in your rubric; never use another copy without that line.
```
(excerpt ends inside :2479; enclosing `loop_prompt()` read to its end)

Runs (paraphrased — no quote available because these are run results, in the logs):
- **Whole test file, including the 16 tests the critic did not try:** 17 of 17 pass; the new test is number 6.
- **Direct print:** in a fixture repo, the real `--start` and then `--prompt` output each hold both sentences, verbatim, on line 9.
- **Control:** with `scripts/build-loop.sh` from 4e7d61e5 in an archive copy, the new test fails with `missing: Take the rules that judge your work…`, so it does detect their absence.

Provenance:
- `timeout 500 bats test/scripts/build-loop-dispatch.bats`; cwd the worktree; exit 0; 2026-12-24T23:29:15Z to 23:29:56Z.
- `OUTD=$S timeout 60 bats test/scripts/zz.bats` (a print-only probe, `$S` being `SUB2`); cwd `SUB2/copy`, an archive of f70833eb; exit 0; 2026-12-24T23:30:06Z.
- `timeout 100 bats -f 'takes the rules that judge' test/scripts/build-loop-dispatch.bats` (control); cwd `SUB2/copy`; exit 1, as expected; between 23:29:56Z and 23:30:06Z.

**Evidence:** `scripts/build-loop.sh:2471-2500`, `scripts/build-loop.sh:2296`, `test/scripts/build-loop-dispatch.bats:104-120`, `SUB2/p37.log`, `SUB2/p37-dump.log`, `SUB2/p37-control.log`, `SUB2/start.txt`, `SUB2/prompt.txt`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 36** (`skills/code-review/references/rubric.md:61-66`): say "rows, classes and the runs value are unchanged; line numbers in `bad`, `malformed` and `repeated` records shift", and limit it to one-line reasons. This tightens the critic's endorsement; no text in the branch was checked for it here.

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): three verdicts in the skill's claim format, each with Verification mode, Scope and evidence.
- Answered: yes — all three verdicted by execution, including every case the critic listed as not tried.
- Out of scope: new claims from the diff, as instructed; no worktree file was edited, no live model call or web request was made, and no probe process is left running.
- Escalate: nothing blocking. For the synthesis: `lite-review.py` exiting 0 is not proof of a clean check, because a refusal that mentions "FINDINGS" prints `FINDINGS: NONE`; this behavior predates the branch.
- Decisions I made: read "failed calls" in claim 35 as a failed call or envelope, not a useless reply inside a success envelope; rated claim 36 Mostly accurate rather than Verified because "unchanged" is literally false for 9 of 231 rubrics.
