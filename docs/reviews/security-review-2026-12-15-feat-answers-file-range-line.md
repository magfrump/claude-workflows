Commit: 1aa2088d

# Security Review: feat/answers-file-range-line (pass 3, final confirming pass)

**Scope:** the whole branch, `git diff main...HEAD` at 1aa2088d (the code diff is `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/dev-cycle/SKILL.md` and two bats files; the research doc is context). Read in full: `ANSWERS_FILE_AWK` (:1240-1286, comment included), `answers_index` (:1287-1352), `answer_word`, `ans_names`, `entry_at` and `check_answer` (:1478-1604), `OPTION_AWK` and `ANSWER_AWK` (:1167-1227), and the t21 and t22 cases with `af_entries` and `af_commit`.
**Date:** 2026-12-15
**Based on:** the Stage 1 fact-check summary (k=3 at 1aa2088d, FC-1 to FC-7), the rubric at c2a2d07c (acknowledged A3, A10, A17, C3, C9 to C12, C14, C16), and the pass 1 and pass 2 security reports.
**Threat model:** `git show main:docs/constraints.md` S1 covers honest owner slips and honest slips by a same-uid loop. A hostile author forging an answers file is out of scope. H2 requires a gate to fail closed and loudly.

## Trust Boundary Map

```
B1: [owner's answers file on main (docs/human-author/answers-*)] → [FENCE_AWK + ANSWERS_FILE_AWK: single / range / noted / near rows] → [ANS_ROWS]
B2: [ANS_ROWS + the entry's questions-file reading]               → [check_answer loop: ans_names, window, rows 23-25, 17, 19, 20]  → [printed "keep|drop|done ID from P:L" = authority to close an entry or approve a merge]
B3: [git history of the answers file (log %H as K) + questions files at K] → [answers_index csha / entry_at (row 24)]              → [the presence decision for a range-reached entry]
B4 (new): [check_answer's printed skip text (row 24's remedy, row 20's cause)] → [the owner's next edit of an answers file] → [B1 and B3 on the next read]
```

```
S1: answers-file text on main     — runtime-mutable (owner-written) — trusted as the owner's intent (S1), UNTRUSTED as to shape and reach: an honest typo or overshoot is in scope for the parse→authority sink
S2: questions.md / archive         — runtime-mutable (cycle-written) — trusted for headings and dates within the honest-slip model
S3: git log %H / %cs; blobs at K    — per-commit history             — trusted as a record, but K is "the file's last change", which any later edit of the file (by the owner, or a same-uid loop's sweep) moves: UNTRUSTED as evidence of what the range line's author saw
S4: queried ID argv                 — request-time                   — validated ^Q-[0-9]+$ (:1509) before any use
S5: check_answer's own skip text    — code-constant wording          — trusted text, but it steers the owner's next write to S1 (B4)
```

The branch turns one owner line into authority over up to 20 entries. Row 24, the presence rule, is the only guard on how far the range reaches forward. Its evidence (S3) is the answers file's last change, not the range line's. The gate's own row-24 remedy (S5→B4) tells the owner to edit that file.

## Findings

#### 1. Following row 24's remedy for one entry lifts row 24 for every other later-filed entry in the range; any later edit of the file does the same

**Severity:** Medium
**Location:** `scripts/lib/dev-cycle-read.sh:1334`, `:1577`, `:1460-1461`
**Boundary:** B3, B4 → B2
**Move:** 11 (bypasses of the presence guard), 4 (time of check vs. time of use: K is measured at the file's last change, not when the range line was written)
**Confidence:** Medium. The mechanism is executed. Reaching it needs a range line that spans an ID not yet on main when the line was written: an honest overshoot (`Q-001..005` with 004 and 005 unfiled), or an ID that a concurrent session held on a branch and that landed later.
**Legibility-target:** for-author
**Evidence (verbatim):**
```
      else [[ -n "${changed[$c]+set}" ]] || { changed["$c"]="$d"; csha["$c"]="$k"; }; fi
```
(:1334, inside `answers_index`, which continues to :1352. Read: `csha[$p]` reaches ANS_ROWS at :1348 as COMMIT.)
```
        entry_at "$k" "$a" || { echo "skip $a: $p:$l, a range line, reaches $a, but its entry was not in a questions file when that answers file was last changed (commit ${k:0:7}), so it is not read for $a (add $a: [N] to that answers file to answer it; if N is not the range's option, take $a out of the range too)"; return; }
```
(:1577; the enclosing `check_answer` continues to :1604. Read: a range row that passes `entry_at` goes on to `src`/`fr` at :1586, and the open entry prints `$fr $a from $src` at :1603.)
```
# first): the remedy is in the range's file. Known limits: any later change of that file, to another line too, lets
# the range reach an entry filed before that change, and a file that reaches
```
(:1460-1461; the Why comment continues to :1475.)

Executed in a throwaway repo (`…/sec/p1.sh`):
- Setup: Q-001 to Q-003 are on main, all opened 2026-10-12. The owner commits `Q-001..005: [1]` (an overshoot). The cycle then files Q-004 and Q-005 on the same day.
- Before any further edit, Q-004 and Q-005 each print row 24's skip, which is correct.
- Case A: the owner follows the printed remedy for Q-004 only, appending `Q-004: [1]` to that file. Output: `keep Q-004 from …:1` **and** `keep Q-005 from …:1`.
- Case B: the owner instead appends an unrelated `Q-099: [2]` to the same day's file. Again both print `keep … from …:1`.

In both cases Q-005 is approved by a line written before Q-005 existed. The owner never named it, and in case A deliberately left it alone.

The "known limit" is stated in the comment, but it has no rubric row, and the recorded reasoning is wrong for this case. The research doc, design choice 2, reads: "The owner touched the file with the entry on main, which is the same evidence a single line gives." It is not the same evidence: a single line is evidence because the owner typed that entry's ID; an edit of another line of the file says nothing about the range's reach. Since 5af9ef61 (design choice 5) the gate's own text steers the owner into exactly that edit. The owner usually writes one file per day and answers through the day, so an edit after a same-day filing is the normal workflow. A same-uid loop that normalises whitespace across `docs/` also moves K for every answers file. The consequence on a merge entry is an approval through `approval()`.

**Recommendation:** Preferred: measure presence at the commit that last changed the range line itself (`git blame --first-parent --porcelain -L L,L "$MAIN_SHA" -- P`, once per range row), and pass the range row over for an entry it does not reach so the entry's own line answers it (design choice 5's candidate b). Minimum: warn in the remedy text, add a rubric row with a revisit trigger, and correct the research doc's "same evidence" sentence.

#### 2. Some range-like typos are still not detected; each fails toward `open` silently

**Severity:** Low. No authority is granted: each shape reads as nothing and the entry waits, the pre-branch status quo. The property breached is H2's loudness for an answer the owner gave, not integrity (same class as rubric C13).
**Location:** `scripts/lib/dev-cycle-read.sh:1278`
**Boundary:** B1
**Move:** 11
**Confidence:** High (executed)
**Legibility-target:** for-author
**Evidence (verbatim):**
```
  if (t ~ /^Q-[0123456789]+[ \t]*(\.+|-+|\342\200\223|\342\200\224)[ \t]*((Q-?)?[0123456789]|:)/) { rows[++nrows] = "~\t" NR "\tnear"; hint[nrows] = ""; pend = 0; rp = 0; next }
```
Executed (`…/sec/p2.sh`, Q-461 to Q-465 open, querying Q-464). Each prints `open Q-464` with no skip: `Q-463..q-465: [1]`, `Q-463…465: [1]` (U+2026, editor autocorrect of `...`), `Q-463‐465: [1]` (U+2010), `Q-463~465: [1]`, `Q-463/465: [1]`, `Q-463 thru 465: [1]` (the worded-range case, already stated). A fullwidth colon is detected, correctly.

**Recommendation:** widen only the near pattern: add `\342\200\246` (…) and `\342\200\220` (‐) to the separator alternation; accept a lower-case `q`; optionally `~` and `/`. Never widen the range or single-line match.

## Untested bypass candidates

- Presence rule, a same-uid loop commit that rewrites `docs/human-author/answers-*` (a whitespace or line-ending sweep): by Finding 1's path it moves K for every answers file at once. Reasoned, not executed.
- Presence rule and window, a rename of an answers file: `--no-renames` makes it a delete plus an add, so D and K move to the rename commit. Not executed. Single lines share the window half.
- `noted` rule, a U+2028 line separator on the line under a range. Not executed.

## Coverage notes

- FC-1 (row 20's cause keyed on the file): fails closed; its one security angle is B4 (it points the owner at the range line, and any edit of that file is Finding 1's trigger).
- FC-2: comment-only; executed case A confirms the conclusion.
- FC-4: the looser truth helps on security: a correctly shaped `Q-466: [2]` anywhere in a read file is seen through row 17.
- Overlapping ranges in one file (executed): row 17's skip names both lines for the shared entry; correct.
- Bare digit options (`Q-463..465: 3` → done, executed): the single line's option rule, unchanged.
- HINT change for a bare `Q-NNN:` line directly above a range or near line: HINT becomes empty instead of `unrecognized`, which row 18 ignores anyway; no behaviour change.
- `own` vs. a near line: an open entry with its own in-window line ignores near lines, the pre-branch status quo.
- A3, A10, C14: their recorded reasoning still holds under S1; Finding 1 is a different mechanism.
- Shell safety: cleared (primitive sweep).

## Endorsement Claims

- **Claim:** a line that matches `^Q-[0-9]+:` after an optional `- ` is classified as a single answer line before the range and near tests run, so this branch reads no single answer line differently. **Location:** `scripts/lib/dev-cycle-read.sh:1265-1268`. **Evidence:** executed (24 ok over the check-answer, contract-table and file-answered cases). **Not verified:** other callers on range fixtures. route: code-fact-check
- **Claim:** for an open entry, a range row with RESULT order, wide, noted or unrecognized returns a `skip` naming P:L before any `src` is set. **Location:** `scripts/lib/dev-cycle-read.sh:1575-1576`. **Evidence:** executed (t22, `…/sec/p2.sh`). **Not verified:** a refused range in a passed-over file with an accepted range in another file. route: code-fact-check

## Primitive sweep

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `dev-cycle-read.sh:1499` `git cat-file blob "$1:$f"` | S3 (K from `%H`, or "-") | argv element; `f` is a constant | cleared: with K "-" the read fails, and row 24 skips |
| `dev-cycle-read.sh:1499` `awk -v id="$2"` | S4 | ID matched `^Q-[0-9]+$` at :1509 | cleared |
| `dev-cycle-read.sh:1491` `(( ... 10#$n ... ))` | S1, S4 | `*..*` test; zero-strip and length cap | cleared |
| `dev-cycle-read.sh:1327` `git log --format='%x01%cs %H'` | code constant | — | cleared |
| `dev-cycle-read.sh:1576`-`:1600` `echo` | S1, S3 | `p` passed `isanswers`; `l` is NR; no re-parse | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Row 24's remedy for one entry (or any later edit of the file) lifts row 24 for every later-filed entry in the range | Medium | B3, B4 → B2 | `dev-cycle-read.sh:1334`, `:1577` | Medium |
| 2 | Range-like typos outside the near detector (`…`, `‐`, `q-`, `~`, `/`) read as nothing | Low | B1 | `dev-cycle-read.sh:1278` | High |

## Overall Assessment

The pass-2 fixes add no new over-read on the paths read; single-line behaviour is unchanged on everything executed; refused ranges fail closed. One integrity gap remains that earlier passes did not file: Finding 1 (executed: Q-005 reads `keep` from a line written before Q-005 existed, after the owner answered only Q-004). It is fixable in place. Finding 2 is a fail-toward-wait gap in C13's class.

## Goal-Alignment Note

- Success criterion (restated verbatim): "a security review in the security-reviewer skill's format, returned as your final message, each finding with Severity, Location, verbatim Evidence, Confidence and Legibility-target, ending with the Goal-Alignment Note."
- Answered: yes. Over-read: yes, through Finding 1 (executed). Silently ignored answers: only Finding 2's shapes (fail toward wait).
- Out of scope: hostile forging (S1); performance and API wording except where it steers an owner's write (B4); FC-2, FC-3, FC-5 to FC-7.
- Escalate: Finding 1 needs a decision before merge (fix or acknowledged limit); FC-1 shares B4 with it.
- Questions I would have asked: does the owner keep one answers file per day and append to it during the day?
- Decisions I made: filed Finding 1 though the comment states the limit, because no rubric row records it and its recorded reasoning is wrong; kept Finding 2 at Low, consistent with C13.
