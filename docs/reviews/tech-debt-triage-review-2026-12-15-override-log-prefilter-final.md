Commit: aa3530c3

# Tech-debt triage: feat/override-log-prefilter, final confirming pass (iteration 5 of 5)

**Scope:** `git diff refs/heads/main...aa3530c3`, the 8 files under review (prior review reports under `docs/reviews/` were read as context only), and the branch's commit history for `scripts/override-log-prefilter.py` and its bats suite. Every function in the script was read in full at aa3530c3.
**Standing:** advisory and contextual. Run because the diff is over 500 lines. None of these items blocks the merge by itself; the merge call belongs to the orchestrator.
**Verification performed:** two hermetic probes, each in a fresh scratchpad temp dir that was removed afterwards, each under `timeout`, with no process left running:
- (a) log-side line shapes (P1 to P3 below);
- (b) a crash after the summary line under an ASCII stdout (P4).

I also counted the live log's separator characters and its growth rate, and the per-commit churn on the script.

**The question the brief asked:** the loop's convergence diagnosis was that "a line-oriented parse of `git diff` output keeps exposing one unexpected shape at a time". Does the script still carry debt of that kind?

**Short answer:** the diff side has converged. The log side has not, and it holds the last known shape of that class.
- **Diff side:** three fact-check replicates probed about eighteen shapes against R6's fix, and every row was kept (cluster V-diff).
- **Log side:** it still splits with `str.splitlines()` and skips any line that starts `|---`. That is the same pattern R6 removed from the diff side, and it loses read input with exit 0 (TD1).

The structural debt behind the whole class is the header-tracking state machine in `diff_facts`. It is quiet today, and it has an exit (TD2).

### Churn evidence for the line-parse class

Commits on `refs/heads/main..aa3530c3` that touch `scripts/override-log-prefilter.py` (script lines added and deleted):

| Commit | Change | Shape fixed |
|---|---|---|
| 437f11fe | +38/-37 | changed paths missed by the patch parse → `--name-only` |
| 5789b3ff | +32/-34 | diff config (noprefix) hid the prefixes; misplaced rows |
| 3a725bde | +3/-3 | moves seen as edits |
| 1ed1641f | +20/-22 | binary attribute; content `-- ` / `++ ` read as headers |
| 36a87982 | +5/-5 | `\f` / `\r` inside a changed line (R6) |

Five fixes over five review passes. Each one added a guard to the same hand-rolled parse, and each came with a test that fails without it.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| TD1 | Log side still splits with `splitlines()` and skips every `\|---` line: the R6 class, unfixed on the second input, exit 0 | Low | +0 (inert) while the log holds no such character; +1 silently truncated or dropped row for each one that lands | Low × Med: a settled Won't-Fix is not shown and is re-raised, or a row is shown cut short with the wrong rule tag | Minutes (~3 lines + 1 bats case) | None imminent | Fix opportunistically |
| TD2 | `diff_facts` reconstructs file boundaries by parsing patch headers (3 state flags); every past shape lived in that parse | Low | +0 (inert) on today's evidence (V-diff); historically +1 guard per newly found shape | | Hours (pathspec-split diffs, ~15 lines) | The next diff-side exit-0 shape | Defer and monitor |
| TD3 | Output breadth: A11 (`mention` from `docs/working/` and the roadmap) and C8 (bare names, dir tokens) are both gated on C6 (recall re-check, cases list never committed), and the follow-up is on no roadmap | Medium | about +1.2k tokens per review pass per week of log growth, on top of about 22k tokens per pass today (estimate) | | Hours (re-collect citations, re-run, commit cases) + a few lines | Starts accruing when an image built after merge is installed | Fix opportunistically |
| TD4 | C13: the rubric's `Scan:` line has no contract test, unlike `Fact-check runs:` | Low | +0 (inert) until someone edits the `Scan:` forms | | Minutes (one bats case) | Next edit to rubric.md's `Scan:` text | Fix opportunistically |
| TD5 | The success contract has two parts (exit 0 and the first line is the summary). The summary prints before the body, so a crash mid-body leaves a valid-looking first line | Low | +0 (inert) | Low × Low: only a caller that checks the first line and not the exit code is fooled; Step 3.5 checks both | Minutes | A second caller of the script | Carry intentionally |

---

## Tech Debt Triage: TD1, the log-side line split is the last known shape of the R6 class

**Severity:** Medium
**Location:** `scripts/override-log-prefilter.py:126`, `:139` (in `read_rows`, `:123-146`)
**Nature:** correctness and fail-closed (H2). Input the script read is lost while it exits 0. The diff and the log are now split by different rules.
**Evidence:**
```
126	            lines = fh.read().splitlines()
```
```
139	        elif line.strip() and not line.startswith("|---"):
140	            if not ROW_RE.match(line):  # a row it cannot date, it might drop wrongly
141	                raise PrefilterError(
142	                    f"{log_path}:{i + 1} is not a dated table row; read the log in full")
143	            rows.append((i + 1, line))
   … (read_rows continues to :146: header check and return)
```
Compare the diff side after R6, `:80`:
```
80	    for line in diff_text.split("\n"):  # not splitlines(): \f or \r inside a line
```
**Confidence:** High (probed). The fact-check (Claim 1, r1/r2/r3) found the same.
**Legibility-target:** for-author

Probe at aa3530c3, against a one-file repo whose diff changes `scripts/t.sh`:
- **P1.** A row, then a line `|--- stray \`scripts/t.sh:4\` |`. Result: exit 0, `1 of 1 rows`. The stray line's path was never read.
- **P2.** A row whose Finding cell holds U+2028 followed by `|--- \`scripts/t.sh:4\` second half`. Result: exit 0, and the row printed as `L5 nopath | 2026-01-01 | \`a\` | first half`. The half naming the changed file is gone, and the row carries `nopath` instead of `path`.
- **P3.** The same row with U+2028 not followed by `|---`. Result: exit 2, `l3.md:6 is not a dated table row`. This fails closed, as designed.

The live log at aa3530c3 holds none of `\f \v \r \x1c-\x1e U+0085 U+2028 U+2029`. Its only two lines that start `|---` are a separator above `## Entries` (`:27`) and the entries header separator (`:79`).

### Carrying Cost: Low
Nothing triggers it today. Rows are appended by agents and by `scripts/build-loop.sh`'s union merge of the log (`:1473`). Neither strips pasted Unicode line separators. A row copied from a rendered page or a PDF is the realistic way one gets in. It is still the class the loop spent five passes closing. Leaving it open on the second input means the header's "Unread input is never 'no rows'" holds for the diff and not for the log. Also, a future reviewer reading `:80`'s comment would reasonably assume `:126` follows the same rule.

### Fix Cost
- **Scope:** localized: `read_rows`.
- **Effort:** minutes.
  1. Read the log with `fh.read().split("\n")` (matching `:80`).
  2. Accept `|---` only on the line right after the header. Only the header separator is skipped, and any later line that starts `|---` fails `ROW_RE` and exits 2.
  3. Add one refusal case to `test/scripts/override-log-prefilter.bats` (a stray `|---` line after a row).
- **Risk:** low. A stray `\r` (a CRLF log) would then fail closed rather than parse. That is the H2 direction, and the existing refusal suite already covers how it is reported.
- **Incremental?** yes.
- **Size:** about net zero code lines, so it does not push the unit past the 400-line cap that C13 was deferred for.

### Urgency Triggers
- None imminent: the live log has no such character.
- It escalates if a log row is ever pasted from rendered or PDF text, or if the log moves to a format with internal separators.

### Recommendation

**Recommendation:** Fix opportunistically

Carrying cost is low and nothing triggers it today. By the framework that is not fix-now. The opportunity is immediate, though: someone is working in this file right now, the fix is about three lines, and it closes the class the convergence diagnosis named. If the orchestrator acts on fact-check Claim 1 in this branch, this is the same edit. If not, it belongs at the top of the TD3 follow-up.

---

## Tech Debt Triage: TD2, `diff_facts` re-derives file boundaries from patch headers

**Severity:** Low
**Location:** `scripts/override-log-prefilter.py:74-102` (`diff_facts`), `:195-196` (the single `git diff` call)
**Nature:** structural. The parse carries three state flags (`prose`, `review_record`, `in_hunk`) to work out which file a line belongs to and whether a `---`/`+++` line is a header. Every past shape (R1 to R6) was a way that reconstruction could be fooled.
**Evidence:**
```
79	    prose, review_record, in_hunk = True, False, False
80	    for line in diff_text.split("\n"):  # not splitlines(): \f or \r inside a line
81	        if line.startswith("diff --git "):
82	            prose, review_record, in_hunk = True, False, False
83	            continue
84	        if not in_hunk and line.startswith(("--- ", "+++ ")):  # file header, not "-- x"
85	            name = line[4:].strip().strip('"')  # git quotes unusual names
86	            if name != "/dev/null" and name[:2] in ("a/", "b/"):
87	                prose = name.endswith(PROSE_EXT)
88	                review_record = name[2:].startswith(REVIEW_DIR)
89	            continue
   … (diff_facts continues to :102: hunk header, +/- lines, idents, return)
```
**Confidence:** Medium. The carrying-cost judgment rests on the fact-check's V-diff cluster; I did not re-run its shape list.
**Legibility-target:** for-author

### Carrying Cost: Low
On the evidence, the diff side has converged. All three final fact-check replicates probed about eighteen shapes against R6's fix, and every row was kept: `\f`, `\v`, `\x1c-\x1e`, U+0085, U+2028/9, lone `\r`, CRLF, NUL, invalid UTF-8, quoted and spaced names, no final newline, submodule, criss-cross, noprefix, mnemonicPrefix, color.ui, and a pure move under `diff.renames=false`. The mutation runs show each guard is load-bearing.

What remains is cognitive load. A reader has to know that `+++ ` inside a hunk is content, that quoted names are only partly unquoted (`strip('"')` leaves octal escapes, which is harmless for an extension test), and that `prose` defaults to True for a file whose headers never come. The code is also dense, because the unit sits at the 400-code-line cap (36a87982: "Size: 400 code lines against main"). That is the same pressure that deferred C13.

### Fix Cost (the structural exit, if a seventh shape appears)
- **Scope:** localized, `main` and `diff_facts`.
- **Effort:** hours. Move the per-file classification out of the parse and into git pathspecs, using two diff calls:
  - one with `-- . ':(exclude)docs/reviews/'` for `mention`;
  - one with `-- . ':(exclude)*.md' ':(exclude)*.txt' …` (the PROSE_EXT list) for `ident`.

  The parse then needs no header parsing at all: skip from `diff --git ` to the first `@@`, then read `@@` and `+`/`-` lines. `prose`, `review_record` and the `---`/`+++` branch go away.
- **Risk:** medium.
  - Pathspec wildcard semantics. `*.md` matches across `/` by default, which is what is wanted here, but it needs a test.
  - It roughly doubles git time on huge ranges (C15's regime).
  - The golden test and the mutation tests already pin behaviour, so regressions would show.
- **Incremental?** yes, one rule's input at a time.

### Urgency Triggers
- A seventh diff-side shape that loses input with exit 0. That is the signal to restructure instead of adding another guard.
- A git upgrade that changes patch-header output, or a change to `PROSE_EXT` or `REVIEW_DIR` that the header test can no longer express.

### Recommendation

**Recommendation:** Defer and monitor

The rate that motivated the convergence diagnosis (one shape per pass) came from targeted review, not from real use. The final pass's broad probe broke it. Restructuring now would rewrite the most-tested part of the unit, past its line cap, to remove a risk no one can currently trigger. The trigger above is specific. If it fires, take the pathspec exit rather than a sixth guard.

---

## Tech Debt Triage: TD3, the output-breadth chain A11 / C8, gated on C6

**Severity:** Medium
**Location:** `scripts/override-log-prefilter.py:96` (`mention` input), `:117-120` (`names_any`); `docs/working/research-2026-12-14-override-log-prefilter.md:88`, `:94`; override-log rows `docs/reviews/override-log.md:1138`, `:1140`, `:1141`
**Nature:** efficiency debt, deferred on a recall-evidence dependency.
- A11: `mention` reads paths out of design docs and the roadmap.
- C8: bare file names and directory tokens match nearly every diff.
- C6: the recall check that would license narrowing either one cannot be re-run, because its cases list was never committed.

**Evidence:**
```
95	            if not review_record:
96	                mentions |= clean_paths(PATH_RE.findall(text))
```
```
117	def names_any(tokens, paths):
118	    """A token is one of paths, a trailing part of one, or a directory of one."""
119	    return any(p == b or p.endswith("/" + b) or p.startswith(b + "/")
120	               for b in (t.rstrip("/") for t in tokens) if b for p in paths)
```
Research doc `:94`:
> Dropping that `mention` input alone would bring the median to 6.7% (the performance review's counterfactual; its filter is not committed), but it drops rows the recall check has not been re-run on (S7), so it waits for a recall re-check.

Research doc `:88`:
> Scratch inputs (cases list, outputs) were in the session scratchpad and were not kept, so the tallies cannot be re-checked from this doc alone

**Confidence:** Medium. The 25.6% and 6.7% medians are Verified (V-measure, re-derived as 25.7% and 7.0%). The token arithmetic below is mine. The 6.7% counterfactual filter is not committed.
**Legibility-target:** for-orchestrator-synthesis

### Carrying Cost: Medium
- **Per pass today:** (25.6% - 6.7%) × about 117k tokens ≈ 22k tokens per review pass that the A11 narrowing alone would save. That is about a third of what the pre-filter saves.
- **Growth:** the log grew 240 rows in the last 30 days, about 56 rows a week. At about 441 bytes a row and about 0.25 tokens a byte, that is about 6.2k tokens a week of full log. The 18.9-point gap turns that into about 1.2k more tokens per pass, each week.
- **This is the one item here that compounds.** It costs nothing until an image built after the merge is installed (research doc `:96`).

C6 is the binding part. Until the recall cases list is committed, A11 and C8 cannot be narrowed under S7 (a pipeline cut must be gated on a measured recall check). That turns one deferral into three.

**Tracking gap:** `docs/roadmap.md` at aa3530c3 has only this unit's own item (`:53`). No line names the recall re-check. The override-log rows say the follow-up is "a follow-up the build loop's ready marker names for the dev cycle", and that ready marker has not been written yet (the branch's markers are `handoff: blocked`, 1ac03417 and d1a1f380). If the ready marker omits it, the chain exists only in three override-log rows, which Step 3.5 prints only on diffs that touch the script.

### Fix Cost
- **Scope:** localized code change (a few lines in `diff_facts` and `names_any`), plus a research task.
- **Effort:** hours.
  1. Re-collect the December rubrics' `Considered Overrides` citations (about 31 citations in 14 rubrics).
  2. Commit the cases list and a runner (closes C6).
  3. Measure recall with and without `mention` from `docs/working/` and `docs/roadmap.md`, and with bare names restricted.
- **Risk:** low to medium. Narrowing drops rows, and the re-check is the guard.
- **Incremental?** yes: C6 first, then A11, then C8, each gated by the cases list.

### Urgency Triggers
- An image built after merge is installed. The savings, and the leak, start then.
- The log keeps growing at about 56 rows a week, so the per-pass gap grows with it.

### Recommendation

**Recommendation:** Fix opportunistically

The cost is real, measured in the right units, and compounding, but slowly. The fix needs its own unit, because it is research plus a recall gate, and this unit is at its line cap. The orchestrator should make sure the ready marker, or a roadmap line, names "commit the recall cases list, then re-evaluate A11/C8" as one item, so the chain has a home outside the override log.

---

## Tech Debt Triage: TD4, no contract test for the `Scan:` line (C13)

**Severity:** Low
**Location:** `skills/code-review/references/rubric.md:120`, `:131-132`. Prior art: `test/skills/code-review-format-contract.bats:46-48`.
**Nature:** testing. A two-form output contract that only prose enforces.
**Evidence:**
```
131	The `Scan:` line stays either way and has exactly two forms: `Scan: pre-filter, <N> of <M> rows`
132	from its summary line, or `Scan: full read (<its stderr line, or the scope>)` (SKILL.md Step 3.5).
```
```
46	  [ "$(echo "$FIXTURE_CONTENT" | grep -c '^Fact-check runs:')" -eq 1 ] \
47	    || fail "fixture does not have exactly one 'Fact-check runs:' line"
```
**Confidence:** High
**Legibility-target:** for-author

### Carrying Cost: Low
The fixture (`test/skills/code-review/rubric-current-format.md`) already carries `Scan: pre-filter, 41 of 1052 rows`, so the only missing piece is the assertion. The line exists so that a skipped scan cannot pass as a clean one (FP-039). Without a test, a later edit to rubric.md can drift the two forms apart from SKILL.md Step 3.5 with nothing failing.

### Fix Cost
- **Scope:** one bats case in `code-review-format-contract.bats`, mirroring `:46-48` with a regex for the two forms.
- **Effort:** minutes.
- **Risk:** low.
- **Incremental?** yes.

### Urgency Triggers
- The next edit to either `Scan:` form, or to Step 3.5's fallback wording.

### Recommendation

**Recommendation:** Fix opportunistically

It is inert until someone edits the forms, and it takes minutes. Batch it into the TD3 follow-up unit, which has line budget this unit lacks (the reason C13 was deferred).

---

## Tech Debt Triage: TD5, the summary line prints before the body is known to write

**Severity:** Low
**Location:** `scripts/override-log-prefilter.py:213-219` (in `main`, `:171-220`)
**Nature:** contract fragility. The success signal is two conditions: exit 0, and the first line is the summary. The first condition alone is not the whole signal.
**Evidence:**
```
213	    print(f"# override-log-prefilter: {len(out)} of {len(rows)} rows "
   … (:214-216 continue the f-string)
217	    if not out:
218	        print("# no row reaches this diff by any rule")
219	    sys.stdout.write(body)
220	    return 0
```
**Confidence:** High (probed). Probe P4: `PYTHONIOENCODING=ascii` with a row holding 🟢 printed a valid `# override-log-prefilter: 1 of 1 rows …` first line, then `UnicodeEncodeError`, exit 1. This is the same as fact-check escalation r2 E9.
**Legibility-target:** for-orchestrator-synthesis

### Carrying Cost: Low
Step 3.5 requires both a zero exit and the summary first line ("when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary"), so today's only caller is safe. The cost is latent: a second caller that copies only the first-line check would accept a truncated body.

### Fix Cost
- **Scope:** `main`.
- **Effort:** minutes. Build the summary and the body as one string and write it once. A failed write then leaves at most a partial buffer, and the exit code is still the signal. Alternatively, reconfigure stdout to UTF-8 at entry.
- **Risk:** low.
- **Incremental?** yes.

### Urgency Triggers
- A second caller, for example the review-fix loop's own scan in `workflows/review-fix-loop.md` or pr-prep step 3b adopting the script.

### Recommendation

**Recommendation:** Carry intentionally

Step 3.5's two-condition check already covers it. Revisit when a second caller is written.

---

## Recommended Order

1. **TD1**, in this branch if the orchestrator opens a fix for fact-check Claim 1 (it is the same edit). Otherwise it goes first in the follow-up. It is the only item that loses input with exit 0.
2. **TD3 plus TD4** as one follow-up unit: commit the recall cases list (C6), then re-evaluate A11 and C8, and add the `Scan:` contract test while there. The roadmap or the ready marker should name it, so it does not live only in override-log rows.
3. **TD2** waits on its trigger. If a seventh diff-side shape turns up, take the pathspec-split exit instead of adding a guard.
4. **TD5** waits for a second caller.

On the brief's question (does the script as it stands carry line-parse debt?): yes, one confirmed instance, TD1, and it is on the log side, not the diff side. The diff side's structural debt (TD2) is real but, on the final pass's evidence, inert.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/tech-debt-triage-review-2026-12-15-override-log-prefilter-final.md, structured per the tech-debt-triage skill, with a `Commit: aa3530c3` line at the top and a Goal-Alignment Note at the end.
- Answered: yes. Five items triaged in the skill's multi-item format. The line-parse question is answered: the diff side has converged, and the log side holds one confirmed exit-0 shape. The deferred A11, C6, C8 and C13 are triaged as debt (TD3, TD4).
- Out of scope: re-litigating settled rows (C4, C9, C12, C14, C15, C16, A5, A16); hostile-author shapes (S1); re-running V-diff's shape list.
- Escalate: TD1 coincides with fact-check Claim 1's escalation, an exit-0 loss of read input, which the orchestrator must weigh for the merge-if-clean condition of Q-463 [1] (the owner's answer: one more pass, then merge if clean). TD3's follow-up has no roadmap line or ready marker yet.
- Decisions I made: used High/Medium/Low severity because this triage is advisory, leaving the mapping to rubric tiers to the orchestrator; TD3's token figures are my arithmetic on Verified medians and the uncommitted 6.7% counterfactual.
