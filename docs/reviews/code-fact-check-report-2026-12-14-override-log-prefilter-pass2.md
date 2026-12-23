Commit: 437f11fe

# Code Fact-Check Report

**Repository:** /workspace (worktree `/workspace/.worktrees/wt-2026-12-14-override-log-prefilter`)
**Scope:** loop pass 2, `7f10210e..437f11fe` (feat/override-log-prefilter): `scripts/override-log-prefilter.py`, `skills/code-review/SKILL.md` Step 3.5, `test/scripts/override-log-prefilter.bats`, `docs/working/research-2026-12-14-override-log-prefilter.md`, `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md`, and commit message 437f11fe. Earlier commits are context only (pass 1 report `docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-pass1.md`).
**Checked:** 2026-12-14
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 24
**Summary:** 15 verified, 4 mostly accurate, 0 stale, 5 incorrect, 0 unverifiable

Execution provenance (shared by every `executed` claim below): cwd
`/workspace/.worktrees/wt-2026-12-14-override-log-prefilter` unless noted; runs between
2026-12-15T00:17:44Z and 00:23:02Z UTC (2026-12-14 local), git 2.39.5. Captured output is under
`/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-override-log-prefilter/fc2/` (called
`FC2/` below; the brief kept scratch out of the worktree). `FC2/probe.sh` and the inline probes
built throwaway repos under `FC2/w1`..`FC2/w3` with `GIT_CONFIG_GLOBAL=/dev/null
GIT_CONFIG_NOSYSTEM=1`; those repos were deleted afterwards. `FC2/oldtree/` holds the HEAD bats
file run against the 7f10210e script. Every probe ran under `timeout`; none is still running.
`git config --get diff.noprefix` and `diff.mnemonicPrefix` are unset in this environment.

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). Claim 13 (a row
count, "202 rows tagged `path`", that the named run does not produce) resembles the
miscounted-tally entries (`"All 85 tests"`, `"mode1-equiv 33"`, `"2481 ok"`); it is the same
number pass 1 flagged (pass-1 claim 13a), re-attributed rather than corrected.

---

## Claim 1: R1 and R2 "Fixed"; R2's "new bats case ... fails on 7f10210e and passes after"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:14-15`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that changed paths now come from `--name-only` (binary, rename, mode-only, non-ASCII all counted), that the new case fails on 7f10210e's script and passes on HEAD's, and that the header, SKILL.md and research doc now name the PR-ref-only gap; does not establish that the switch added no new fail-open (it did, under `diff.noprefix`: Claim 20) or the "408" count (Claim 6).
**Legibility-target:** for-author

The fix reads paths from the name list:

```python
# scripts/override-log-prefilter.py:194-197
        # --no-renames: a renamed file is its old and its new path.
        names = git(["diff", "--name-only", "-z", "--no-renames", args.rng, "--"], top)
        paths = set(names.split("\0")) - {""}
        diff = git(["diff", "--no-color", "--no-ext-diff", "--no-renames", args.rng, "--"], top)
```
(excerpt ends :197; enclosing `main()` continues to :224 — read)

`bats test/scripts/override-log-prefilter.bats` at HEAD: `ok 4 binary files and both sides of a
rename count as changed paths` (exit 0, `FC2/bats.txt`). The same file run against
`git show 7f10210e:scripts/override-log-prefilter.py` (`cd FC2/oldtree && bats
test/scripts/override-log-prefilter.bats`, exit 1, `FC2/bats-old.txt`): `not ok 4 binary files
and both sides of a rename count as changed paths`. The header (`scripts/override-log-prefilter.py:24-26`),
SKILL.md :173 and the research doc :58 and :99-107 all name the PR-ref-only rows.

**Evidence:** `scripts/override-log-prefilter.py:194-206`, `FC2/bats.txt`, `FC2/bats-old.txt`

---

## Claim 2: A1 and A3 "Fixed"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:23`, `:25`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the texts A1 and A3 say were corrected are now accurate; does not establish anything about rows not named in A1/A3.
**Legibility-target:** for-author

A3 lists the "`scripts/build-loop.sh`: 202 rows" count among the corrected research counts. The
correction reattributes 202 to "the c62c12bc diff ... 202 rows tagged `path`", and the stated
run tags 259 rows `path` (Claim 13); the "three rows" fix now reads "408 more", which counts the
three twice (Claim 6). A1's fix replaced "a function the diff defines or edits" with "named by a
hunk header (git's nearest definition above ...)", and git's hunk header for a method edited
inside a class names the class, not the method (Claim 9). So A3 and the mechanism part of A1 are
not fixed.

**Evidence:** Claims 6, 9, 13 below; `FC2/c62.txt`, `FC2/logstats.txt`, `FC2/probe3.txt`

---

## Claim 3: A4, C1, C2, C3, C5 "Fixed"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:26`, `:35-37`, `:39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each named text now matches the code or data (bats case name, 326/162,531 row, eight Ideas, record-dir wording, exit codes, bats header and `refuses()` comment); does not establish C4/C6, which are Won't-Fix/Open.
**Legibility-target:** for-author

Each is verified in its own claim: A4 by Claims 7 and 12, C1 by Claim 4, C2 by Claim 8, C3 by
Claim 19, C5 by Claim 22 and the `refuses()` comment at `test/scripts/override-log-prefilter.bats:125-126`
(`# Each refusal exits 2 with nothing on stdout and a stderr line naming the gap:`), which no
longer claims "one" line and matches the `*"override-log-prefilter: "*"$want"*` glob at :133.

**Evidence:** `test/scripts/override-log-prefilter.bats:125-134`; Claims 4, 7, 8, 12, 19, 22

---

## Claim 4: "eight token-saving Ideas filed 2026-12-09 (lines 142-149; the roadmap's intro line says seven)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count, line span and intro wording at HEAD (the roadmap is unchanged on the branch); does not establish the overlap judgments that follow.
**Legibility-target:** for-author

`docs/roadmap.md:140` reads `Seven token-saving Ideas, filed 2026-12-09 at the owner's request.`
and lines 142-149 each open a `(owner, 2026-12-09, token brainstorm)` bullet, eight in all
(":142 Check whether the fix discipline cut review passes" through ":149 Spike: fresh or bounded
context for each `/loop /dev-cycle` iteration").

**Evidence:** `docs/roadmap.md:140-149`

---

## Claim 5: "16 rows have more than six cells because a cell holds a `|` (11 escaped, 5 bare) ... Three rows hold no path-like token at all"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:21`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 16/11/5 split (disjoint) and the 3 no-token rows in today's log under the script's own `PATH_RE`; does not establish the "408 more" clause in the same sentence (Claim 6).
**Legibility-target:** for-author

`python3 FC2/logstats.py docs/reviews/override-log.md` (exit 0, `FC2/logstats.txt`):
`rows with >7 pipes: 16 with escaped: 11 with extra bare: 5`, `nopath 3`; a disjointness check
gave `16 esc-only 11 bare-only 5 both 0`.

**Evidence:** `FC2/logstats.txt`, `scripts/override-log-prefilter.py:47-48`, `:169-170`

---

## Claim 6: "408 more name no path outside their PR ref" / "A row whose only path is its PR ref (408 of 1052 ...)" / "(408 rows, 159 KB)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:21`, `:58`, `:101`, `:106`; `scripts/override-log-prefilter.py:24-25`; also commit 437f11fe's message and rubric R1 (`docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:14`)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and byte size of rows whose only path-like tokens are in the PR-ref cell, in today's log under the script's `PATH_RE`; does not establish which of them a given diff reaches.
**Legibility-target:** for-author

Rows with path tokens, all of them inside cell 2, number 405 (157,830 bytes). 408 (158,890
bytes, the "159 KB") is that set plus the 3 no-token rows, which `nopath` already prints
(`FC2/logstats.txt`: `only-PR-ref 405 bytes 157830`, `no path outside PR ref incl. none: 408 bytes
158890`; pass 1 also measured 405). So "408 more" (:21) double-counts the three, "only path is its PR
ref (408 ...)" (script :25) includes three rows with no path, and option [2]'s "about 159 KB more
per run" (:106) is about 157.8 KB more. The conclusion (about a third of the log, 33.6%) holds.
Precise version: 405 rows, about 158 KB.

**Evidence:** `FC2/logstats.py`, `FC2/logstats.txt`

---

## Claim 7: bats case "golden: each rule keeps its row and drops the rest; the log is unchanged"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the case exists under that name and hash-checks the log before and after; does not establish that no other code path writes the log (none opens it for writing: `open(log_path, encoding="utf-8")` at :130 is read mode).
**Legibility-target:** for-author

`test/scripts/override-log-prefilter.bats:69` is `@test "golden: each rule keeps its row and
drops the rest; the log is unchanged" {`, with `before=$(git hash-object ...)` at :71 and
`[ "$(git hash-object docs/reviews/override-log.md)" = "$before" ]` at :74.

**Evidence:** `test/scripts/override-log-prefilter.bats:69-94`, `scripts/override-log-prefilter.py:130`

---

## Claim 8: `subsystem` "other than directly in docs/working/, its briefs/ or docs/reviews/" (deeper folders still count)

**Location:** `scripts/override-log-prefilter.py:16-17`; `docs/working/research-2026-12-14-override-log-prefilter.md:54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the exclusion set and that it applies to the changed file's directory exactly; does not establish anything about rows whose token is a bare name (no `/`), which `subsystem` never tags.
**Legibility-target:** for-author

```python
# scripts/override-log-prefilter.py:42
RECORD_DIRS = {"docs/working", "docs/working/briefs", "docs/reviews"}
# :206
        dirs = {os.path.dirname(p) for p in paths} - RECORD_DIRS - {""}
# :159 (in row_tags, :152-171 read)
    elif any("/" in t.rstrip("/") and os.path.dirname(t) in dirs for t in tokens):
```

Set difference on exact dirnames: `docs/working/briefs/closed` survives, as the doc says.

**Evidence:** `scripts/override-log-prefilter.py:42`, `:152-171`, `:206`

---

## Claim 9: `ident` "names a function defined on a changed line or named by a hunk header (git's nearest definition above, maybe the previous one)"

**Location:** `scripts/override-log-prefilter.py:19-21`; `docs/working/research-2026-12-14-override-log-prefilter.md:56`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hunk-header mechanism for files with no diff driver (this repo's `.gitattributes` sets none); does not challenge the "defined on a changed line" and snake_case parts, which hold.
**Legibility-target:** for-author

The script takes whatever git puts after `@@ ... @@`:

```python
# scripts/override-log-prefilter.py:95-97 (in diff_facts, :79-107 read)
        m = HUNK_RE.match(line)
        if m:
            text = m.group(1)
```

`git check-attr diff -- scripts/override-log-prefilter.py` gives `diff: unspecified`, so git uses
its default heuristic: the nearest line above that starts with a letter, `_` or `$`, not the
nearest definition. In a probe (`FC2/probe3.txt`, exit 0), an edit inside method `load_items`
of `class Holder:` produced `@@ -6,7 +6,7 @@ class Holder:`, and an edit lower down produced
`@@ -14,4 +14,4 @@ x = 1`. A log row naming `load_items` was dropped (`0 of 2 rows`). An
indented method is never the hunk header, and an assignment can be. "Maybe the previous one"
covers top-level functions only. Precise version: "named by git's hunk header (the nearest
unindented line above; for a method, its class)".

**Evidence:** `scripts/override-log-prefilter.py:60`, `:79-107`; `.gitattributes`; `FC2/probe3.txt`

---

## Claim 10: PR-ref-only rows "are reached by `branch`, `commit` or `ident`, and otherwise only a full read would show them"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:58`, `:101`; `scripts/override-log-prefilter.py:25-26`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which rules can tag a row whose only path tokens are in the PR-ref cell; does not establish recall for those rows.
**Legibility-target:** for-author

The PR-ref token is a path token like any other (`tokens = clean_paths(PATH_RE.findall(row))`,
`:155`), so `mention` tags such a row when a changed line names its branch, and `path`/`subsystem`
can tag it if the branch's first segment is a changed directory. On this branch at 7f10210e, 15 of
the 405 rows were printed by `mention` and 1 by `ident` (`FC2/reach.txt`: `Counter({'mention': 15,
'ident': 1})`), because the research doc names those branches. The gap only adds rows, so the
conclusion holds. Precise version: "by `branch`, `commit`, `ident`, or `mention` when a changed
line names the branch".

**Evidence:** `scripts/override-log-prefilter.py:152-171`, `FC2/reach.py`, `FC2/reach.txt`, `FC2/b7f.txt`

---

## Claim 11: the three measured merges (184/96,032, 108/52,866, 262/133,965), and commit 437f11fe's "same selection on the three measured merges"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:73-75`; commit 437f11fe message
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte-identical output from HEAD's and 7f10210e's scripts for the three ranges with today's log and each merged branch as `--branch`; does not establish the recall check's 14 reviews.
**Legibility-target:** for-author

`python3 <script> --range M^1...M^2 --log docs/reviews/override-log.md --branch <merged branch>`
for both scripts (exit 0, `FC2/measure2.txt`): `184 of 1052 rows ... 96032 bytes`, `108 ... 52866`,
`262 ... 133965`. With `--branch x`, outputs from the two scripts are identical too (`HEAD==7f
identical`, `FC2/measure.txt`). The 7c60c192 byte count depends on `--branch`: any other branch
gives 133,797 (24 extra `,branch` tags). The table does not say which branch was passed.

**Evidence:** `FC2/measure.txt`, `FC2/measure2.txt`

---

## Claim 12: "this branch at 7f10210e (5 paths; this doc's own path mentions drive most rows) | 326 | 162,531 | 34.6%"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:76`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts at 7f10210e with either script and today's log, and the attribution to the research doc's mentions; does not establish HEAD's figure (344 rows, 170,098 bytes, 7 paths).
**Legibility-target:** for-author

`--range ec0556357c5f...7f10210e --branch feat/override-log-prefilter` printed `326 of 1052 rows
(log 469397 bytes, rows below 162531 bytes); ... 5 changed paths` (`FC2/measure.txt`); 162531 /
469397 = 34.6%. The research doc's changed lines alone reach 219 rows by `mention`, of 224 `mention`
rows (`FC2/c62-breakdown.txt`, the `mentions.py` part).

**Evidence:** `FC2/measure.txt`, `FC2/b7f.txt`, `FC2/c62-breakdown.txt`

---

## Claim 13: "the c62c12bc diff to `scripts/build-loop.sh`, `scripts/dev-cycle.sh` and their library: 202 rows tagged `path`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:78`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the run named in the brief (and with today's log, and with the b94b69ca and 7f10210e scripts); does not establish the median/mean figures in the same paragraph.
**Legibility-target:** for-author

`python3 scripts/override-log-prefilter.py --range c62c12bc^1...c62c12bc^2 --branch
fix/cycle-readers-answers-review-fix-loop --log FC2/log-c62.md` (log from `c62c12bc^2`), exit 0,
`FC2/c62.txt`: `457 of 1005 rows`, and 259 rows carry the `path` tag (146 `path`, 89
`path,mention`, 16 `path,ident`, 8 `path,mention,ident`). With today's log it is 260; the b94b69ca
and 7f10210e scripts also give 259. Rows that the path rule ties to the three named scripts alone
number 182. The diff has 11 paths, not three (`scripts/d6.sh`, `skills/dev-cycle/SKILL.md`, three
bats files and three records too). No reading gives 202.

**Evidence:** `FC2/c62.txt`, `FC2/c62-today.txt`, `FC2/c62-breakdown.txt`

---

## Claim 14: "Failure-pattern skip: pass 1's two fixes (...) are FP-070/FP-120 again: input the filter did not read reported as no match."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:93`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the fit of each fix to FP-070/FP-120 as `docs/failure-patterns.md` records them; does not judge whether a new pattern entry is warranted.
**Legibility-target:** for-author

`docs/failure-patterns.md:212` `FP-070 ... symptom:gate-failed-open-missing-sentinel-recorded-skip
cause:fail-open` and `:262` `FP-120 ... symptom:empty-observation-judged-ok ... cause:fail-open`.
The R2 fix fits ("input the filter did not read": the patch parse never saw binary/renamed
names). The R1 fix does not: the filter read those rows and dropped them by a rule narrower than
its documentation, which is a doc/behavior mismatch, not unread input (paraphrased — no quote
available because the contrast is between two commits' behavior, shown in Claims 1 and 18).

**Evidence:** `docs/failure-patterns.md:212`, `:262`; `scripts/override-log-prefilter.py:169-170`

---

## Claim 15: "408 of today's 1,052 rows are like that (mostly fact-check rows about old commit messages)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:101`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the "mostly fact-check rows about old commit messages" characterization by keyword count over the 405 rows; does not classify rows by hand. The count is Claim 6.
**Legibility-target:** for-author

`python3 FC2/kind.py docs/reviews/override-log.md` (exit 0, `FC2/kind.txt`): of 405 rows, 143
contain "fact-check" and 88 contain "message" (broad regex), 59 are `Accepted-immutable`; the most
common original verdicts are `🟢 Consider (Informational` 110, `🟢 Consider` 73, `🟢 Consider (Low)`
43, `🟢 Consider (Minor)` 38. Even the broad counts are well under half. The characterization
makes the gap look narrower than it is: most of these rows are ordinary Consider-tier findings.

**Evidence:** `FC2/kind.py`, `FC2/kind.txt`

---

## Claim 16: "29 of 30 cited rows printed, none of the 29 by `nopath`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:101`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers "none by `nopath`": no December rubric cites any of the three no-token rows; does not re-run the 29-of-30 figure, whose cases list is not committed (rubric C6, Open).
**Legibility-target:** for-author

The three `nopath` rows are log lines 126 (`c56be81`), 131 (`skill-fixtures`, `generate_one`)
and 149 (`01c40eb`). `grep -l "c56be81\|skill-fixtures\|01c40eb\|generate_one"
docs/reviews/code-review-rubric-2026-12-*.md` matched none of the 42 December rubrics. So no
cited row can have been printed by `nopath` alone.

**Evidence:** `docs/reviews/override-log.md:126`, `:131`, `:149`; `docs/reviews/code-review-rubric-2026-12-*.md`

---

## Claim 17: changed paths "come from --name-only, which also lists binary, mode-only and quoted names"; "renames as both names"; `.strip('"')  # git quotes unusual names`

**Location:** `scripts/override-log-prefilter.py:14`, `:80-82`, `:90`, `:194`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers binary, pure rename, mode-only, non-ASCII and space-containing names in the path set, and prose/review tracking on quoted and tab-suffixed `+++` lines; does not establish that a row can name a space-containing path (PATH_RE stops at the space, so such a row gets at most `subsystem`), or behavior under `diff.noprefix` (Claim 20).
**Legibility-target:** for-author

```python
# scripts/override-log-prefilter.py:89-94 (in diff_facts, :79-107 read)
        if line.startswith(("--- ", "+++ ")):
            name = line[4:].strip().strip('"')  # git quotes unusual names
            if name != "/dev/null" and name[:2] in ("a/", "b/"):
                prose = name.endswith(PROSE_EXT)
                review_record = name[2:].startswith(REVIEW_DIR)
            continue
```

`FC2/probe.sh` (exit 0, `FC2/probe1.txt`): HEAD counted `5 changed paths` (7f10210e: 3); the
mode-only `scripts/mode.sh` and non-ASCII `lib/café.py` rows were tagged `path` (7f10210e:
`subsystem`). `git diff` printed `+++ "b/lib/caf\303\251.py"` and `+++ b/lib/with space.py^I`;
`.strip()` then `.strip('"')` leaves `b/...` in both, and `spaced_fn`, defined in the
space-named `.py` file, was tagged `ident`, so prose tracking worked. `-z` output is unquoted
(`od -c` showed raw bytes). Binary and rename: bats case 4 (Claim 1).

**Evidence:** `scripts/override-log-prefilter.py:79-107`, `:194-197`; `FC2/probe.sh`, `FC2/probe1.txt`, `FC2/bats.txt`

---

## Claim 18: `nopath` "holds no path-like token at all"

**Location:** `scripts/override-log-prefilter.py:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the condition as coded; the count and reach of the rows it excludes are Claims 6 and 10.
**Legibility-target:** for-author

```python
# scripts/override-log-prefilter.py:155, :169-170 (row_tags :152-171 read)
    tokens = clean_paths(PATH_RE.findall(row))
    if not tokens:
        tags.append("nopath")
```

**Evidence:** `scripts/override-log-prefilter.py:152-171`

---

## Claim 19: "Exit 2 (bad arguments, git failed, an empty diff, an unreadable log, an undated table line) ... --help exits 0; an unexpected error exits 1."

**Location:** `scripts/override-log-prefilter.py:28-31`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed exit path; does not establish that every input the script misreads reaches one of them (Claim 20).
**Legibility-target:** for-author

```python
# scripts/override-log-prefilter.py:179-186
    try:
        args = ap.parse_args(argv)
    except SystemExit as exc:
        if exc.code == 0:  # --help
            return 0
        print("override-log-prefilter: bad arguments; read the log in full",
              file=sys.stderr)
        return 2
```
(excerpt ends :186; enclosing `main()` continues to :224 — read)

Bats cases 5 and 6 pass at HEAD (`FC2/bats.txt`). `--help` exited 0 (probe in `FC2/w2`, output
discarded, shell printed `help exit 0`). With `read_rows` patched to raise `RuntimeError`, `main`
exited 1 with a traceback (`FC2/exit1.txt`), since only `PrefilterError` is caught (:208).

**Evidence:** `scripts/override-log-prefilter.py:174-224`, `FC2/bats.txt`, `FC2/exit1.txt`

---

## Claim 20: "a stderr line names the gap and the caller reads the log in full; unread input is never \"no rows\" (FP-070, FP-120)"

**Location:** `scripts/override-log-prefilter.py:30-31`
**Type:** Invariant / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers two inputs the script misreads and still exits 0 with rows dropped: a `diff.noprefix` git config, and a single-revision `--range`; does not establish that either occurs here (neither config is set; SKILL.md passes two- or three-dot ranges).
**Legibility-target:** for-author

(a) With `diff.noprefix=true`, `git diff` prints `+++ lib/code.py` with no `b/`, so the check at
:91 (`name[:2] in ("a/", "b/")`) never fires, `prose` stays `True` from :87 for every file, and
`idents` stays empty (:104-106). Since 437f11fe the path set comes from `--name-only`, which is
unaffected, so `if not paths:` (:203) no longer catches it. Probe (`FC2/probe2.txt`): the default
run printed `L10 ident | ... \`new_thing_x\` moved from \`far/x.py\``. With `git config
diff.noprefix true` the same run printed `5 of 7 rows`, without L10, exit 0. The 7f10210e script
exited 2 on that config (`git diff main...HEAD names no changed file; read the log in full`). The
fix turned a fail-closed case into a fail-open one. `diff.srcPrefix`/`dstPrefix` (newer git) would
act the same way; not runnable on git 2.39.5. Passing `--src-prefix=a/ --dst-prefix=b/` to the
content diff would pin the prefixes.

(b) `--range HEAD~1` passes: `git diff HEAD~1` compares that commit with the working tree, and
`git rev-list HEAD~1` lists HEAD~1 and its ancestors, not HEAD. A row naming HEAD's commit
(`L11 commit` under `HEAD~1..HEAD`) was dropped with exit 0 (`FC2/probe2.txt`, "NEW HEAD~1"). The
usage line (:11) documents only `main...HEAD` and `<stamp>..HEAD`, so this is misuse outside the
documented shape, but the script does not refuse it.

A submodule change was read correctly (`vendor/sub` row tagged `path`, exit 0, probe in `FC2/w2`).

**Evidence:** `scripts/override-log-prefilter.py:79-107`, `:194-206`; `FC2/probe2.txt`, `FC2/probe1.txt`

---

## Claim 21: SKILL.md Step 3.5: it prints "each row its mechanical rules tie to the diff (a changed file or its directory, a path or a function name on a changed line, this branch, one of its commits, or no path-like text at all) ... the rows they cannot reach (a row whose only path is its PR ref, unless it names this branch, a commit or a changed function)"

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paragraph's rule list and gap list against `row_tags` and `diff_facts`; does not establish the fallback wording, which matches the exit codes (Claim 19).
**Legibility-target:** for-author

Each rule is covered, but loosely: `ident` also takes names from hunk headers, which are not
changed lines, and any snake_case or SCREAMING_CASE word on a changed code line, which need not
be a function name (`NAME_RES[3]`, `:55`). `path` also matches trailing parts and enclosing
directories (`names_any`, :122-125). The gap list says "a changed function" where the script's
`ident` reach is wider, and it leaves out `mention` (Claim 10). It also inherits the hunk-header
caveat (Claim 9). Each difference only adds rows, except the method case in Claim 9.

**Evidence:** `skills/code-review/SKILL.md:173`, `scripts/override-log-prefilter.py:51-56`, `:122-125`, `:152-171`

---

## Claim 22: bats header "Nothing networked runs."

**Location:** `test/scripts/override-log-prefilter.bats:5`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the commands the suite invokes (python3, git on a local temp repo, sed, printf, wc, cat, cp); does not establish the hermeticity lint's verdict on the file.
**Legibility-target:** for-author

The suite calls `git init -q -b main "$R"`, `git -C "$R" commit`, `python3 "$PF" ...`, `sed -i`,
`wc -c` and `cp` (`:23-36`, `:66`, `:72-76`, `:97`); none of `claude`, `curl`, `gh`, `wget`
appears, and the script's only subprocess is `git` (`scripts/override-log-prefilter.py:69`).

**Evidence:** `test/scripts/override-log-prefilter.bats:13-157`, `scripts/override-log-prefilter.py:67-76`

---

## Claim 23: the suite passes at HEAD

**Location:** `test/scripts/override-log-prefilter.bats:1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six cases at 437f11fe on this host; does not establish coverage of Claim 20's inputs, which no case exercises.
**Legibility-target:** for-author

`timeout 300 bats test/scripts/override-log-prefilter.bats` at 2026-12-15T00:17:44Z, exit 0:
`1..6`, `ok 1` through `ok 6`.

**Evidence:** `FC2/bats.txt`

---

## Claim 24: commit 437f11fe: "with a bats case that fails on the old code"

**Location:** commit 437f11fe message (`git log -1 437f11fe`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that case 4 fails on 7f10210e's script; does not establish that it shows R2's described failure ("dropped with exit 0"): on that diff the old script found no `+++` paths and exited 2, and the case does not check `$status`.
**Legibility-target:** for-author

`FC2/bats-old.txt`: `not ok 4 binary files and both sides of a rename count as changed paths`,
failing at `test/scripts/override-log-prefilter.bats:122`. The exit-0 drop R2 describes needs a
binary or renamed file next to a text change; `FC2/probe1.txt` shows the old script reading such
a diff as `3 changed paths` and exiting 0.

**Evidence:** `FC2/bats-old.txt`, `FC2/probe1.txt`, `test/scripts/override-log-prefilter.bats:115-123`

---

## Claims Requiring Attention

### Incorrect
- **Claim 2** (`docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:23`, `:25`): A1 and A3 are marked Fixed. The corrected texts are still wrong (the 202 count, "408 more", and the hunk-header mechanism).
- **Claim 9** (`scripts/override-log-prefilter.py:19-21`; research :56): the hunk header is git's default funcname line (the nearest unindented line, so the class for a method, or an assignment), not "the nearest definition". A row naming an edited method is dropped.
- **Claim 13** (`docs/working/research-2026-12-14-override-log-prefilter.md:78`): the stated c62c12bc run tags 259 rows `path` (260 with today's log), and the diff has 11 paths. Replace 202.
- **Claim 15** (research :101): the 405 PR-ref-only rows are not "mostly fact-check rows about old commit messages" (143 mention fact-check, 88 "message"; most are Consider-tier findings).
- **Claim 20** (`scripts/override-log-prefilter.py:30-31`): with `diff.noprefix=true`, `ident` goes silently empty and rows drop with exit 0. 7f10210e failed closed on that config, so the `--name-only` change introduced this. A single-revision `--range` such as `HEAD~1` also exits 0 with the wrong commits.

### Stale
- None.

### Mostly Accurate
- **Claim 6** (research :21, :58, :101, :106; script :25; commit message; rubric R1): 405 rows (about 158 KB) have paths only in the PR ref. 408 also counts the 3 no-token rows `nopath` already prints.
- **Claim 10** (research :58, :101; script :25-26): `mention` also reaches PR-ref-only rows when a changed line names the branch (15 rows on this branch). This only adds rows.
- **Claim 14** (research :93): the R2 fix fits FP-070/FP-120. The R1 fix is a rule narrower than its documentation, not unread input.
- **Claim 21** (`skills/code-review/SKILL.md:173`): `ident` is wider than "a function name on a changed line". The gap list leaves out `mention`, and the paragraph inherits Claim 9's hunk-header issue.

### Unverifiable
- None. The 29-of-30 recall figure was not re-run because its cases list is not committed (rubric C6, still Open).

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-pass2.md in that worktree, structured per the code-fact-check skill, with `**Replication:** k=1 (loop pass, decision 031)` in the header and `Commit: 437f11fe` as its first line.
- Answered: yes. All six areas in the brief were checked: header rules and the `--name-only` change (Claims 6, 8-10, 17-19), unread input (20), SKILL.md (21), research numbers (4-6, 11-16), rubric and commit (1-3, 24), bats (23).
- Out of scope: whether to print the PR-ref-only rows (the research doc's open question; an owner/author judgment), and code quality.
- Escalate: Claim 20(a) is a behavioral regression introduced by this pass's fix: a config the old code refused (exit 2) now exits 0 with `ident` rows missing. The orchestrator should route it as a finding, not a doc fix. Claim 9's method case also drops rows with exit 0, but that is documentation of pre-existing behavior.
- Decisions I made: I counted "only path is its PR ref" as "has path tokens, all inside cell 2" (405), the reading pass 1 used. I ran the three merges with each merged branch as `--branch`, because only that reproduces 133,965. I did not append to `docs/reviews/hallucination-patterns.md` because the brief said to write only this report. Claim 13 is a candidate for the miscounted-tally pattern there.
