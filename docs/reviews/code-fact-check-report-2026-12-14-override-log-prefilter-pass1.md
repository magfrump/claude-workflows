Commit: 7f10210e

# Code Fact-Check Report

**Repository:** /workspace (worktree `/workspace/.worktrees/wt-2026-12-14-override-log-prefilter`)
**Scope:** branch diff `ec055635...7f10210e` (feat/override-log-prefilter): `scripts/override-log-prefilter.py`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `test/scripts/override-log-prefilter.bats`, `docs/working/research-2026-12-14-override-log-prefilter.md`, the three commit messages, and the unchanged `skills/code-review/references/override-log.md` as it bears on Step 3.5
**Checked:** 2026-12-14
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 45
**Summary:** 26 verified, 6 mostly accurate, 2 stale, 9 incorrect, 2 unverifiable

Execution provenance (shared by every `executed` claim below): cwd
`/workspace/.worktrees/wt-2026-12-14-override-log-prefilter` unless noted; runs between
2026-12-15T00:06:01Z and 00:10Z UTC (2026-12-14 local). Captured output lives under
`/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-override-log-prefilter/fc1/`
(called `FC1/` below; the brief kept scratch files out of the worktree). Probe scripts
`FC1/probe.sh`, `FC1/probe2.sh` and `FC1/probe3.sh` build throwaway git repos under `FC1/` and
delete them afterwards. All probes ran under `timeout` and none is still running.

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 8 patterns). Claim 5
(a bats case cited by a name that no longer exists) looks like the "`build-loop.sh
--check-answer` claimed" pattern, but it is a rename, not a fabrication. Claim 13a (a row count,
"202 rows name it", that the log does not support) looks like the miscounted-tally patterns
(`"All 85 tests"`, `"mode1-equiv 33"`, `"2481 ok"`).

---

## Claim 1: "the log is 469,397 bytes, 1,052 rows, read whole at `skills/code-review/SKILL.md:173`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:3`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the byte size, the dated-row count and the base-commit line number. It does not establish the token estimate (bytes/4).
**Legibility-target:** for-orchestrator-synthesis

`wc -c docs/reviews/override-log.md` printed `469397`. Every prefilter run's summary says
`of 1052 rows (log 469397 bytes`. `git show ec055635:skills/code-review/SKILL.md` line 173 reads
`Read \`docs/reviews/override-log.md\` in full **before** rendering any findings.`

**Evidence:** `FC1/meas-29eb7c4b.txt` (line 1), `FC1/rowcounts.txt`; command `wc -c docs/reviews/override-log.md`, exit 0

---

## Claim 2: "`docs/roadmap.md` ... holds this item itself (line 54 ...) and seven token-saving Ideas filed 2026-12-09 (lines 140-149)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:8`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line numbers and the count of Ideas at HEAD's roadmap. It does not establish the overlap judgments in the bullets at :10-12.
**Legibility-target:** for-author

Line 54 is `- **Agent: pre-filter the override log instead of reading it whole** (filed 2026-12-14, triage A6)`.
Line 140 opens `Seven token-saving Ideas, filed 2026-12-09`. The Idea bullets themselves are lines 142-149,
and there are **eight** of them: fix discipline, gate the core critics, docs-only panel, split
dev-cycle, brainstorm only when Next is short, trim the global instructions, shorten build briefs,
and the `/loop` fresh-context spike. The research doc's own bullets at :10-12 list all eight. The
"seven" comes from the roadmap's line 140. Precise version: "eight token-saving Ideas (lines 142-149;
the roadmap's intro at line 140 says seven)".

**Evidence:** `docs/roadmap.md:54`, `docs/roadmap.md:140`, `docs/roadmap.md:142-149`

---

## Claim 3: "`skills/code-review/SKILL.md` Step 3.5 (was line 173) ... Line 73 and the Important Reminders bullet restate 'read on every run'"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the base-commit lines 73, 173 and the Reminders bullet (base :1330). It does not establish the paraphrase of the three match rules beyond their names.
**Legibility-target:** for-orchestrator-synthesis

At ec055635, line 73 is `Read \`docs/reviews/override-log.md\` during Step 3.5 of "Before You Begin"` and line 1330 is
`- **The override log is append-only and must be read on every run.**`.

**Evidence:** `git show ec055635:skills/code-review/SKILL.md` lines 73, 173, 1330

---

## Claim 4a: "1,052 dated rows after `## Entries`, one table with no blank lines; not strictly reverse-chronological (2026-11-26 rows at the top, 2026-12-09 at the bottom)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:21`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row count and the first and last row dates as `read_rows` parses them. It does not establish "no blank lines" beyond the fact that `read_rows` skips blank lines silently (`elif line.strip()`), so a blank line would not have been detected.
**Legibility-target:** for-orchestrator-synthesis

`FC1/rowcounts.txt` records `rows 1052` and `first/last dates  2026-11-26   2026-12-09`.

**Evidence:** `FC1/rowcounts.txt`; `scripts/override-log-prefilter.py:131-152`

---

## Claim 4b: "16 rows have more than six cells because a cell holds an escaped `\|`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:21`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of rows that split into more than six cells, and the cause stated for them. It does not establish any effect on the script, which reads only cell 2.
**Legibility-target:** for-author

The count of 16 is right, but the stated cause holds for only 11 of them. `FC1/rowcounts.txt` records
`rows with >6 cells (split on |) 16` and `of those holding an escaped \| 11`. The other five
(L229, L263, L361, L376, L416) contain an unescaped `|`, for example a literal `||` inside
backticks. The practical conclusion that only cell 2 is read by column is unaffected
(`cells[2]` at `scripts/override-log-prefilter.py:168`). Precise version: "16 rows have more than
six cells because a cell holds a `|` (escaped in 11, bare in 5)".

**Evidence:** `FC1/rowcounts.txt`; `docs/reviews/override-log.md:229,263,361,376,416`

---

## Claim 4c: "Three rows name no file at all."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:21`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how many log rows name no file, and how that compares with the script's no-path-token test. It does not establish how many of those rows a past review should have cited.
**Legibility-target:** for-author

Three is the number of rows with **no path-like token at all** (L126, L131, L149). That is not the
number of rows naming no file. The script's path regex also matches the PR-ref cell, which nearly
always holds a branch name with a slash (`feat/x`, `review/q086`). `FC1/rowcounts.txt` records
`rows whose only path tokens sit in the PR-ref cell 405`. Those are 405 rows that name no file
outside their branch name, for example L105 `| 2026-09-28 | \`review/q086\` | B1: commit
577bef7's Live-verified trailer ...` and L147 `` `integrate/q077-q078-q080` | The hook
re-implements part of Claude Code's permission engine ...``. See Claim 23 for what this does to
the `nopath` rule.

**Evidence:** `FC1/rowcounts.txt`; `scripts/override-log-prefilter.py:48-51,158,172-173`

---

## Claim 5: "The log stays append-only and is never written by the pre-filter (bats case 'the log is read, never written')."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:25`
**Type:** Reference / Invariant
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the cited bats case exists. The never-written property itself is verified in Claim 16. It does not establish anything about other writers of the log.
**Legibility-target:** for-author

The case existed at b94b69ca (`@test "the log is read, never written"` at line 108 of that
commit's bats file). Commit 7f10210e merged it into
`@test "summary byte counts are the log's and the printed rows'; the log is unchanged"`
(`test/scripts/override-log-prefilter.bats:93`), which checks
`[ "$(git hash-object docs/reviews/override-log.md)" = "$before" ]` (`:101`). No case by the cited
name exists at HEAD.

**Evidence:** `test/scripts/override-log-prefilter.bats:93-102`; `git show b94b69ca:test/scripts/override-log-prefilter.bats` line 108

---

## Claim 6: "Step 3.5's append text is unchanged (`test/skills/code-review-assurance-contract.bats:235` still passes)."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cited line and that suite's pass at HEAD. It does not establish that the format suite's report-grading cases ran (they skip without a generated report).
**Legibility-target:** for-orchestrator-synthesis

Line 235 is `grep -qE 'read-only with respect to the log\*\* during the run, with one exception.*Accepted-immutable' "$SKILL"`.
Command `timeout 300 bats test/scripts/override-log-prefilter.bats test/skills/code-review-assurance-contract.bats test/skills/code-review-format.bats`
at 2026-12-15T00:07:40Z exited 0 with 44 `ok` and no `not ok`. Cases 40-44 of the format suite
skip with `No report to grade`.

**Evidence:** `test/skills/code-review-assurance-contract.bats:230-237`; `FC1/bats-out.txt`

---

## Claim 7: "an empty diff, an unreadable log or an undated line in the table exits 2, never '0 rows'"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:94` (also `:28`, `:64-65`)
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named failure classes (plus bad arguments and git failure). It does not establish that every gap in the diff input is detected: binary, pure-rename, mode-only and git-quoted paths pass silently with exit 0 (Claims 17 and 25).
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:201-209
        paths, mentions, idents = diff_facts(diff)
        if not paths:
            raise PrefilterError(
                f"git diff {args.rng} names no changed file; read the log in full")
        dirs = {os.path.dirname(p) for p in paths} - RECORD_DIRS - {""}
        header, rows = read_rows(log)
    except PrefilterError as exc:
        print(f"override-log-prefilter: {exc}", file=sys.stderr)
        return 2
```

`read_rows` (`:131-152`, read whole) raises on an OSError or UnicodeDecodeError, a missing
`## Entries` line, a missing `| Date |` header, or any non-blank, non-`|---` line that is not
dated. The bats refusal cases pass (`FC1/bats-out.txt`). A probe run with an `## Entries  `
heading (trailing spaces) exited 2 with `no '## Entries' heading` (`FC1/probe-out-keep.txt`).
The `:28` wording, "every failure exits 2", is broader than this. Python errors outside
`PrefilterError` exit 1 with a traceback; a `BrokenPipeError` when stdout closed early was seen
while measuring. Step 3.5 falls back on any non-zero exit, so the fallback still happens.

**Evidence:** `scripts/override-log-prefilter.py:131-152,177-223`; `FC1/bats-out.txt`; `FC1/probe-out-keep.txt`

---

## Claim 8: "Fails: 16 of the 30 citations below are rows from September or October"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:43`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond the absence of the cases list. It does not establish the count either way.
**Legibility-target:** for-orchestrator-synthesis

The 30-citation cases list is not committed (paraphrased — no quote available because the claim's
input file is absent from the repo). Rebuilding it means picking 14 rubrics and matching every
citation by hand, and `ls docs/reviews/code-review-rubric-2026-12-*` lists 41 candidates. To verify:
commit the cases list, or name the 14 rubrics.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:82-88`

---

## Claim 9a: "1 not printed: `feat/run-tests-jobs` 2026-09-30 (install.sh's `/proc` scan), which the 2026-12-08 test-run-resume rubric listed and marked 'Not applicable'."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the one named miss, reproduced on merge f975ba97 with the log as that branch left it. It does not establish the other 29 citations.
**Legibility-target:** for-orchestrator-synthesis

`docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:96` reads
`| \`feat/run-tests-jobs\` / 2026-09-30 | install.sh \`/proc\` scan under \`--jobs\` | ... | Not applicable. |`.
Command `python3 scripts/override-log-prefilter.py --range f975ba97^1...f975ba97^2 --branch feat/test-run-resume --log FC1/trr-log.md`
(where `FC1/trr-log.md` is `git show f975ba97^2:docs/reviews/override-log.md`) exited 0 with
`343 of 1012 rows`. `grep -c "proc scan"` on its output gives 0.

**Evidence:** `FC1/trr.txt`; `docs/reviews/override-log.md:199`

---

## Claim 9b: "31 citations, 30 counted: 29 printed. Eight of them only by `mention`, `ident` or `subsystem` ..." and "median 33.5%, mean 31.2%, range 11.3% to 51.9%"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:82-84` (also `:44`, `:46`, `:78`)
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond the absence of inputs. It does not establish the recall figures or the 14-diff size statistics. The one rerun outside the doc's own table (Claim 9a, 37.2%) falls inside the stated range.
**Legibility-target:** for-orchestrator-synthesis

The doc says the cases list and outputs stayed in a session scratchpad (`:88`), so the inputs are
gone (paraphrased — no quote available because the input artifacts are absent). The "C15"
non-row agrees with the log: the only `C15` rows are L86 (fix/egress-android) and L272/L294
(build-loop), none for first-open-wiring. To verify: commit the cases list.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:82-88`; `docs/reviews/override-log.md:86,272,294`

---

## Claim 10: "`ident`: ... Plain lowercase words are dropped: `land`, `check` and `names` are function names here too, and each matched 36 to 116 rows."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:56` (second sentence; the first sentence is Claim 20)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three counts under the ident rule's own word-boundary regex. It does not establish the claim that they are function names in this repo.
**Legibility-target:** for-orchestrator-synthesis

`FC1/rowcounts.txt`: `land 36`, `check 89`, `names 116`, using the regex from
`scripts/override-log-prefilter.py:166`. `distinctive` (`:113-118`) requires `[_\-0-9]` or an
inner capital, so all three are dropped.

**Evidence:** `FC1/rowcounts.txt`; `scripts/override-log-prefilter.py:113-118,166`

---

## Claim 11: measurement table rows for 29eb7c4b (184 / 96,032 / 20.5%), 7cbad4ec (108 / 52,866 / 11.3%), 7c60c192 (262 / 133,965 / 28.5%) with 19, 17, 66 paths

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:73-75`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three rows against today's log at HEAD's script. It does not establish the per-review recall on these merges.
**Legibility-target:** for-orchestrator-synthesis

The commands `python3 scripts/override-log-prefilter.py --range <m>^1...<m>^2 --branch <branch>` all exited 0. Their summary lines:
`184 of 1052 rows (log 469397 bytes, rows below 96032 bytes) ... 19 changed paths`,
`108 of 1052 rows ... 52866 bytes ... 17 changed paths`,
`262 of 1052 rows ... 133965 bytes ... 66 changed paths`. As shares of 469,397 these are 20.46%, 11.26% and 28.54%
(python3).

**Evidence:** `FC1/meas-29eb7c4b.txt`, `FC1/meas-7cbad4ec.txt`, `FC1/meas-7c60c192.txt` (line 1 each)

---

## Claim 12: "this branch (4 paths, two of them `skills/code-review/`) | 210 | 107,476 | 22.9%"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:76`
**Type:** Configuration
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the row against b94b69ca (where it matches) and against HEAD (where it does not). It does not establish which commit the author meant.
**Legibility-target:** for-author

Run at `--range ec055635...b94b69ca`, the script prints `210 of 1052 rows ... rows below 107476 bytes ... 4 changed paths`,
which matches the doc. Run at HEAD (`--range ec055635...HEAD`), it prints
`326 of 1052 rows (log 469397 bytes, rows below 162531 bytes) ... 5 changed paths, 3 commits`
(34.63%). The research doc's own commit added the fifth path. Precise version: label the row
"b94b69ca", or update it to 326 / 162,531 / 34.6% / 5 paths.

**Evidence:** `FC1/meas-self.txt`; the b94b69ca run's summary line was printed inline (exit 0)

---

## Claim 13a: "The largest outputs come from diffs to the most-reviewed files (`scripts/build-loop.sh`: 202 rows name it)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:78`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of rows naming `scripts/build-loop.sh` in today's log, which only grows, so no earlier log holds more. It does not establish the "largest outputs" ranking.
**Legibility-target:** for-author

`grep -c 'build-loop\.sh' docs/reviews/override-log.md` gives 86. The script's own path rule,
given `paths={"scripts/build-loop.sh"}`, tags 89 rows `path` and 83 more `subsystem`
(`FC1/rowcounts.txt`). No reading reaches 202.

**Evidence:** `FC1/rowcounts.txt`

---

## Claim 13b: "At about 117k tokens for the whole log, a run reads about 39k at the median, saving about 78k tokens per pass."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:78`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers only the arithmetic (469,397/4 = 117,349; 117k × 0.335 ≈ 39k; 117k − 39k = 78k) given the stated median. It does not establish the median (Claim 9b) or that 4 bytes per token holds.
**Legibility-target:** for-orchestrator-synthesis

The arithmetic was computed with python3 (paraphrased — no quote available because the claim is
derived arithmetic, not code).

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:69,78`

---

## Claim 14: "`git diff A...B` and `git rev-list A...B` differ: rev-list needs `--right-only`, or it lists the base side's commits too."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:95` (also the script comment `scripts/override-log-prefilter.py:198`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three-dot branch of `main`. It does not establish what the `commit` rule does with a two-dot range whose left side is not an ancestor.
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:198-200
        # A...B lists both sides' commits unless asked for the right side only.
        side = ["--right-only"] if "..." in args.rng else []
        commits = git(["rev-list", *side, args.rng, "--"], top).split()
```

The HEAD run reports `3 commits` for `ec055635...HEAD`, the branch's three commits.

**Evidence:** `scripts/override-log-prefilter.py:198-200`; `FC1/meas-self.txt`

---

## Claim 15: "The default `git diff` hunk header names a function only when the hunk starts below its definition line; a definition inside the context lines is seen only if that line changed."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bash functions at column 0 and Python methods. It does not establish other languages' funcname defaults.
**Legibility-target:** for-orchestrator-synthesis

Probe (`FC1/probe.sh`): an edit two lines into `second_fn()` produced the header
`@@ -4,7 +4,7 @@ first_fn() {`, which names the *preceding* function. An edit inside an indented
Python method produced `@@ -6,7 +6,7 @@ class Widget:`. `second_fn` and `inner_method` never
reached `idents` (`FC1/probe-diff.txt`, `FC1/probe-out-keep.txt`).

**Evidence:** `FC1/probe-diff.txt` (lines 37, 50); `FC1/probe-out-keep.txt`

---

## Claim 16: "It only drops rows that none of the rules below can reach ... The log is never written."

**Location:** `scripts/override-log-prefilter.py:5-7`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output selection (a row is printed if and only if `row_tags` returns a tag) and the read-only open of the log. It does not establish that the rules match their own descriptions (Claims 17-23).
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:211-212
    tagged = ((n, row, row_tags(row, facts, branch, commits)) for n, row in rows)
    out = [f"L{n} {','.join(tags)} {row}" for n, row, tags in tagged if tags]
```

The only `open` is `open(log_path, encoding="utf-8")` (`:133`, read mode). The bats hash check
passes (`FC1/bats-out.txt`).

**Evidence:** `scripts/override-log-prefilter.py:131-136,155-174,211-213`; `FC1/bats-out.txt`

---

## Claim 17: "path  names a changed file, a trailing part of its path, or a directory holding it"

**Location:** `scripts/override-log-prefilter.py:16-17` (also `skills/code-review/SKILL.md:179` "names a changed file", research `:53`)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which changed files enter `paths`. `names_any`'s three-way match is itself correct (Claim 27). It does not establish how common these file kinds are in this repo's diffs.
**Legibility-target:** for-author

`diff_facts` takes changed paths only from `---`/`+++` lines whose name starts with `a/` or `b/`:

```python
# scripts/override-log-prefilter.py:91-97
        if line.startswith(("--- ", "+++ ")):
            name = line[4:].strip()
            if name != "/dev/null" and name[:2] in ("a/", "b/"):
                paths.add(name[2:])
                prose = name.endswith(PROSE_EXT)
                review_record = name[2:].startswith(REVIEW_DIR)
            continue
```

git writes no `---`/`+++` lines for a binary change (`Binary files a/x and b/x differ`), a pure
rename (`rename from`/`rename to`), or a mode-only change. It quotes non-ASCII names
(`--- "a/lib/caf\303\251.sh"`), which fail the `a/` test. In `FC1/probe.sh`, eight files changed
and the summary said `4 changed paths`. In `FC1/probe2.sh` (feat/s: a binary `other/blob.bin`
plus `z/k.txt`), the row `binary \`other/blob.bin:3\`` was dropped with exit 0
(`1 of 4 rows`). Paths with spaces are handled: git appends a tab and `.strip()` removes it
(`FC1/probe3.sh`, row tagged `path`).

**Evidence:** `scripts/override-log-prefilter.py:82-110`; `FC1/probe-diff.txt` (lines 10, 13-14, 19, 23-24); `FC1/probe-out-keep.txt`; `FC1/probe2-out.txt`

---

## Claim 18: "subsystem ... docs/working/ and docs/reviews/ do not count"

**Location:** `scripts/override-log-prefilter.py:18-19` (also research `:54`)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which directories are excluded from `dirs`. It does not establish whether deeper record directories should be excluded.
**Legibility-target:** for-author

```python
# scripts/override-log-prefilter.py:43
RECORD_DIRS = {"docs/working", "docs/working/briefs", "docs/reviews"}
# :205
        dirs = {os.path.dirname(p) for p in paths} - RECORD_DIRS - {""}
```

The exclusion is by exact directory. A change under `docs/working/trials/`,
`docs/working/briefs/closed/` or `docs/reviews/execution-logs/` keeps that directory as a
subsystem. In the probe, a change to `docs/working/trials/t2.md` tagged the row naming
`docs/working/trials/t1.md` as `subsystem` (`FC1/probe-out-keep.txt`, L7). Precise version:
"files directly in docs/working/, docs/working/briefs/ or docs/reviews/ do not count". The
residual effect is extra rows, not lost ones. Top-level files (dirname `""`) also never count;
the docstring does not say so.

**Evidence:** `scripts/override-log-prefilter.py:43,162,205`; `FC1/probe-out-keep.txt`

---

## Claim 19: "mention  names a path that a changed line names, outside docs/reviews/"

**Location:** `scripts/override-log-prefilter.py:20-22` (also research `:55`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `+`/`-` lines in files outside `docs/reviews/`. It does not establish coverage of hunk-header text (excluded), or of changed lines that begin with `-- `/`++ `, which `diff_facts` mistakes for file headers and skips.
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:101-104
        elif line[:1] in ("+", "-"):
            text = line[1:]
            if not review_record:
                mentions |= clean_paths(PATH_RE.findall(text))
```

The golden bats case keeps L15 (`hooks/guard.py` named in `docs/working/research.md`) and drops
L21 (`far/away.sh` named only in `docs/reviews/rubric.md`).

**Evidence:** `scripts/override-log-prefilter.py:82-110,164-165`; `test/scripts/override-log-prefilter.bats:70-91`; `FC1/bats-out.txt`

---

## Claim 20: "ident  names a function the diff defines or edits, or a snake_case word on a changed code line"

**Location:** `scripts/override-log-prefilter.py:23-24` (also research `:56` first sentence, `skills/code-review/SKILL.md:179` "a function the diff edits", b94b69ca body "an edited function")
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "edits" half. A function *defined* on a changed line, and snake_case words on changed code lines, are verified by the golden case and the probe. It does not establish the rule for languages other than bash and Python.
**Legibility-target:** for-author

The script gets idents from hunk headers and changed lines in non-prose files:

```python
# scripts/override-log-prefilter.py:98-109
        m = HUNK_RE.match(line)
        if m:
            text = m.group(1)
        elif line[:1] in ("+", "-"):
            ...
        if not prose:
            idents.update(n for rx in NAME_RES for n in rx.findall(text)
                          if distinctive(n))
```

A function whose body is edited near its top, with its definition line among the unchanged
context lines, is not captured. The hunk header then names the *previous* function. In the
probe, an edit inside `second_fn` yielded the header `first_fn() {`. The row naming `second_fn`
got no `ident` tag (it was printed only because it also counted as `nopath`), and the row naming
`first_fn` was tagged `ident` (`FC1/probe-out-keep.txt`, L5 and L13). A body edit in an indented
Python method yields `class Widget:`, so the method is not captured either. Claim 15 records
that the research doc's own gotcha at :96 states this limit. The docstring, SKILL.md:179 and
the b94b69ca body do not. Precise version: "names a function in a changed line's definition or
in a hunk header (the nearest column-0 definition above the hunk, which may not be the function
edited)".

**Evidence:** `scripts/override-log-prefilter.py:53-63,98-109,166-167`; `FC1/probe-diff.txt` (lines 37, 50); `FC1/probe-out-keep.txt`

---

## Claim 21: "branch  its PR ref is the branch under review (earlier loop passes)"

**Location:** `scripts/override-log-prefilter.py:25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comparison against cell 2 after stripping backticks. It does not establish behavior on detached HEAD (branch `""`, so the rule is off; the summary says `branch (none)`).
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:168-169
    if branch and len(cells) > 2 and cells[2].strip().strip("`") == branch:
        tags.append("branch")
```

The golden case keeps L16, and the `--branch other` case drops it (`FC1/bats-out.txt`).

**Evidence:** `scripts/override-log-prefilter.py:155-174,195-196`; `test/scripts/override-log-prefilter.bats:104-111`

---

## Claim 22: "commit  names a commit in RANGE (Accepted-immutable rows)"

**Location:** `scripts/override-log-prefilter.py:26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lowercase hex tokens of 7-40 characters that prefix a commit in the range. It does not establish matching of uppercase-hex citations.
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:52, 170-171
SHA_RE = re.compile(r"(?<![0-9a-fA-F])([0-9a-f]{7,40})(?![0-9a-fA-F])")
    if any(c.startswith(sha) for sha in SHA_RE.findall(row) for c in commits):
        tags.append("commit")
```

The golden case keeps L17 (the 7-character SHA of the branch commit).

**Evidence:** `scripts/override-log-prefilter.py:52,170-171`; `FC1/bats-out.txt`

---

## Claim 23: "nopath  names no file, so no path rule could reach it" (and SKILL.md's "or no file at all")

**Location:** `scripts/override-log-prefilter.py:27` (also `skills/code-review/SKILL.md:179`, research `:58`)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which rows get `nopath` in today's log. It does not establish how many of the uncovered rows Step 3.5's category or substantive rule would have matched on any given diff.
**Legibility-target:** for-author

```python
# scripts/override-log-prefilter.py:158, 172-173
    tokens = clean_paths(PATH_RE.findall(row))
    if not tokens:
        tags.append("nopath")
```

`tokens` is taken from the whole row, PR-ref cell included. `PATH_RE` matches any slash-bearing
token, so a branch name such as `review/q086` or a prose word such as `and/or` counts as a "path".
In today's log only 3 rows get `nopath` (L126, L131, L149). Another 405 rows name no file
outside their PR-ref branch name (`FC1/rowcounts.txt`). They get no `nopath` tag, and no path
rule can reach them: a branch name never equals, ends, or prefixes a changed file path. They are
printed only through `branch`, `commit` or `ident`. In the four measured diffs, L105-L107, L147
and L154 were printed in none, and only the 3 true `nopath` rows were printed under that tag
(`FC1/meas-*.txt`). In probe2, the row `a claim with and/or but no file` was dropped with exit 0
(`FC1/probe2-out.txt`). Step 3.5's category rule ("a file in the same subsystem is touched") and
substantive rule could match such rows, which is the stated reason the `nopath` rule exists.

**Evidence:** `scripts/override-log-prefilter.py:48-51,155-174`; `FC1/rowcounts.txt`; `FC1/meas-29eb7c4b.txt`; `FC1/meas-self.txt`; `FC1/probe2-out.txt`

---

## Claim 24: "Exit 0: a `#` summary line, then the table header and rows. Exit 2: it could not run (bad arguments, git failed, an empty diff, an unreadable log, an undated line in its table); a stderr line names the gap"

**Location:** `scripts/override-log-prefilter.py:29-31`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `PrefilterError` path and argparse. It does not establish exit codes for exceptions outside `PrefilterError` (exit 1 with a traceback).
**Legibility-target:** for-author

```python
# scripts/override-log-prefilter.py:182-189
    try:
        args = ap.parse_args(argv)
    except SystemExit as exc:
        if exc.code == 0:  # --help
            return 0
        print("override-log-prefilter: bad arguments; read the log in full",
              file=sys.stderr)
        return 2
```

Every listed exit-2 class is covered by a passing bats refusal (`FC1/bats-out.txt`). Two
outcomes are missing from the description. `--help` exits 0 with argparse usage, not a summary
line (`FC1/probe3.sh`: `help exit 0`). An uncaught error, such as the `BrokenPipeError` seen
when output was piped to `head -1`, exits 1. A zero-row result still prints a second `#` line,
`# no row reaches this diff by any rule` (`:220-221`). Step 3.5 falls back on any non-zero exit,
so the fallback is unaffected.

**Evidence:** `scripts/override-log-prefilter.py:177-223`; `FC1/bats-out.txt`

---

## Claim 25: "Unread input is never 'no rows' (FP-070, FP-120)."

**Location:** `scripts/override-log-prefilter.py:32`
**Type:** Error-handling / Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff side. On the log side the claim holds: any unread or unparsable log exits 2 (Claim 7). It does not establish whether any merged diff in this repo has hit the gap.
**Legibility-target:** for-author

The diff text is decoded with `errors="replace"` (`:72-73`). Non-UTF-8 diff content does not
fail: the probe's `\xff\xfe` line ran with exit 0 and its snake_case word still became an ident
(`FC1/probe2-out.txt`, feat/r). But entries for binary files, pure renames, mode-only changes
and git-quoted names are read past without a path being recorded (Claim 17). So when such a
file changes beside any text file, the script exits 0 with the rows naming it dropped, and the
`# no row reaches this diff by any rule` result is reachable while part of the diff was not
parsed. Only a diff made up *entirely* of such entries exits 2 (`FC1/probe2-out.txt`: `names no
changed file; read the log in full`).

**Evidence:** `scripts/override-log-prefilter.py:70-79,82-110,201-204,220-221`; `FC1/probe2-out.txt`; `FC1/probe-out-keep.txt`

---

## Claim 26: "a name needs _, -, a digit or an inner capital" (`distinctive`)

**Location:** `scripts/override-log-prefilter.py:113-118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the regex and the extra conditions. It does not establish the claim that plain words match dozens of rows (Claim 10 does).
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:117-118
    return (len(name) >= 4 and name not in COMMON_IDENTS
            and bool(re.search(r"[_\-0-9]|.[A-Z]", name)))
```

The docstring leaves out the extra length-4 floor and the `COMMON_IDENTS` exclusion; neither
contradicts it.

**Evidence:** `scripts/override-log-prefilter.py:62,113-118`

---

## Claim 27: "A token is one of paths, a trailing part of one, or a directory of one." (`names_any`)

**Location:** `scripts/override-log-prefilter.py:126`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the match predicate. It does not establish which paths reach `paths` (Claim 17).
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:127-128
    return any(p == b or p.endswith("/" + b) or p.startswith(b + "/")
               for b in (t.rstrip("/") for t in tokens) if b for p in paths)
```

**Evidence:** `scripts/override-log-prefilter.py:125-128`

---

## Claim 28: "the scope from Step 1 as a git range (`main...HEAD` by default, `<sha>..HEAD` on a loop pass, or the `--range` value)"

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Step 1's defaults and flags. It does not establish the detached-HEAD case, where Step 1 requires an explicit `--range` or `--full`.
**Legibility-target:** for-orchestrator-synthesis

Step 1 uses `git diff main...HEAD` (`:99`), accepts `--range abc123..def456` (`:106`), and says the
loop-pass scope "is `<sha>..HEAD`" (`:111-120`).

**Evidence:** `skills/code-review/SKILL.md:97-127`

---

## Claim 29: "It prints ... each row that names a changed file, a file in a changed file's directory, a path the changed lines name, a function the diff edits, this branch or one of its commits, or no file at all ... It drops only rows none of these reach, and it never writes the log."

**Location:** `skills/code-review/SKILL.md:179`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the list as a description of what is printed. "never writes the log" is verified (Claim 16), and "a path the changed lines name" and "this branch or one of its commits" are verified (Claims 19, 21, 22). It does not establish recall against past reviews.
**Legibility-target:** for-author

Three of the list's items are refuted, so "drops only rows none of these reach" does not hold as
a reader of Step 3.5 would read it. "No file at all" is false for the 405 rows that name no file
outside a branch-name PR ref (Claim 23). "A function the diff edits" is false for edits whose
definition line is in context (Claim 20). "A changed file" excludes binary, pure-rename,
mode-only and quoted-path files (Claim 17). Each was reproduced with exit 0 and the row dropped
(paraphrased — no quote available because the evidence spans the three claims cited).

**Evidence:** `skills/code-review/SKILL.md:179`; `FC1/rowcounts.txt`; `FC1/probe-out-keep.txt`; `FC1/probe2-out.txt`

---

## Claim 30: fallback conditions: "Read ... in full instead when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero: its stderr line names what it could not read."

**Location:** `skills/code-review/SKILL.md:179`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers non-zero exits and their stderr. It does not establish a fallback for the silent exit-0 gaps (Claims 17, 23, 25), which no fallback condition catches.
**Legibility-target:** for-orchestrator-synthesis

Every `PrefilterError` prints `override-log-prefilter: <gap>` to stderr and returns 2 (`:207-209`).
For bad arguments, argparse's usage and error lines come first. The `refuses()` helper checks
the line by substring for that reason (`test/scripts/override-log-prefilter.bats:131-132`).

**Evidence:** `scripts/override-log-prefilter.py:182-209`; `FC1/bats-out.txt`

---

## Claim 31: "`Scan: pre-filter, <N> of <M> rows` (from the summary line), or `Scan: full read (<the stderr line, or the scope>)`"

**Location:** `skills/code-review/SKILL.md:179` (with `skills/code-review/references/rubric.md:120,131-132`)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency between SKILL.md, the rubric template and the script's summary format. It does not establish a format test pinning the `Scan:` line (none of the touched suites greps for it).
**Legibility-target:** for-orchestrator-synthesis

The summary line format is `f"# override-log-prefilter: {len(out)} of {len(rows)} rows "` (`scripts/override-log-prefilter.py:215`).
The rubric template adds `Scan: pre-filter, 41 of 1052 rows` (`rubric.md:120`) and
``The `Scan:` line stays either way; when the pre-filter could not run, it reads `Scan: full read (<its stderr line, or the scope>)` `` (`:131-132`).

**Evidence:** `scripts/override-log-prefilter.py:214-219`; `skills/code-review/references/rubric.md:118-132`

---

## Claim 32: "Step 3.5 reads `docs/reviews/override-log.md` before any findings are rendered (the rows its pre-filter prints, or the whole file when the pre-filter cannot run)"

**Location:** `skills/code-review/SKILL.md:1336-1338`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with Step 3.5's new text. It does not establish what the pre-filter prints (Claim 29).
**Legibility-target:** for-orchestrator-synthesis

The reminder matches `:173-179`'s two read modes (paraphrased — no quote available because it
restates Claim 30's quoted text).

**Evidence:** `skills/code-review/SKILL.md:173-179,1336-1338`

---

## Claim 33: "**Mandatory read in Step 3.5.** The orchestrator MUST read the log before rendering findings, on every run."

**Location:** `skills/code-review/references/override-log.md:58-59` (unchanged by the branch)
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with the new Step 3.5. It does not establish whether self-eval graders treat a pre-filtered read as satisfying "read the log".
**Legibility-target:** for-author

Since this branch, the orchestrator reads the pre-filter's rows. The whole log is read only on
fallback (`SKILL.md:173-179`). The reference and its line 3 (`Load this file at Step 3.5 (reading
the log)`) still describe a direct read, so it is not wrong, but it does not mention the filter.
Precise version: "MUST scan the log (its pre-filter's rows, or the whole file on fallback)".

**Evidence:** `skills/code-review/references/override-log.md:3,58-59`; `skills/code-review/SKILL.md:173-179`

---

## Claim 34: "the golden case pins each rule's kept and dropped rows, the refusals exit 2 and the gap. Only python3 and git run."

**Location:** `test/scripts/override-log-prefilter.bats:4-5`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the suite's contents and the external tools it invokes. It does not establish confinement under `scripts/confine-tests.sh`.
**Legibility-target:** for-author

The golden case asserts the full printed set (`:70-91`), and the refusals assert exit 2 and the
gap text. But `sed -i` (`:66`), `cp` (`:105`), `wc` (`:98-99`), `cat`, `printf` and `mkdir`
also run. None is network-capable, so the hermeticity intent holds. Precise version: "Only
python3, git and coreutils run".

**Evidence:** `test/scripts/override-log-prefilter.bats:1-155`

---

## Claim 35: "do_thing's body changes below its own line, so only the hunk header names it; check() is new, a plain word the ident rule must not use."

**Location:** `test/scripts/override-log-prefilter.bats:26-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture as written: the change is four lines below `do_thing() {`, past git's three context lines. It does not establish the near-top-edit case (Claim 20).
**Legibility-target:** for-orchestrator-synthesis

The fixture changes `echo one` to `echo two` on line 7 of `scripts/tool.sh`, and the definition
is on line 2. The golden case expects `L14 ident` for the `do_thing` row and drops `L22` (`the check
word`), and it passes (`FC1/bats-out.txt`).

**Evidence:** `test/scripts/override-log-prefilter.bats:24-30,62-91`; `FC1/bats-out.txt`

---

## Claim 36: "Each refusal exits 2 with nothing on stdout and one stderr line naming the gap"

**Location:** `test/scripts/override-log-prefilter.bats:128-129`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what `refuses()` asserts. It does not establish line counts.
**Legibility-target:** for-author

```bash
# test/scripts/override-log-prefilter.bats:130-137
refuses() {
    local want="$1"; shift
    run --separate-stderr python3 "$PF" "$@"
    [ "$status" -eq 2 ] || fail "exit $status, want 2: $output"
    [ -z "$output" ] || fail "stdout not empty: $output"
    # argparse prints its usage first, so the named line may not be the first.
    [[ "$stderr" == *"override-log-prefilter: "*"$want"* ]] || fail "stderr: $stderr"
}
```

The helper checks exit 2, an empty stdout and a substring of stderr. For bad arguments, stderr
holds the argparse usage and error lines plus the script's line, so "one stderr line" is not
what is asserted, and the comment two lines below says as much.

**Evidence:** `test/scripts/override-log-prefilter.bats:128-155`

---

## Claim 37: each bats case asserts what its name says

**Location:** `test/scripts/override-log-prefilter.bats:70-155`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six case names against their assertions, and that all six pass. It does not establish that `--branch, --log and a two-dot range` would catch an ignored `--log`: the copy is identical to the default log, so only the missing-log refusal proves `--log` is honored.
**Legibility-target:** for-orchestrator-synthesis

The golden case checks the kept set and the summary. "Summary byte counts ...; the log is
unchanged" checks the byte counts against `wc -c` and the hash. The two-dot case checks
`7 of 12`, no `L16 branch`, and `L17 commit`. "A diff no row names" checks `1 of 12` with
`L18 nopath`. Both refusal cases call `refuses` once per listed input. `FC1/bats-out.txt` shows
all of them `ok`.

**Evidence:** `test/scripts/override-log-prefilter.bats:70-155`; `FC1/bats-out.txt`

---

## Claim 38: commit 7f10210e: "Same selection on the measured diffs (184 of 1052 rows on 29eb7c4b)"

**Location:** commit `7f10210e` message body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte-identical output between b94b69ca's script and HEAD's on the three measured merges. It does not establish identical output on other diffs.
**Legibility-target:** for-orchestrator-synthesis

`git show b94b69ca:scripts/override-log-prefilter.py > FC1/pf-old.py` was run on the same three
ranges. `cmp` against HEAD's outputs printed `29eb7c4b same`, `7cbad4ec same`, `7c60c192 same`.
HEAD's 29eb7c4b summary is `184 of 1052 rows`.

**Evidence:** `FC1/old-29eb7c4b.txt`, `FC1/meas-29eb7c4b.txt` (and the 7cbad4ec, 7c60c192 pairs)

---

## Claim 39: commit 7f10210e: "step 1a count 399"

**Location:** commit `7f10210e` message body
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at 7f10210e, which is HEAD. It does not establish what step 1a does with it.
**Legibility-target:** for-orchestrator-synthesis

`git diff --numstat ec055635...HEAD -- ':(top)' ':(top,exclude)docs/' ':(top,exclude)runs/' ':(top,exclude,glob)test/skills/*/output/**' | awk '{ n += $1 + $2 } END { print n+0 }'`
printed `399`, and the same command with `ec055635...7f10210e` also printed `399` (exit 0,
2026-12-15T00:07Z).

**Evidence:** command output printed inline with the bats run (the source of `FC1/bats-out.txt`)

---

## Claim 40: commit 7f10210e: "allow --help ... refusal cases table-driven through one helper"

**Location:** commit `7f10210e` message subject/body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--help` exiting 0 and the refusal cases going through `refuses()`. It does not establish "fit the unit cap".
**Legibility-target:** for-orchestrator-synthesis

`if exc.code == 0:  # --help` / `return 0` (`scripts/override-log-prefilter.py:185-186`). The
probe printed `help exit 0` (`FC1/probe3.sh`). Every refusal in `:134-155` calls `refuses`.

**Evidence:** `scripts/override-log-prefilter.py:182-189`; `test/scripts/override-log-prefilter.bats:130-155`

---

## Claim 41: commit b94b69ca: "prints the override-log rows that name a changed file, its directory, a path the changed lines name, an edited function, the branch or its commits, or no file; ... reads in full when the script exits non-zero or the scope is not a git range"

**Location:** commit `b94b69ca` message body
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rule list in the body. The fallback sentence and "470 KB" (469,397 bytes) are verified. "Tuned on 14 past reviews" is Unverifiable (Claim 9b).
**Legibility-target:** for-author

This body repeats the description refuted in Claims 17, 20 and 23: "an edited function",
"or no file", and "a changed file" (paraphrased — no quote available because the evidence is
the cited claims' quoted code and probe output). The message is immutable, so an
Accepted-immutable override row is the record path if the author agrees.

**Evidence:** `FC1/rowcounts.txt`; `FC1/probe-out-keep.txt`; `FC1/probe2-out.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 4b** (`docs/working/research-2026-12-14-override-log-prefilter.md:21`): 16 rows have more than six cells, but only 11 hold an escaped `\|`. Five (L229, L263, L361, L376, L416) hold a bare `|`.
- **Claim 4c** (`docs/working/research-2026-12-14-override-log-prefilter.md:21`): "Three rows name no file". Three rows have no slash token, but 405 more name no file outside their PR-ref branch name.
- **Claim 13a** (`docs/working/research-2026-12-14-override-log-prefilter.md:78`): "`scripts/build-loop.sh`: 202 rows name it". 86 rows contain it, and the path rule tags 89.
- **Claim 17** (`scripts/override-log-prefilter.py:16-17`, `91-97`): `path` misses binary, pure-rename, mode-only and git-quoted (non-ASCII) changed files. They never enter `paths`, and rows naming them drop with exit 0.
- **Claim 20** (`scripts/override-log-prefilter.py:23-24`, `98-109`; also SKILL.md:179, research :56): `ident` misses a function edited near its top, because the hunk header then names the previous function. It also misses indented Python methods.
- **Claim 23** (`scripts/override-log-prefilter.py:27`, `158`, `172-173`; also SKILL.md:179): `nopath` tests for any slash token in the whole row, PR ref included. 405 rows that name no file get no tag and drop unless `branch`, `commit` or `ident` reaches them.
- **Claim 25** (`scripts/override-log-prefilter.py:32`): "Unread input is never 'no rows'" fails on the diff side. Skipped binary, rename, mode and quoted entries still exit 0.
- **Claim 29** (`skills/code-review/SKILL.md:179`): "drops only rows none of these reach" with the listed items "no file at all", "a function the diff edits" and "a changed file" is refuted by Claims 17, 20 and 23.
- **Claim 41** (commit `b94b69ca` body): it repeats the same refuted rule descriptions. It is immutable, so an Accepted-immutable row is the record path.

### Stale
- **Claim 5** (`docs/working/research-2026-12-14-override-log-prefilter.md:25`): bats case "the log is read, never written" was merged in 7f10210e into "summary byte counts ...; the log is unchanged" (`bats:93`).
- **Claim 12** (`docs/working/research-2026-12-14-override-log-prefilter.md:76`): the "this branch" row measures b94b69ca. At HEAD it is 326 rows / 162,531 bytes / 34.6% / 5 paths.

### Mostly Accurate
- **Claim 2** (`docs/working/research-2026-12-14-override-log-prefilter.md:8`): there are eight token-saving Ideas (lines 142-149), not seven.
- **Claim 18** (`scripts/override-log-prefilter.py:18-19,43`; research :54): only files directly in docs/working, docs/working/briefs and docs/reviews are excluded. Deeper subdirectories (trials/, briefs/closed/, execution-logs/) count as a subsystem.
- **Claim 24** (`scripts/override-log-prefilter.py:29-31`): `--help` exits 0 with usage, not the summary. Non-`PrefilterError` exceptions (e.g. BrokenPipe) exit 1. Neither is described.
- **Claim 33** (`skills/code-review/references/override-log.md:58-59`): "MUST read the log" does not mention the pre-filter.
- **Claim 34** (`test/scripts/override-log-prefilter.bats:5`): "Only python3 and git run". sed, cp, wc, cat and printf also run.
- **Claim 36** (`test/scripts/override-log-prefilter.bats:128-129`): "one stderr line". The bad-arguments refusal emits several lines, and the helper checks a substring.

### Unverifiable
- **Claim 8** (`docs/working/research-2026-12-14-override-log-prefilter.md:43`): "16 of the 30 citations ... September or October" needs the uncommitted cases list.
- **Claim 9b** (`docs/working/research-2026-12-14-override-log-prefilter.md:82-84`, `:78`): the 29/30 recall, "eight only by weak rules", and the median/mean/range need the uncommitted cases list and outputs.
- (Claim 41's "tuned on 14 past reviews" also needs that list. It is folded into Claim 41's scope.)

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-pass1.md in that worktree, structured per the code-fact-check skill, with `**Replication:** k=1 (loop pass, decision 031)` in the header and a `Commit: 7f10210e` line at the top.
- Answered: yes. All six claim areas in the brief were checked, and the numbers were re-run against the script.
- Out of scope: code quality and whether the 405 dropped no-file rows matter for recall in practice (a judgment for the critics or the author); the 30-citation recall list (not committed).
- Escalate: Claims 23 and 17/25 are behavioral gaps in the recall guarantee (rows dropped with exit 0, no fallback), not wording only. The orchestrator should route them as findings, not just doc fixes.
- Decisions I made: I counted "names no file" as "no path-like token outside the PR-ref cell", the narrowest reading that excludes branch names. I verdicted the research doc's gotcha at :96 Verified even though the docstring contradicts it, because each statement is judged on its own.
