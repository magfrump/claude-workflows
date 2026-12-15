Commit: 1aa2088d

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-15-answers-file-range-line (branch `feat/answers-file-range-line`, HEAD 1aa2088d)
**Scope:** branch diff `git diff main...HEAD`: `scripts/lib/dev-cycle-read.sh` (ANSWERS_FILE_AWK, answers_index, the check_answer comment table and Why paragraph, ans_names, entry_at, check_answer), the `--check-answer` header in `scripts/dev-cycle.sh`, step 7 of `skills/dev-cycle/SKILL.md`, `docs/working/research-2026-12-15-answers-file-range-line.md`, the bodies of commits 553328f2, 7339d4d4, 5af9ef61, c0a21abd and f9dab9e9, and the ✅ Fixed status cells of `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md`
**Checked:** 2026-12-15
**Total claims checked:** 39
**Summary:** 30 verified, 7 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable

Before checking, I read `docs/reviews/hallucination-patterns.md`. No claim here matches a logged pattern. The closest is the family of miscounted figures in commit bodies (for example "the fast suite (2481 ok...)"), and I checked every count against its source. The one Incorrect verdict (claim 8) is a miscount of a corpus, not an invented symbol, so it does not go in the log. I wrote nothing to the repository.

Where the execution logs are: every executed probe ran in a throwaway repo under `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r1/repos/`, using the helper `fc-r1/h.sh`, a copy of the bats helpers `af_entries` and `af_commit`. Each probe ran the worktree's `scripts/dev-cycle.sh --check-answer`. The captured output is in `fc-r1/logs/`. All of these paths are under `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/`. Below, `LOGS` means `/tmp/claude-1000/s/019119643728/scratchpad/2026-12-15-answers-file-range-line/fc-r1/logs`.

Test runs:
- Command `bats --filter 'check-answer' test/scripts/dev-cycle.bats`, run in the worktree from 2026-12-15T18:48:50Z: 18 of 18 ok, exit 0. Output: `LOGS/dev-cycle-check-answer.txt`.
- Command `bats --filter 'cycle-diff' test/scripts/build-loop-orchestrator.bats`, run in the worktree: 17 of 17 ok, exit 0, finished 2026-12-15T18:49:23Z. Output: `LOGS/orch-cycle-diff.txt`.
- Command `bats -f "check_answer's contract table" test/scripts/dev-cycle.bats`, run in the worktree at 2026-12-15T18:45Z: 1 of 1 ok, exit 0. Output: `LOGS/contract.txt`.

---

## Claim 1: Each ✅ Fixed status cell in the rubric names a commit that makes the stated change

**Location:** `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md:20-75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every ✅ Fixed cell (R1, A1, A2, A4–A9, A11–A16, A18, C1, C2, C4–C8, C13, C15): each change is in its cited commit's diff. Does not establish the Finding cells' own figures (for example C4's "165 of 166"), and does not re-judge Acknowledged rows.

I grepped the added lines of each cited commit:
- 7339d4d4 adds `function note() { if (rp) sub(/[^\t]+$/, "noted", rows[rp]); rp = 0 }` (A1).
- 7339d4d4 changes `-  if (... -z "$src" && -n "$near" ...` to `+  if [[ "$hit" == open && -z "$own" && -n "$near" ]]` (A2).
- 7339d4d4 renames the legend label `t20` to `t21` and adds the `uniq -d` legend check (A4).
- 7339d4d4 adds `fw="$rw"` and the row-17 echo `$fr$fw ... $res$rw` (A5).
- 7339d4d4 adds "28 answers files" (A8), fills Task status and "Actual context cost" (A9), adds "Q-7 is not Q-007" (C5), adds "has the merge as K" (C4) and "per number" (C7).
- 5af9ef61 adds `add $a: [N] to that answers file` (R1, C8), `cw=` (A11), `no line of $a's own` (A15), `((Q-?)?[0123456789]|:)` and the `Q-7..Q9` test line (C13), `"\001DATE SHA"` (A14), "only for an entry on main" (A12), "opened on or before the file's last change" (A13), `Q-18446744073709551617` (C1), "not counting the range line" (C15), and the Rollback "same option" wording (A18).
- c0a21abd rewrites C1, C8 and A6 to cite 5af9ef61 (A16).
- f9dab9e9 reduces R1's cell to `Fixed (5af9ef61) |`.

**Evidence:** `git show 7339d4d4`, `git show 5af9ef61`, `git show c0a21abd`, `git show f9dab9e9` (searched for the strings quoted above)

---

## Claim 2: "Other callers of check_answer ... None reads ANS_ROWS itself"; file_cleared is at build-loop.sh 3053-3062; "The awk is mawk here"; main_file treats "odd " / "unbalanced " as a refusal

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:17-27`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the caller list, where ANS_ROWS is read, where file_cleared sits, which awk is installed, and main_file's refusal prefixes. Does not establish anything about callers outside `scripts/`.

- `rg -l ANS_ROWS scripts hooks skills test` finds only `scripts/lib/dev-cycle-read.sh`.
- The files that call `check_answer` are approval-reask-scan, build-loop, dev-cycle, board-answer, board-collect and rubric-check. In `landings.sh` and `questions.sh` it appears only in comments.
- `file_cleared` is defined at `scripts/build-loop.sh:3052`, and its body is lines 3053-3062.
- The installed awk is `mawk 1.3.4` (`/usr/bin/mawk`).
- main_file reads `case "$FILE_OUT" in odd\ *) ... unbalanced\ *)` (`scripts/lib/dev-cycle-read.sh:614-617`).

**Evidence:** `scripts/build-loop.sh:3047-3062`, `scripts/lib/dev-cycle-read.sh:602-618`

---

## Claim 3: "What the reader prints for a single `Q-NNN:` line does not change (brief criterion 6). Guard: every existing case in the suites passes unchanged."

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:23`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every existing `--check-answer` and `--cycle-diff` case (all pass) and the single-line path through `own=1`, `rw`, `fw`, `cw`, the `~` branch and the row-12 loop. Does not cover one case, which is a change: an entry closed from a single line, in a file that also holds a refused range spanning the ID, now gets row 20 text that names the range.

The tests pass: 18 of 18 check-answer cases and 17 of 17 cycle-diff cases (exit 0).

What I found by reading the single-line path:
- `ans_names` returns 0 at once on string equality (`[[ "$1" != "$2" ]] || return 0`, `scripts/lib/dev-cycle-read.sh:1487`).
- `rw` and `fw` are empty for a single line, so row 17's text is the same as before.
- A `~` row is skipped before `ans_names` (`:1554-1558`).
- A HINT that a looks-like or range line used to produce was always `unrecognized`, and `""` has the same effect on row 18. I read this from `OPTION_AWK` at `:1168-1173`: a text starting `q-` falls to `return "unrecognized"`.

The case that changes: the cause text at `:1600` is `${cw:-deleted, changed, or the file gone}`, and `cw` is set for any refused range spanning the ID in the cited file (`:1580`). I tested this in a probe. A closing line cites `F:5`, a single line that has since been deleted, and a refused range `F:1` spans the entry. The skip names the range, not the deletion:

```
skip Q-466: its entry ... records "Q-466: [3] (from .../answers-12-14-26.txt:5)", but no line ... reads that option for Q-466 now (docs/human-author/answers-12-14-26.txt:1, a range line, answers with something other than one plain option ...)
```

Precise version: single-line output is unchanged unless the cited answers file also holds a refused range line spanning the ID.

Provenance for the probe: probe p2, run from `fc-r1/repos/p2` at 2026-12-15T18:47:38Z, rc 0.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1552-1603`, `LOGS/dev-cycle-check-answer.txt`, `LOGS/orch-cycle-diff.txt`, `LOGS/p2-row20.txt`

---

## Claim 4: Limits table: the answer is exactly one plain option with blanks around it; B at or above A (`Q-463..9` is refused for the entries between); at most 20 entries; at most 6 digits per number, and a longer number is treated as a line that only looks like a range

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:63-66`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the plain() set, the order, width and digit rules, and treating more than 6 digits as a looks-like line. Does not establish the "a day's merge entries have stayed under 15" rationale.

The code reads `function plain(r) { ...; return r ~ /^(\[[123]\]|[123]|keep|drop|done)$/ }` (`scripts/lib/dev-cycle-read.sh:1259`) and `if (b < a) ... "\torder"` / `(b - a >= 20 ? "wide" : plain(r) ? option(r) : "unrecognized")` (`:1273-1274`). `b - a >= 20` means 21 or more entries.

What the probes and tests showed:
- `Q-1..2:   DONE  ` reads `done`, `Q-3..3: [1].` is refused, and `Q-4..4: 1` reads `keep`.
- `Q-3..1000000: [1]` is named as a looks-like line.
- Test t22 pins `Q-30..50` as wide and `Q-10..29` as read.

Provenance: probe p3, run from `fc-r1/repos/p3` at 18:48:04Z, rc 0.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1259-1278`, `LOGS/p3-awk.txt`, `test/scripts/dev-cycle.bats:1246`

---

## Claim 5: "70 of the 169 answer lines ... have text directly under them, 2 more after a blank line (not counting the range line itself ...)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:68`
**Type:** Reference (corpus count)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts at 069c1fe3, which are the same at 3f64b5a6 and main. Does not establish how "text" was classified beyond: not blank, and not an answer or range line.

An awk pass over the concatenated `answers-*` blobs gave: `answer lines 169 direct text under 70 after a blank 2 range after blank 1`. All three commits gave the same result.

Provenance: bash over `git cat-file` output, run in the worktree at about 18:48Z, exit 0.

**Evidence:** `LOGS/p5-corpus.txt`

---

## Claim 6: "Over the 28 answers files on the default branch it [the detector] matches no line (the one range line is the only line starting `Q-NNN` not followed by a colon)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:78`
**Type:** Reference (corpus count)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 28 files and the detector regex as shipped at `:1278`. Does not establish anything about files added later.

Running the shipped regex over the corpus (1,414 lines in 28 files) printed only `starts-Q-not-colon: Q-463..469: [1]`, and no `near:` line.

Provenance: awk run in the worktree at about 18:48Z, rc 0.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1278`, `LOGS/p5-near-corpus.txt`, `LOGS/p5-corpus.txt`

---

## Claim 7: "b fails the brief's own motivating line, which spans a judgment entry (Q-463, `blocked-`) and merge entries"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:144`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the slugs at 7b2d481c. Does not establish the design judgment.

At 7b2d481c, `### Q-463 · blocked-2026-12-14-override-log-prefilter-1`, and Q-464 to Q-469 are all `merge-2026-12-15-...`.

**Evidence:** `git show 7b2d481c:docs/working/questions.md` (in a scratch clone)

---

## Claim 8: "[observed: awk over the 28 `docs/human-author/answers-*` files ..., 1,414 lines] one line names a question ID anywhere but at the start of its own answer line (`See Q-117; ...`)"; also "1 line in 1,414"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:154`. The same figure appears at `:170` and `:306`, in the body of 5af9ef61, and in rubric row A10.
**Type:** Reference (corpus count)
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** The "28 files" and "1,414 lines" parts check out. The "one line" count does not. The verdict does not establish whether the larger count would change design choice 4.

The corpus does have 28 files and 1,414 lines. But four lines, not counting the range line, name a question ID other than at the start of their own answer line:

```
answers-10-12-26.txt  See Q-117; this test process is too disruptive.
answers-11-20-26.txt  │ ui-polish · ... (Q-155, Q-121). B15 still holds in live │
answers-11-20-26.txt  - merge/session-5 reached main by fast-forward ... Split to Q-168 and Q-182, so nothing went untracked.
answers-11-3-2026.txt (docs/working/dd-branch-verify-without-install.md [5], Q-165 [1]). Run it on the
```

The precise figure is 4 lines in 1,414. These lines name 6 IDs: Q-117, Q-155, Q-121, Q-168, Q-182 and Q-165. This number is a premise of design choice 4's S1 weighing (S1 is the constraint "weigh a restriction's friction against the risk it removes"), and the commit body, the rubric (A10) and "For the dev cycle" all repeat it.

Provenance: grep over `git cat-file` blobs at main, run in the worktree at about 18:48Z, rc 0.

**Evidence:** `LOGS/p5-mentions.txt`, `LOGS/p5-corpus.txt`

---

## Claim 9: "under a single line's answer the same shapes are equally unseen: `Q-466: [1]` followed by `* Q-466: [2]`, `Q-466 : [2]` or `Q-0466: [2]` prints `keep Q-466 from …:1`, and so does a note above it"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:154`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a single line followed directly by each shape, and a note above. Does not cover the same shapes under a range (see claim 14).

Probe p9 printed `keep Q-466 from docs/human-author/answers-x.txt:1` for each of the three shapes, and for `Q-466 - [2]` and `**Q-466: [2]**`. With `hold Q-466` above the line it printed `keep Q-466 from ...:2`.

Provenance: probe p9, run from `fc-r1/repos/p9` at 18:50:42Z, rc 0.

**Evidence:** `LOGS/p9-corrections.txt`

---

## Claim 10: Test specification row: "7 digits, three dots, ... | `skip` (row 25) on open entries with no other answer; an entry with its own line still reads it"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:225`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Expected cell's condition. Does not cover the other cells of the row.

Since 7339d4d4, row 25 checks `-z "$own"`, not `-z "$src"`: `if [[ "$hit" == open && -z "$own" && -n "$near" ]]` (`scripts/lib/dev-cycle-read.sh:1593`). So an entry that a range answers still gets the skip. t22 pins exactly that: `skip Q-10: $N:2 $L no line of Q-10's own (Q-10: [N]) is read` (`test/scripts/dev-cycle.bats`, the t22 case at :1246). "With no other answer" is the wording from before 7339d4d4. Precise version: "on dated open entries whose window holds the file and that have no `Q-NNN:` line of their own read". This is the same drift rubric row A17 acknowledges for commit bodies, but this text sits in an editable doc.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1593-1595`, `test/scripts/dev-cycle.bats:1246-1301`

---

## Claim 11: Rollback: after a revert, "an entry already closed from a range line turns into row 20's skip ..., which the owner clears by adding a single line for it, with the same option, to the answers file the entry cites"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:229`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers row 20's match logic, which is the same on main and on the branch. Does not establish the window condition (the cited file must not be passed over, which holds for a file added on or after Opened:). The revert was not executed.

Row 20 clears when `[[ -n "$n" && "$rec" == "$a: [$n] (from $p:"* ]]` and the rest is digits followed by `)` (`scripts/lib/dev-cycle-read.sh:1584-1585`). This is the same on main. A same-option single line in the cited file sets `cl=1`, whatever its line number.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1583-1585`, `:1599-1600`

---

## Claim 12: Pre-mortem "Covered" cells for rows 1–5 and 7–15 each name a test that pins the family

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:237-251`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each cited test existing and passing, and row 1's length-cap test failing without the cap. Does not cover row 6's row citation (claim 13), the wording of row 15 (claim 14), or row 16 (Not covered, by its own statement).

The tests that pin each row:
- Row 1: the 7-digit range is in t22's near loop (`'Q-7..1000000: [1]'`). I deleted `${#n} <= 6 &&` from a copy of HEAD, and t22 then failed at `open Q-18446744073709551617`, with `skip Q-18446744073709551617: ...answers-10-12-26.txt:1, a range line, ...`.
- Row 2: `- Q-007..Q-011: drop` in t21.
- Rows 3 and 4: Q-021 and Q-022 in t21.
- Row 5: the fenced line, the code span and `see Q-7...9` in t22.
- Row 7: `'Q-4..4: [1] but not Q-4'` and `except Q-9`.
- Row 8: t22's skips.
- Row 9: `notes.txt` in t21.
- Row 10: `Q-6..5` and `Q-30..50`.
- Row 11: Q-008 and Q-010.
- Row 12: the narrow and prose cases in t21.
- Row 13: the dash, dot, en dash, em dash and `Q9` shapes.
- Row 15: `Q-9.: [2]`.

All of these pass. Provenance for the cap-removal run: command `bats --filter 'check-answer refuses a range line' test/scripts/dev-cycle.bats`, cwd `fc-r1/tree-nocap` (HEAD archive with the cap removed), 2026-12-15T18:49:37Z, exit 1 as expected.

**Evidence:** `test/scripts/dev-cycle.bats:1173-1301`, `test/scripts/build-loop-orchestrator.bats:1268`, `LOGS/p7-nocap.txt`, `LOGS/dev-cycle-check-answer.txt`

---

## Claim 13: Pre-mortem row 6: "A list that starts with a single ID (`Q-1, Q-5..7: [1]`) is not seen and reads as nothing (row 13)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:242`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the line produces. Does not establish anything about undated entries.

The line is read as nothing: probe p9 printed `open Q-1` and `open Q-5`. But row 13 is "H open, O none, no file line" (`scripts/lib/dev-cycle-read.sh:1397`), the undated case. For a dated open entry, `open ID` comes from row 22's "otherwise" (`:1406`). Precise version: "(row 13 or 22)", or just "prints open".

Provenance: probe p9 at 18:50:42Z, rc 0.

**Evidence:** `LOGS/p9-corrections.txt`, `scripts/lib/dev-cycle-read.sh:1397`, `:1406`

---

## Claim 14: Pre-mortem row 15: "A correction in another shape (`* Q-466: [2]`, `Q-466 : [2]`, `Q-0466: [2]`, `Q-466 - [2]`, `**Q-466: [2]**`) is not seen and the range's option stands"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:251`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these shapes placed directly under a range, and placed elsewhere. Does not cover a hostile placement.

The statement holds when the shape is not on the range's next non-blank line. When it is on that line, four of the five shapes are text, and they refuse the range (`noted`). Under `Q-466..467: [1]` and a blank line, `* Q-466: [2]`, `Q-466 : [2]`, `Q-466 - [2]` and `**Q-466: [2]**` each printed:

```
skip Q-466: ...answers-x.txt:1, a range line, is followed by a line of text (an exception would be written there), so it is not read for Q-466
```

Only `Q-0466: [2]`, which is a well-formed answer line for another ID string, leaves `keep Q-466 from ...:1`. This comes from `if (t !~ /^[ \t]*$/) note()` (`scripts/lib/dev-cycle-read.sh:1279`), whereas a `Q-NNN:` line resets `rp = 0` (`:1267`). Precise version: "...is not seen, and the range's option stands, unless it is the range's next non-blank line, where every shape but `Q-0466: [2]` refuses the range". The statement errs on the safe side.

Provenance: probe p9 at 18:50:42Z, rc 0.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1262-1281`, `LOGS/p9-corrections.txt`

---

## Claim 15: "What was built": the awk rows, answers_index's commit, ans_names, entry_at, rows 23–25, the tests, build-loop.sh unchanged, and `confine-tests.sh --probe` exits 3

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:258-265`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the files and functions the diff touches. Does not establish the confine-tests exit code, which I did not re-run (it is a host-environment fact).

`git diff main...HEAD -- scripts skills test` touches 5 files: dev-cycle.sh, the lib, SKILL.md, and the two bats files. `scripts/build-loop.sh` is not among them. The functions are at `scripts/lib/dev-cycle-read.sh:1258-1286`, `:1313-1352`, `:1486-1503`, and rows 23–25 at `:1407-1409`.

**Evidence:** `code-diff.patch` (the shared diff), `scripts/lib/dev-cycle-read.sh:1258-1503`

---

## Claim 16: "For the dev cycle": the range now answers each open entry; it is refused when it spans more than 20, runs backwards, or reaches an entry not yet filed, and that skip says to add the entry's line to that same file (a line in another file does not lift it); the looks-like skip and the board's `UNREADABLE` line; a note under a range after the close; the 2026-12-14 line "will read as `keep` for whichever of Q-463 to Q-469 are still open: all seven were on the default branch at that file's commit (7b2d481c)"

**Location:** `docs/working/research-2026-12-15-answers-file-range-line.md:290-300`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet against the probes and tests. Does not cover the exception/correction bullet's "a correction under another bullet ... is not seen" when that line is the range's next non-blank line: such a line refuses the range, as the same bullet's first sentence implies. The 2026-12-14 bullet is conditional, and on current main none of Q-463 to Q-469 is still open.

What the probes showed:
- Probe p1 printed row 24 for an own line in `answers-a.txt` and in `answers-c.txt`, and `keep`/`drop` once the line is in the range's file.
- `board-collect.sh:30` documents `UNREADABLE ID (check_answer: ...)`.
- Q-463 to Q-469 each appear once at 7b2d481c, and 7b2d481c is the only first-parent commit on `answers-12-14-26.txt`, whose line 9 is `Q-463..469: [1]`.
- Running the HEAD reader against a clone of main printed `keep Q-463` through `keep Q-469`. These come from their recorded `Q-46N: [1]` lines, so all seven were already answered.

Provenance:
- Probe p1, from `fc-r1/repos/p1` at 18:47:23Z, rc 0.
- Command `bash .../scripts/dev-cycle.sh --check-answer Q-463 ... Q-469`, cwd `fc-r1/repos/clone`, at 18:50:12Z, exit 0.

**Evidence:** `LOGS/p1-row24.txt`, `LOGS/p8-real-main.txt`, `scripts/lib/board-collect.sh:30`

---

## Claim 17: `--check-answer` header: a range line "is that line for each entry numbered A to B, read only within limits (one plain option and no text after or under it, B not below A, at most 20 entries, and only for an entry on main when the file last changed); a range line outside them, and a line that only looks like a range, is a skip naming it for an open entry (check_answer's rows 23 to 25 say when)"

**Location:** `scripts/dev-cycle.sh:89-95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed limit and the skip for open entries, deferring "when" to rows 23–25. Does not cover the undated case (row 12 names the line but not the range's reason) or the 6-digit limit, which the header leaves to the looks-like clause.

Each limit matches `plain()`, `order`, `wide`, `noted` (`scripts/lib/dev-cycle-read.sh:1259-1275`) and `entry_at "$k"` (`:1577`). t21 and t22 pin each skip.

Provenance: the test run above.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1259-1281`, `:1566-1582`, `LOGS/dev-cycle-check-answer.txt`

---

## Claim 18: ANSWERS_FILE_AWK comment on a range row: "Q-A..B:" or "Q-A..Q-B:", each number at most 6 digits; row "LO..HI<TAB>LINE<TAB>RESULT<TAB>", lower first; RESULT is order, else wide, else a plain option, else unrecognized ("a range's next line is never a HINT"); "noted when the next line that is not blank is none of the three kinds of line here (text, a fence line too)"

**Location:** `scripts/lib/dev-cycle-read.sh:1240-1250`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the order in which RESULT is decided, plain(), the `note()` order, fence lines and CRLF. Does not cover a CR inside a line, which FENCE_AWK refuses for the whole file.

`rp = (rows[nrows] ~ /\t(keep|drop|done)$/) ? nrows : 0` (`:1275`). `note()` runs on a fence line (`fence($0) { pend = 0; note(); next }`, `:1262`) and on any non-blank text (`:1279`). A `Q-NNN:` line and a near line set `rp = 0` without noting.

What probe p3 showed:
- A fence after a blank under a range gives `is followed by a line of text`.
- A CRLF file reads `keep Q-1`, `keep Q-2` and `drop Q-3`, because of `{ sub(/\r$/, "") }` at `:1261`.
- A bare `Q-1..2:` followed by `[1]` is refused as `answers with something other than one plain option`.
- A bare `Q-3:` followed by a range reads `unrecognized Q-3`, so the range is no HINT.

Provenance: probe p3 at 18:48:04Z, rc 0.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1258-1286`, `LOGS/p3-awk.txt`

---

## Claim 19: ANSWERS_FILE_AWK comment on a looks-like line: "~<TAB>LINE<TAB>near<TAB>": "Q-" and digits, optional blanks, then dots, hyphens, one en dash or one em dash, optional blanks, then a digit, "Q-" or "Q" and a digit, or a colon, when it is not a range line

**Location:** `scripts/lib/dev-cycle-read.sh:1251-1256`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the regex and the shapes t22 lists. Does not establish detection of `* ` or `1. ` bullets, which the doc says are not detected.

The regex is `/^Q-[0123456789]+[ \t]*(\.+|-+|\342\200\223|\342\200\224)[ \t]*((Q-?)?[0123456789]|:)/` (`:1278`), checked only after the range branch fails. t22's eleven looks-like shapes, including `'Q-7..Q9: [1]'` and `'Q-0000007..9: [1]'`, each produce the row 25 skip. Its six not-a-range lines each produce `open Q-9`.

Provenance: the test run above.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1278`, `LOGS/dev-cycle-check-answer.txt`

---

## Claim 20: answers_index: ANS_ROWS is "ID<TAB>PATH<TAB>LINE<TAB>RESULT<TAB>DATE<TAB>CHANGED<TAB>COMMIT<TAB>HINT" ... "COMMIT that commit's full id ("-" if there is none)"; the log token is "\001DATE SHA"; changed is "the newest commit of any status but a delete"

**Location:** `scripts/lib/dev-cycle-read.sh:1300-1305`, `:1321-1324`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the field order, the `%x01%cs %H` token, where csha is set (the `d` filter, first match newest first), the `:--` fallback, and the merge-as-K behaviour. Does not establish a reachable case for `-`: an added file is always also in the `d` log.

- The format is `--format='%x01%cs %H'` (`:1327`) and the token is split by `k="${d#* }"; d="${d%% *}"` (`:1330`).
- csha is set only in the `else` (flt `d`) branch when `changed` is not yet set (`:1334`).
- The row is built as `"${changed[$p]-$d}"$'\t'"${csha[$p]:--}"$'\t'"$t"` (`:1348`).
- Probe p10: with an answers file merged from a side branch, the range reached Q-022, which was filed on main before the merge (`keep Q-022 from ...answers-b.txt:1`), so K is the merge.

Provenance: probe p10 at 18:51:08Z, rc 0.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1313-1352`, `LOGS/p10-merge-entry_at.txt`

---

## Claim 21: Terms: a single line is "for ID (its own string: Q-7 is not Q-007)"; a range line is a file line for every ID "whose number, leading zeros dropped, is in its span (ans_names)"

**Location:** `scripts/lib/dev-cycle-read.sh:1367`, `:1372-1374`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers matching single lines by string and ranges by number. Does not establish queried IDs of more than 6 significant digits, which claim 31 covers.

- `ans_names` returns 0 on string equality and 1 for a non-range row (`:1487-1488`), then compares by number.
- t21: `- Q-007..Q-011: drop` answers Q-007, and `Q-7` is "no such entry".
- Probe p3: `done Q-0000004 from ...:1` and `done Q-4 from ...:1` for `Q-3..4: [3]`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1486-1492`, `LOGS/p3-awk.txt`, `test/scripts/dev-cycle.bats:1173`

---

## Claim 22: Placement: "rows 23 and 24 are checked with them, for each line after row 16 and before row 17; row 25 after the last line, then rows 19 and 20"

**Location:** `scripts/lib/dev-cycle-read.sh:1382-1384`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the order of checks in the row loop and after it. Does not establish anything about rows 1–15.

Inside the loop the order is: row 16 (`:1564`), the range block with rows 23 and 24 (`:1575-1577`), row 17 (`:1587`), then row 18 (`:1589`). After the loop it is row 25 (`:1593`), row 19 (`:1597`), then row 20 (`:1599`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1552-1603`

---

## Claim 23: Rows 12, 16, 17 and 19 now cite t21/t22 as pinning them for a range line

**Location:** `scripts/lib/dev-cycle-read.sh:1396`, `:1400`, `:1401`, `:1403`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each cited test asserts that row's text for a range line. Does not establish the older labels on those rows.

- Row 12: t22 `skip Q-51: ... has no Opened: date ..., so $G:6 is not read` (G:6 is `Q-51..51: [1]`).
- Row 16: t21 `skip Q-021: $G:2 is in a file added before ...` (G:2 is a range).
- Row 17: t21 `skip Q-008: $F:6 reads drop but $F:7 reads keep`, and t22's Q-8 line.
- Row 19: t21 `skip Q-010: its entry ... reads keep but $F:6 reads drop`.

All pass.

**Evidence:** `test/scripts/dev-cycle.bats:1173-1301`, `LOGS/dev-cycle-check-answer.txt`

---

## Claim 24: Row 20: "(CAUSE: deleted, changed, or the file gone; with a refused range line for ID in that file, P:L, a range line, WHY)"; terms: "row 20 prints 'P:L, a range line, WHY' as its cause when REC cites that line's file"; research doc: an entry closed from a range line refused later "meets row 20's skip, which names the range line and the reason"

**Location:** `scripts/lib/dev-cycle-read.sh:1404`, `:1377-1378`; `docs/working/research-2026-12-15-answers-file-range-line.md:70`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the condition under which `cw` replaces the default cause. The condition, read literally, matches the code. What the text implies, that the named line is the cited line or the cause, does not always hold.

The code is `[[ "$rec" != "$a: ["[123]"] (from $p:"* ]] || cw="$p:$l, a range line, $why"` (`:1580`). It runs for every refused range row that spans the ID in the cited file, so the last such row wins. Three probes in p2:
- (ii) The entry was closed from a single line `F:3`, which a refused range `Q-465..465: hold it` then replaced. The skip names `F:3, a range line, ...`.
- (iii) The cited range is `F:1` (refused by a note under it), and a second refused range at `F:5` spans the ID. The skip names `F:5`, not the cited `F:1`.
- (iv) The cited single line `F:5` was deleted, and an unrelated refused range `F:1` spans the ID. The skip names `F:1`'s reason, although the cited line was deleted.

The skip fails closed in every case. Only the cause text misattributes. Precise version: "...with a refused range line for ID anywhere in that file, the last such line, P:L, a range line, WHY", or restrict `cw` to the line REC cites.

Provenance: probe p2 at 18:47:38Z, rc 0.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1578-1581`, `:1599-1600`, `LOGS/p2-row20.txt`

---

## Claim 25: Row 23: condition, printed text and WHYs ("ends below its start; spans more than 20 entries; is followed by a line of text ...; answers with something other than one plain option ...")

**Location:** `scripts/lib/dev-cycle-read.sh:1407`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the echo text, word for word, and the four WHY strings for open entries. Does not establish order or precedence against rows 12 and 16, which claim 22 covers.

The echo is `"skip $a: $p:$l, a range line, $why, so it is not read for $a"` (`:1576`), with the WHY strings at `:1570-1573`. These match the table. t21 and t22 pin each one.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1566-1577`, `LOGS/dev-cycle-check-answer.txt`

---

## Claim 26: Row 24: the condition, and the printed remedy "(add ID: [N] to that answers file to answer it; if N is not the range's option, take ID out of the range too)"

**Location:** `scripts/lib/dev-cycle-read.sh:1408`, `:1577`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text matching the echo and both halves of the remedy (with the range's option, and with another option once ID is out of the range). It also covers that another option with ID still in the range is a row 17 skip, and that a line in another file leaves the skip. Does not establish a case with D before O; there row 16 fires first and row 24 is never reached.

Probe p1:
- (d) `Q-022: [1]` added to the range's file printed `keep Q-022 from ...answers-b.txt:1`.
- (e) With Q-022 out of the range, `Q-022: [2]` printed `drop Q-022 from ...:2`.
- (b) and (c) With the other option while still in the range, row 17 printed `...:1 reads keep but ...:2 reads drop`, in either order.
- (a) The entry's own line in `answers-a.txt` left row 24.
- An extra probe (p10) gave a duplicate heading at K: row 24, since `entry_at` treats `dup` as no entry.

Provenance: p1 at 18:47:23Z, rc 0; p10 at 18:51:08Z, rc 0.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1577`, `LOGS/p1-row24.txt`, `LOGS/p10-merge-entry_at.txt`

---

## Claim 27: Row 25: "H open, O set, no file line read but range lines (or none), and a near line P:L, the first in a file not passed over (its D or C on or after O)"; the printed text

**Location:** `scripts/lib/dev-cycle-read.sh:1409`, `:1554-1557`, `:1593-1594`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the window condition, `own` being set only for single lines not passed over, first-only, and the echo text. Does not establish precedence over an earlier return.

- `near` is set when `hit` is open, `near` is empty and `!(d < O && c < O)` (`:1556`).
- `own=1` is set only in the non-range branch after the window checks (`:1582`).
- The final test is `[[ "$hit" == open && -z "$own" && -n "$near" ]]` (`:1593`), and the echo matches the table.
- t22 pins the old file passed over, the range-answered entry being named, and `Q-51` (undated) staying `open`. Probe p3 showed a near line on a range's next line naming both the range-answered entry and the unanswered one.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1552-1595`, `LOGS/p3-awk.txt`, `LOGS/dev-cycle-check-answer.txt`

---

## Claim 28: "A single line has no such rule, but one in another file does not lift row 24 (the range's row is met first): the remedy is in the range's file."

**Location:** `scripts/lib/dev-cycle-read.sh:1458-1460`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The conclusion (another file does not lift row 24) is verified for files sorting before and after. The parenthetical mechanism holds only when the other file sorts after the range's file.

ANS_ROWS is walked in tree order of paths. With the entry's own line in `answers-a.txt`, which sorts before the range's `answers-b.txt`, that line is met first and sets `src`. Then the range row returns row 24 anyway (probe p1 (a)). Precise version: "(the range's row returns its skip whenever it is reached, before any answer is printed)".

Provenance: p1 at 18:47:23Z, rc 0.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1577`, `:1586-1587`, `LOGS/p1-row24.txt`

---

## Claim 29: Known limits: "any later change of that file, to another line too, lets the range reach an entry filed before that change, and a file that reaches the default branch in a merge has the merge as K; a wrong number in a well-formed range ... answers every open entry it then spans, up to the 20"

**Location:** `scripts/lib/dev-cycle-read.sh:1460-1465`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two K behaviours and the width bound. The wrong-number limit is static: it follows from the window and presence rules passing older entries. Does not establish that the cycle's final message shows an overshoot.

- p1 (d): an edit of G after Q-022 was filed moved K, and the range then read Q-022.
- p10: a merge gave K as the merge, and Q-022, filed on main before the merge, was answered.

Provenance: p1 at 18:47:23Z and p10 at 18:51:08Z, both rc 0.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1326-1334`, `:1496-1503`, `LOGS/p1-row24.txt`, `LOGS/p10-merge-entry_at.txt`

---

## Claim 30: "An exception or a correction is seen only there, after the range's option and on the next line that is not blank: a note anywhere else ... and a correction in another shape ("* Q-466: [2]", "Q-466 : [2]", "Q-0466: [2]") are not seen under a range ... A list ... or a worded range ... is not seen and reads as nothing, as before."

**Location:** `scripts/lib/dev-cycle-read.sh:1467-1474`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** The list's "not seen" verdict and notes placed elsewhere are verified. "A correction is seen only there" is too strong in one direction, and "a correction in another shape is not seen" too strong in the other.

Two problems:
- A correctly shaped correction is seen anywhere in a read file. `Q-466: [2]` far down the range's file printed `skip Q-466: ...x.txt:1 reads keep but ...x.txt:6 reads drop`, and in another answers file `... but ...answers-y.txt:1 reads drop`. A looks-like line anywhere in the window is seen too (row 25).
- On the range's next non-blank line, `* Q-466: [2]` and `Q-466 : [2]` refuse the range (`noted`). Only `Q-0466: [2]` is unseen there (see claim 14).

Precise version: "an exception is seen only after the option or on the next non-blank line; a correction is seen as the entry's own `Q-NNN:` line or a looks-like line anywhere read, and other shapes are not seen unless they sit on that next line, where they refuse the range". The research doc's "For the dev cycle" (`:298`) already states the correction rule correctly.

Provenance: p9 at 18:50:42Z, rc 0.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1262-1281`, `:1587`, `LOGS/p9-corrections.txt`

---

## Claim 31: ans_names: "ID's digits lose their leading zeros (Q-007 is 7) and are compared only when 6 or fewer are left, so no value wraps or reads as octal; a longer one is in no span"; the test claim that `Q-18446744073709551617` "wraps to 1 in shell arithmetic"

**Location:** `scripts/lib/dev-cycle-read.sh:1481-1485`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stripping zeros, the length cap short-circuiting before `10#`, and the wrap value. Does not establish anything for row IDs; span bounds come from awk and are 6 digits or fewer.

- `while [[ "$n" == 0?* ]]; do n="${n#0}"; done; (( ${#n} <= 6 && 10#$n >= ... ))` (`:1490-1491`).
- In bash 5.2.15: `$((10#18446744073709551617)) = 1`, `$((10#0000007)) = 7`, and the capped test returns rc 1 without evaluating.
- With the cap removed, t22 fails on that ID (claim 12).

Provenance: `bash -c` probe at about 18:48Z, exit 0.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1486-1492`, `LOGS/p4-wrap.txt`, `LOGS/p7-nocap.txt`

---

## Claim 32: entry_at: "A file missing there, one that cannot be read or one ANSWER_AWK refuses (a fence, a duplicate heading) holds no entry."

**Location:** `scripts/lib/dev-cycle-read.sh:1493-1495`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers missing and unreadable files (pipefail makes `|| continue` fire) and the refusal outputs `odd`, `unbalanced`, `quoted` and `dup`, none of which matches the `case`. Does not establish that the heading found at K is the same question (rubric C14, acknowledged).

- ANSWER_AWK's END prints `odd ...`, `unbalanced ...`, `quoted ...` or `dup`, or else the result followed by a newline and the heading (`:1222-1226`).
- The `case` accepts only `open$'\n'*|keep$'\n'*|drop$'\n'*|done$'\n'*|unrecognized$'\n'*` (`:1500`).
- In probe p10, a duplicate heading at K gave row 24.

Provenance: p10 at 18:51:08Z, rc 0.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1221-1227`, `:1496-1503`, `LOGS/p10-merge-entry_at.txt`

---

## Claim 33: SKILL step 7: a range "prints the same `OPTION Q-NNN from PATH:LINE` for each (close and land each as above, citing the range's PATH:LINE)"; the limits; "otherwise each open entry it spans, when the file is read for that entry ..., prints a `skip` naming the line and the reason, never `unrecognized`, so a range re-dispatches nothing"; a looks-like line "is a `skip` naming it for each open entry opened on or before the file's last change for which no `Q-NNN:` line of its own is read, one a range answers included"

**Location:** `skills/dev-cycle/SKILL.md:1026-1034`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output form, the close path through `file_cleared` and `fileclosed`, the limits, the never-`unrecognized` claim for open entries, and the looks-like condition (C ≥ O is the same as "D or C on or after O", since C ≥ D). Does not cover undated entries, which `opened on or before` excludes implicitly (they print `open` or row 12).

- The output is `echo "$fr $a from $src"` (`scripts/lib/dev-cycle-read.sh:1603`).
- `file_cleared` rebuilds `"$1: [$n] (from ${raw#"$r from "})"` from check_answer (`scripts/build-loop.sh:3052-3062`).
- `fileclosed` checks only the shape (`index(x, "a" id ": [") == 1 ... "] (from " ... /\)$/`, `scripts/build-loop.sh:2708-2718`).
- The orchestrator test at `test/scripts/build-loop-orchestrator.bats:1268` passes `ok --file-answered Q-001 --file-answered Q-002` for a range citation and refuses a refused range.
- For an open entry, a refused range always returns a skip at `:1576`, so `unrecognized` can come only from a single prose line.

**Evidence:** `scripts/build-loop.sh:2708-2718`, `:3047-3062`, `LOGS/orch-cycle-diff.txt`

---

## Claim 34: 5af9ef61: "Tests: 607 ok, 0 not ok (scripts/run-tests.sh over sixteen files: the eleven of pass 1 plus build-loop-health-prep, convention-migrations, live-verify-trailer-scan, questions-counts and code-fact-check-format)"

**Location:** commit 5af9ef61 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the run log written 2 minutes before the commit. Does not prove that the working tree at that run was exactly 5af9ef61.

The worktree's run log `.bats/.bats/run-logs/2026-12-15 08:29:50 UTC.log` (00:29:50 −0800; the commit is at 00:31:51 −0800) has 607 `passed` lines, 0 `failed`, and 16 distinct files, including the five named. The 08:02:59 UTC log has 521 passed over 11 files, which matches 7339d4d4's "521 ok ... eleven files". I did not re-run the 16 files.

**Evidence:** `/workspace/.worktrees/wt-2026-12-15-answers-file-range-line/.bats/.bats/run-logs/2026-12-15 08:29:50 UTC.log`

---

## Claim 35: 5af9ef61: "The two changed cases fail against the lib as reviewed."

**Location:** commit 5af9ef61 message
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers t21 and t22 from 5af9ef61 run against c2a2d07c's lib. Does not cover other suites.

Both fail: t21 on the row 24 text (`(a line of its own, Q-022: [N], answers it)`), and t22 on the row 25 text (`Q-9 has no line of its own`).

Provenance: command `bats --filter 'check-answer (reads a range line|refuses a range line)' test/scripts/dev-cycle.bats`, cwd `fc-r1/tree-c2a2` (c2a2d07c archive with 5af9ef61's dev-cycle.bats), 2026-12-15T18:49:29Z, exit 1.

**Evidence:** `LOGS/p6-old-lib.txt`

---

## Claim 36: "Size: 337 code lines against main" (5af9ef61), and likewise 256 (553328f2) and 308 (7339d4d4)

**Location:** commit messages 5af9ef61, 553328f2, 7339d4d4
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pr-prep step 1a's numstat command against each commit's merge base with main. Does not cover the 800-line limit.

The command was `git diff --numstat "$BASE"...$h -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{ n += $1 + $2 }'`, run in the worktree at about 18:49Z, exit 0. It gave 553328f2 → 256, 7339d4d4 → 308, 5af9ef61 → 337 and HEAD → 337.

**Evidence:** `workflows/pr-prep.md:91` (the command); the command output above

---

## Claim 37: 5af9ef61: "Row 20 ... It now prints the range line and its reason there. A single line's row 20 text is unchanged."

**Location:** commit 5af9ef61 message
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers row 20 for a range-closed entry (verified by t21) and for a single-line-closed entry. Does not cover answered entries with no REC.

A single-line close keeps the old text unless the cited file also holds a refused range spanning the ID. In p2 (iv), a deleted single line `F:5` printed the unrelated range `F:1`'s reason. "It prints the range line" also names the last refused range in the file, not necessarily the one REC cites (p2 (iii)). Same evidence as claim 24.

Provenance: p2 at 18:47:38Z, rc 0.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1580`, `:1600`, `LOGS/p2-row20.txt`

---

## Claim 38: 5af9ef61's other statements: three row-24 assertions; `Q9` for `Q-9` is now a looks-like line; "Other bullets ("* ", "1. ") are not read for single lines either"; the corrections to the b472f351, 553328f2 and 7339d4d4 bodies; the over-long ID test "fails without ans_names' length cap"

**Location:** commit 5af9ef61 message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each named statement. The "1 line in 1,414" statement is not covered here (claim 8).

- t21 holds the three assertions.
- The regex has `(Q-?)?` and t22 has `'Q-7..Q9: [1]'`.
- `* Q-466: [2]` is not a single line (p9).
- b472f351 and 553328f2 do say "with no other answer" (commits.txt).
- 7339d4d4's "2 more" excludes the range (p5: `range after blank 1`).
- Removing the cap fails t22 (p7).

**Evidence:** `LOGS/p5-corpus.txt`, `LOGS/p7-nocap.txt`, `LOGS/p9-corrections.txt`, `test/scripts/dev-cycle.bats:1173-1301`

---

## Claim 39: c0a21abd: the stamp moves to c2a2d07c and the count line reads "1, 3"; new rows R1, A10–A18, C13–C16; A10 and A17 acknowledged. f9dab9e9: "The branch check reads a Fixed cell that says 'half' as not fixed"

**Location:** commit messages c0a21abd, f9dab9e9
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric header, the row set, and rubric-check's negative-word list. Does not run the branch check.

- The rubric header reads `Commit: c2a2d07c` / `Fact-check runs: 1, 3`.
- `scripts/lib/rubric-check.sh:108` has `my $NEG = qr/\b(unresolved|partly|partially|partial|half|...`.
- f9dab9e9 turns R1's cell into `Fixed (5af9ef61) |`.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md:1-2`, `scripts/lib/rubric-check.sh:108`

---

## Claims Requiring Attention

### Incorrect
- **Claim 8** (`docs/working/research-2026-12-15-answers-file-range-line.md:154`, also `:170`, `:306`, the 5af9ef61 body and rubric A10): "one line names a question ID anywhere but at the start of its own answer line". Four lines in 1,414 do, naming Q-117, Q-155, Q-121, Q-168, Q-182 and Q-165. Correct the figure wherever it appears. Legibility-target: for-author.

### Stale
- **Claim 10** (`docs/working/research-2026-12-15-answers-file-range-line.md:225`): the test-spec cell says row 25 fires on open entries "with no other answer". Since 7339d4d4 it is "no `Q-NNN:` line of its own read", which includes entries a range answers. Legibility-target: for-author.

### Mostly Accurate
- **Claim 3** (`docs/working/research-2026-12-15-answers-file-range-line.md:23`): single-line output changes in one case. A single-line-closed entry's row 20 cause names a refused range that spans it in the same file. Legibility-target: for-author.
- **Claim 13** (`docs/working/research-2026-12-15-answers-file-range-line.md:242`): "(row 13)" should be "(row 13 or 22)". A dated entry's `open` is row 22. Legibility-target: for-author.
- **Claim 14** (`docs/working/research-2026-12-15-answers-file-range-line.md:251`): other-shape corrections on the range's next non-blank line refuse the range (`noted`). Only `Q-0466: [2]` leaves the range's option standing there. Legibility-target: for-author.
- **Claim 24** (`scripts/lib/dev-cycle-read.sh:1404`, `:1377-1378`, research `:70`): row 20's range cause names the last refused range spanning the ID in the cited file. That can be a range other than the one REC cites, or a range shown when the cited single line was simply deleted. The text should say so, or `cw` should be limited to the cited line. Legibility-target: for-author.
- **Claim 28** (`scripts/lib/dev-cycle-read.sh:1458-1460`): "(the range's row is met first)" holds only when the other file sorts after the range's file. Row 24 returns whenever the range row is reached. Legibility-target: for-author.
- **Claim 30** (`scripts/lib/dev-cycle-read.sh:1467-1474`): "a correction is seen only there" is wrong in both directions. A `Q-NNN:` correction is seen anywhere read, as a row 17 skip, and other-shape corrections on the next non-blank line refuse the range. Legibility-target: for-author.
- **Claim 37** (commit 5af9ef61): "A single line's row 20 text is unchanged" has the same exception as claims 3 and 24. The commit cannot be edited, so record it as Acknowledged, as rubric A17 does. Legibility-target: for-author.

### Unverifiable
- None. Verified claims are tagged Legibility-target: for-orchestrator-synthesis.

---

## Goal-Alignment Note

**Success criterion (verbatim):** "a code-fact-check report saved at the path your per-agent part names, in the code-fact-check skill's format, every claim carrying a verdict, a Verification mode, a Scope line and a Legibility-target, ending with a Goal-Alignment Note."

**Answered:** All 15 items in the brief are checked; 39 claims are verdicted.
- Items 1–4 (contract table rows, the placement sentence, the row 24 remedy, row 20's cause, row 25 and SKILL step 7): claims 22–28 and 33.
- Item 5 (ANSWERS_FILE_AWK's RESULT, `noted`, fences and CR): claims 18–19.
- Items 6–8 (`ans_names`, `entry_at`, `answers_index`): claims 31, 32 and 20.
- Item 9 (the dev-cycle.sh header): claim 17.
- Item 10 (SKILL step 7, with `file_cleared`/`fileclosed`): claim 33.
- Item 11 (the "Why" known limits): claims 28–30.
- Item 12 (single-line output unchanged): claim 3, with the suites run, 18 of 18 and 17 of 17 ok.
- Item 13 (the research doc): claims 2–16.
- Item 14 (commit messages): claims 34–39.
- Item 15 (rubric Fixed cells): claim 1.

Every claim carries Legibility-target: Incorrect, Stale and Mostly Accurate go to for-author, and Verified goes to for-orchestrator-synthesis. No reading of an answer was found wrong. Every new finding is text, a count, or a cause message. All of them fail closed.

**Out of scope:**
- Code quality and design choices.
- Re-litigating acknowledged rubric items. I found no acknowledged item's reasoning wrong, except that A10's "1 line in 1,414" premise is a miscount (claim 8). The direction of the S1 judgment may well survive 4 lines in 1,414; that is for the author to weigh.
- I did not re-run the full 16-file suite or `confine-tests.sh`.

**Escalate:**
- Claim 24 (row 20's cause can name the wrong range line, or a range when a single line was deleted). This is the brief's own question 3, so the orchestrator should decide whether it is a must-address text fix in this final pass.
- Claim 8 (a wrong corpus count used as a design premise, repeated in the rubric).

**Questions I would have asked:** Should "the cited line" in row 20's range cause mean the line REC cites (the narrower fix), or any refused range in that file (what the code does now)?

**Decisions I made:**
- I counted "names a question ID" as any `Q-` followed by digits outside the start of its own answer line, and excluded the range line itself.
- I treated the bats run log next to commit 5af9ef61 as the evidence for "607 ok" rather than re-running all 16 files.
- Executed probes were captured in my scratch directory, not under `docs/reviews/execution-logs/`, because writing to the repository is forbidden. For the same reason I appended nothing to `hallucination-patterns.md`; no claim qualified anyway.
