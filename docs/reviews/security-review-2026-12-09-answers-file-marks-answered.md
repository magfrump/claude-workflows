# Security Review — docs/answers-file-marks-answered, pass 2 (candidate C design, pass-1 fixes)

**Scope:** `git diff bd7871e6..34afdab6 -- docs/working/` (the research doc's pass-1 fixes F1-F5), reviewed as a design against `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`, `scripts/lib/rubric-check.sh` and `scripts/approval-reask-scan.sh` at the worktree's HEAD
**Date:** 2026-12-09
**Based on:** Stage 1 code-fact-check pass 2: 0 Incorrect, 0 Stale, 3 Mostly Accurate (the `--since` time-of-day caveat; "changed to prose is silent" should say "same-line prose", because contract row 18 already makes a bare `Q-NNN:` line whose next line names another option a skip)

Commit: 34afdab6

## Trust Boundary Map

```
B1: [docs/human-author/answers-* on main, any committer]   → [check_answer: answers_index + OPTION_AWK, 100644, Opened: window] → [step 7 action + proposed closing line]
B2: [cycle agent's chore branch: questions.md / archive]    → [--cycle-diff / --land-cycle QDIFF_AWK + file-close rule + ANSWER_AWK post-condition (F1)] → [main's questions record]
B3: [--file-answered / --answered Q-NNN argv, agent-chosen] → [gate: exact-string compare to check_answer at M (F4), both-lists refusal (F3)] → [exception to "no answer line without --answered"]
B4: (moved) [recorded ANSWERED entry + its cited file line] → [check_answer: proposed new row (F2), rows 17-21]                  → [approval(), rubric-check qref closures, approval-reask-scan, step 7]
```

Input-source classification:

```
S1: answers-* file content on main        — runtime-mutable (any commit to main) — trusted as the owner's answer for acting on (Q-358 [1]);
                                             UNTRUSTED as proof of authorship (family 1 residual, now stated)
S2: --file-answered / --answered IDs       — request-time (agent argv)           — UNTRUSTED: honest-slip-reachable; re-checked, never believed
S3: chore branch's questions files         — request-time (agent-written)        — UNTRUSTED for every answer/Status line (H1: input to the gate)
S4: main's questions entry (Opened:, pre-existing answer-labelled lines) — runtime-mutable — trusted for the window rule; its earlier
                                             lines decide what ANSWER_AWK reads first
S5: the recorded closing line's "(from PATH:LINE)" suffix — runtime-mutable (archive text) — UNTRUSTED as a parse input toward the new
                                             row's file lookup (path text, not a grammar the lib owns)
S6: build-loop.sh / dev-cycle-read.sh logic — deploy-time (image payload)       — trusted (H1), effective only after release
```

The diff is still prose only; nothing crosses a boundary yet. Pass 2 moves B4: a closed entry's reading now depends on its cited file line (S1) as well as its record. The questions are whether F1's post-condition guarantees that the closing line is the one later reads use, and whether the new row (F2) reads S5 safely, keys on something stable, and has known consumers.

## Findings

#### 1. F1's post-condition checks the option, not the line: a same-option earlier answer line leaves F2's row inert, and the test list asks for a stricter rule than the design

**Severity:** Medium
**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:233-235, 237-240, 253, 290`
**Boundary:** B2, B4
**Move:** 11 (bypass enumeration), 4 (check vs use)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
  - checks the result: `ANSWER_AWK` run on the merged questions files must read the
    same option for the ID. An entry on main that already holds an answer-labelled line
    would otherwise be read by that earlier line, not by the closing one.
```
```
  - an OPEN entry on main that already holds an answer-labelled line;
```
```
!done {
  line = $0; sub(/^- /, "", line)
  if (index(line, id ":") == 1) { result = option(substr(line, length(id) + 2)); done = 1; next }
```

ANSWER_AWK (`scripts/lib/dev-cycle-read.sh`) stops at the first answer-labelled line. The design's post-condition only requires that this first line reads the same option. Take an OPEN entry on main that already holds an answer-labelled line reading that option, for example a slipped gloss `Q-422: [3] if the walkthrough agrees`. The post-condition passes. The closed entry's first answer line is then that earlier line, not the `(from PATH:LINE)` closing line. Family 5's new row keys on "a recorded `Q-NNN: [N] (from PATH:LINE)`", so it never fires for this entry: the owner's later deletion, or same-line prose rewrite, of the file line reads silently as the recorded answer (row 21). That is exactly the gap F2 closes, reopened without a word (H2). The bats list (line 253) says such an entry *refuses* whatever its option. Only the stricter rule pass 1 offered as the alternative meets that, so the design text and the acceptance test disagree, and a builder who follows the design text writes a test that fails. Today's main has no OPEN entry with an answer-labelled line (checked), so this is an honest-slip path, not a live one. Confidence is Medium for that reason.

**Recommendation:** Make the post-condition line-exact: ANSWER_AWK (or a sibling output) must report that the line it read *is* the closing line. Or adopt the simpler rule: refuse a file close when the base entry already holds any answer-labelled line. Say which one in the design and in acceptance criterion (1), so it matches the line-253 test.

#### 2. The new check_answer row keys on the cited line number, so a benign reflow of an answers file turns every closed entry citing it into a skip, in consumers the doc does not name

**Severity:** Low
**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:237-240, 326-327`; consumers `scripts/lib/rubric-check.sh:323-336`, `scripts/approval-reask-scan.sh:297-302`, `scripts/build-loop.sh:1967-1985`
**Boundary:** B4, B1
**Move:** 5 (invert the access model), 3 (error path)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
- `scripts/lib/dev-cycle-read.sh`: one `check_answer` contract row (~20). A recorded
  `Q-NNN: [N] (from PATH:LINE)` whose cited line on main no longer reads option N
  (deleted, or changed to prose or `[4]`) is a `skip` naming both.
```
```
            # Closed only by an entry check_answer reads as answered on main
            # (keep, drop, done, or an answer it cannot read as an option);
            # open, a skip, empty or failed output leaves the row open.
```
```
  if [[ "$ans" == skip\ * ]]; then cls="cannot-tell: $pid's answer cannot be read (${ans#skip "$pid": })"
```

This answers the brief's question "could an edited file now block something it should not". Yes, by line drift, not by a flip. A skip never reads as an option, so the row cannot flip an answer. But it keys on LINE. Suppose the owner inserts a line near the top of an answers file, re-sorts it, or adds a heading. Every closed entry citing a later line of that file then "no longer reads option N" at its cited line, even though the same `Q-NNN: [N]` line is still in the file. Each becomes a skip, with no retraction. The doc says only "the next read". The real readers are: `approval()` (an archived merge approval stops approving), `rubric-check.sh` (a rubric row closed by that Q reopens, which blocks an unrelated loop's self-merge), `approval-reask-scan.sh` (`cannot-tell`) and step 7. It fails closed and loudly, so this is not a security violation, and it is rated Low. But clearing it needs the owner to undo an edit to their own file or hand-edit the archive, which is a new chore (S10). The doc names no remedy for it.

**Recommendation:** Key the row on PATH plus ID: a skip only when no `Q-NNN:` line for the ID in the cited PATH (from `ANS_ROWS`) reads option N, or the PATH is gone. Keep LINE as provenance only. Name the four consumers in the row's "Why" note and in family 5, so the build's pre-mortem tests one of them (a rubric qref row).

#### 3. The new row must read PATH:LINE back out of the entry, which is the second suffix parser F4 removed from the gate, and its trigger shape is unanchored

**Severity:** Low
**Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:229-231, 237-240, 326-327`
**Boundary:** B4 (S5)
**Move:** 2 (implicit sanitization assumption)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
  - builds the expected line from `check_answer ID`'s output, the way `approval()` does
    (`answer_word` for the option, the text after ` from ` for the source), and compares
    the two strings exactly, with no second parser of the suffix (FP-208);
```
```
> (2) A `check_answer` row: a recorded closing line whose cited PATH:LINE on main no
> longer reads its option is a `skip` naming both.
```

F4 avoids parsing the suffix in the gate, because answers-file names may hold `)` or ` from ` (line 254 tests that the gate copes). The new row has to do the reverse: it gets PATH:LINE from archive text (S5). ANSWER_AWK prints only the option, heading and Opened today, so the design needs a new output, plus a parse that the doc does not specify. ANSWER_AWK's labels are copied into QKEYS_AWK, QDIFF_AWK and ANSWERS_AWK ("change all of them together"). A naive `(from X:N)` parse has two failure modes. A path holding `)` or `:` selects the wrong cited line, which is either a spurious skip or a match against another line. A session answer whose prose happens to read `Q-300: [1] (from call notes:2)` is treated as provenance and skips. Checked: no archived `Q-NNN:` line on main carries `(from ` today, so nothing changes retroactively.

**Recommendation:** Do it without parsing, as F4 does. For each `ANS_ROWS` row of the ID, build `Q-NNN: [n(H)] (from P:L)` and compare it with the recorded first answer line exactly (or, per finding 2, compare on P and the option). Apply the row only when that line starts with `Q-NNN: [N] (from docs/human-author/answers-` and ends with `)`. Say whether ANSWER_AWK gains an output line, and that its copies need no change.

## Untested bypass candidates

- **An ID in both `--migrated` and `--file-answered`**: rule order in QDIFF_AWK's END loop (`if (id in mk)` is tried before `cleared()`). Not traced: the code is unwritten. The doc lists it as family 9.
- **`--cycle-diff` alone re-checking against the current main while its base is the merge-base**: not traced. The doc's family 9 makes `--land-cycle` (pinned to M) the authority.
- **The new row's position in check_answer's first-match order** relative to rows 17-19 and 21 is unspecified. Placed after row 21 it would never be reached, and placed before row 19 it changes which message a changed-option edit gets. Not traced: the code is unwritten.
- **An answers-file path holding a tab or CR** in the F4 exact compare: `main_entry`'s pathform refuses line breaks only. Not traced to the end, because the compare is unwritten. An exact compare of any bytes should still refuse a mismatch.

## Endorsement Claims

- **Claim:** F3's refusal of an ID in both lists addresses the `--answered` skip in QDIFF_AWK that pass 1 identified (the `ok` set bypasses every check).
  **Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:226, 285-289`; `scripts/build-loop.sh` QDIFF_AWK END (`if ((id in ok) || o[id] == nw[id]) continue`)
  **Evidence:** read-static
  **Verified:** read QDIFF_AWK's BEGIN/END: `ok` comes only from the `ids` variable. The design keeps `--file-answered` IDs out of it and refuses the overlap.
  **Not verified:** the step-9 prose that routes IDs, which is unwritten. A file-read ID passed *only* as `--answered` is still unchecked (an honour-system residual the doc names).
- **Claim:** F4's exact string built from `check_answer` output uses the same split as `approval()`. `answer_word` strips at the first ` from `, and a Q-ID holds none, so a path holding ` from ` yields its full text.
  **Location:** `scripts/lib/dev-cycle-read.sh` `answer_word`; `scripts/build-loop.sh:1971-1974`
  **Evidence:** read-static
  **Verified:** read `answer_word` (`${1%% from *}`) and `approval()`'s `${raw#"$r from "}`.
  **Not verified:** the gate's own construction of `Q-NNN: [N] (from …)`, which is unwritten.
  **route: code-fact-check**
- **Claim:** F2's row has no retroactive effect on main today: no archived or live `Q-NNN:` line carries a `(from ` suffix, and no OPEN entry holds an answer-labelled line.
  **Location:** main's `docs/working/questions-archive.md`, `docs/working/questions.md`
  **Evidence:** executed
  **Verified:** `git show main:docs/working/questions-archive.md | grep -cE '^(- )?Q-[0-9]+: .*\(from '` → 0; an awk scan of OPEN entries in main's questions.md for answer-labelled lines → none. Q-422/424/430/431 are recorded as bare `Q-NNN: [N]`.
  **Not verified:** other repos that run this harness (behemoth-arsenal, philosophy-research).
- **Claim:** F5 is carried into the build brief: acceptance criterion (5) requires the decision-log row to state family 1's residual, and family 1 now says that C removes the OPEN-entry signal.
  **Location:** `docs/working/research-2026-12-09-answers-file-marks-answered.md:258-269, 334`
  **Evidence:** read-static
  **Verified:** read family 1 and criterion (5).
  **Not verified:** the log row's wording, which is unwritten.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff is prose. The design's string handling (awk reads of repo text, exact compares) is covered under Findings 1 and 3, not as an exec, fetch or deserialize sink.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | F1's post-condition checks the option, not the line. A same-option earlier answer line leaves F2's row inert, and the design contradicts the line-253 test | Medium | B2, B4 | `research-…md:233-235, 253` | Medium |
| 2 | The new row keys on LINE: a benign reflow turns closed entries into skips in rubric-check, approval-reask-scan and approval(), none of which the doc names | Low | B4, B1 | `research-…md:237-240`; `rubric-check.sh:323-336` | High |
| 3 | The new row needs a second parser of the `(from PATH:LINE)` suffix (the one F4 removed), and its trigger shape is unanchored | Low | B4 | `research-…md:229-231, 237-240` | Medium |

## Overall Assessment

The pass-1 fixes are mostly correct. F3 (refusing an ID in both lists), F4 (exact compare, as `approval()` builds it) and F5 (residual stated in the log row and the brief) close what pass 1 raised. The F2 row cannot flip an answer: a skip only blocks. It does change how every later reader treats a closed entry. F1 is incomplete. Its option-level post-condition lets a same-option earlier answer line become the closed entry's effective line, and then F2's protection silently does not apply. The doc's own test list already asks for the stricter rule (refuse any pre-existing answer-labelled line), so the fix is to make the design text match it. That is the single most important change. Findings 2 and 3 are about how to specify the new row: key it on PATH plus ID, not on LINE, build the comparison without parsing, and anchor the trigger to the `docs/human-author/answers-` shape. All three can be fixed in place in the research doc and brief; none is architectural. Overall: no findings within the code paths read beyond these three; endorsement claims pending execution verification (the code is unwritten).

## Goal-Alignment Note

- **Success criterion (restated verbatim):** "a markdown report saved to /workspace/.worktrees/wt-2026-12-09-answers-file-marks-answered/docs/reviews/security-review-2026-12-09-answers-file-marks-answered.md (overwrite the pass-1 report), structured per the security-reviewer skill, with `Commit: 34afdab6` at the top; return its Summary Table, Overall Assessment and Goal-Alignment Note in your final message."
- **Answered:** whether F1-F5 are correct and complete (F3, F4 and F5 yes; F1 no, Finding 1; F2 yes, with the specification gaps in Findings 2 and 3); whether the new check_answer row opens its own gap (it cannot flip an answer, line drift can block, Finding 2; it applies only to provenance lines if anchored, Finding 3; no retroactive effect on main today).
- **Out of scope:** a deliberately hostile author forging answers files (S1; family 1's residual is stated); bd7871e6's original content, except where pass 2 changed it; the fact-check's non-security wording items (`--since` time of day, "same-line prose").
- **Escalate:** none. No HALT pattern matched.
