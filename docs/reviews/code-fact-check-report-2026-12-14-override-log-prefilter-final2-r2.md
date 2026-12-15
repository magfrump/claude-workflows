Commit: 1ed1641f
# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-14-override-log-prefilter`)
**Scope:** branch diff `ec0556357c5f899e3a90b0b3120805c1e119889f...1ed1641f`, full branch: `scripts/override-log-prefilter.py`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `test/scripts/override-log-prefilter.bats`, `test/skills/code-review/rubric-current-format.md`, `docs/working/research-2026-12-14-override-log-prefilter.md`, `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md`, and the seven commit messages (other `docs/reviews/` reports are records, not under review)
**Replication:** k=3 replicate (final pass)
**Checked:** 2026-12-14
**Total claims checked:** 68
**Summary:** 57 verified, 4 mostly accurate, 2 stale, 1 incorrect, 4 unverifiable

Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`). The closest logged family is "a specific count stated in a commit message or doc that the source does not hold" (e.g. the commit-59ca38f and f4f3fe78 entries). Claims 1, 15, 21 and 31b are miscounts or stale counts of that kind, not fabrications; none qualifies for the log.

Execution provenance. All runs were on 2026-12-15 between 00:57Z and 01:20Z UTC (2026-12-14 local session date), Python 3.11.2, git as installed. The working directory was the worktree unless a probe says otherwise. Throwaway repos and the captured output are under `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-override-log-prefilter/fcg2/` (written `fcg2/` below). Script copies `fcg2/pf-<sha>.py` are `git show <sha>:scripts/override-log-prefilter.py`. `fcg2/log-ec.md` is the log at ec055635, byte-identical to the log at HEAD (`cmp`).

Accepted-immutable commit messages (rubric A5, A16), noted and not re-verdicted: b94b69ca still repeats the pre-R1 rule wording ("or no file"). 437f11fe still says "408 of 1052 ... reached by branch, commit or ident" (405, and `mention` also reaches them). Both stand as recorded.

---

## Claim 1: "so 408 rows that name no file outside their branch are dropped with exit 0"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:18`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count in R1's finding text; does not establish anything about R1's Status cell, which is accurate.
**Legibility-target:** for-author

Counted with HEAD's own `PATH_RE`/`clean_paths`, 405 rows have no path-like token outside the PR-ref cell: `prref_only 405 bytes 157830`. The rubric's own A12 row (`:41`) says "405 not 408 PR-ref-only rows", but R1's finding cell still reads 408. The precise version is "405 rows".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:18`, `:41`; command `timeout 60 python3 -I counts.py pf-1ed1641f.py log-ec.md` (cwd `fcg2/`, exit 0); `fcg2/counts.py`

---

## Claim 2: "new bats case 'binary files and both sides of a rename count as changed paths' fails on 7f10210e and passes after"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that 437f11fe's bats case fails against 7f10210e's script and passes against 437f11fe's script; does not establish other R2 sub-cases (mode-only, quoted names) by test.
**Legibility-target:** for-orchestrator-synthesis

`fcg2/r2.sh` ran the 437f11fe bats case `-f "binary files"` against each script. The result was `not ok 1` with the 7f10210e script and `ok 1` with the 437f11fe script.

**Evidence:** `test/scripts/override-log-prefilter.bats:119-127`; `timeout 600 bash r2.sh "$D"` (cwd `fcg2/`, exit 0); `fcg2/r2.txt`

---

## Claim 3: "Fixed in 5789b3ff: content diff passes `--src-prefix=a/ --dst-prefix=b/ --no-textconv`; the golden test runs under `diff.noprefix=true` (fails on 437f11fe)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that 5789b3ff's golden test fails on the 437f11fe script, that it passes on that script once the `diff.noprefix` env is removed (so noprefix is the cause), and that it passes on 5789b3ff; does not establish other noprefix-like configs beyond those in Claim 43a.
**Legibility-target:** for-orchestrator-synthesis

The 437f11fe script under 5789b3ff's bats gave `not ok 1 golden...`, and 5789b3ff under its own bats gave `ok 1`. With the `GIT_CONFIG_COUNT=1 ... diff.noprefix` prefix deleted from the bats, the 437f11fe script gave `ok 1 golden`. The current code passes the flags:

```python
# scripts/override-log-prefilter.py:195-196
diff = git(["diff", "--no-color", "--no-ext-diff", "--no-textconv", "--text", "-M",
            "--src-prefix=a/", "--dst-prefix=b/", args.rng, "--"], top)
```

**Evidence:** `scripts/override-log-prefilter.py:194-196`; `fcg2/variants.sh` (exit 0) → `fcg2/variants.txt`; `fcg2/r2.sh` → `fcg2/r2.txt`

---

## Claim 4: "Fixed: the content diff passes `--text`; the golden test runs with `*.sh -diff` in `.git/info/attributes` and fails without `--text`" (R4, including its finding that a binary/-diff attribute or `diff.<driver>.binary` gave exit-0 losses)

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:21`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the finding (reproduced on 3a725bde) and the fix (HEAD's golden test fails when only `--text` is removed); does not establish behaviour under attributes not probed (see Claim 43a for the list).
**Legibility-target:** for-orchestrator-synthesis

With `*.sh diff=foo` plus `diff.foo.binary=true`, or `*.sh -diff`, the 3a725bde script printed `4 of 6 rows` and lost both ident rows. HEAD printed 6 of 6 under both. `fcg2/notext.py` is HEAD with only `"--text", ` removed. Under HEAD's bats it gave `not ok 1 golden...` and the other five cases passed.

**Evidence:** `scripts/override-log-prefilter.py:195`; `test/scripts/override-log-prefilter.bats:73-76`; `fcg2/variants.txt`; `fcg2/old-minus.txt`; `fcg2/config-probe.txt`

---

## Claim 5: "Fixed: headers are read only before a file's first hunk; the golden fixture's research line starts `++ ` and fails without the fix"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `---`/`+++` header parsing gated on `in_hunk`, reset per `diff --git`; does not cover other line-splitting losses (Claim 43b).
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:81-92
if line.startswith("diff --git "):
    prose, review_record, in_hunk = True, False, False
    continue
if not in_hunk and line.startswith(("--- ", "+++ ")):  # file header, not "-- x"
...
m = HUNK_RE.match(line)
if m:
    text, in_hunk = m.group(1), True
(excerpt ends :92; enclosing diff_facts() continues to :102 — read)
```

`fcg2/nohunk.py` is HEAD with only `not in_hunk and` removed. Under HEAD's bats it gave `not ok 1 golden` and `not ok 2`.

**Evidence:** `scripts/override-log-prefilter.py:74-102`; `test/scripts/override-log-prefilter.bats:33-34`; `fcg2/variants.txt`

---

## Claim 6: A6 "5789b3ff refuses it (exit 2) with a bats case" and A13 "Any line starting `|` above the header exits 2; the bats case uses ` |2026-1-1|`"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:35`, `:42`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lines between `## Entries` and the `| Date |` header; does not establish refusal for lines above `## Entries` (by design prose there is never a row).
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:134-138
if header is None:
    if line.startswith("| Date |"):
        header = (line, lines[i + 1] if i + 1 < len(lines) else "")
    elif line.lstrip().startswith("|"):  # any table line, dated or not
        raise PrefilterError(f"{log_path}:{i + 1} is a row above the table header")
(excerpt ends :138; enclosing read_rows() continues to :146 — read)
```

The 3a725bde script under HEAD's bats failed case 6, the case with the ` |2026-1-1|` line. HEAD passes all 6 cases.

**Evidence:** `scripts/override-log-prefilter.py:123-146`; `test/scripts/override-log-prefilter.bats:159-160`; `fcg2/variants.txt`; `fcg2/bats.txt`

---

## Claim 7: "5789b3ff calls `~/.claude/scripts/override-log-prefilter.py` (the root-owned image copy). Until an image ships it, the missing file exits non-zero and the skill reads in full."

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:36`
**Type:** Architectural / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the link target's ownership and the missing file on this host; does not establish the contents of a future image.
**Legibility-target:** for-orchestrator-synthesis

`ls -la ~/.claude/scripts` gave `/home/node/.claude/scripts -> /opt/claude-workflows/scripts`, and `ls -ld /opt/claude-workflows/scripts` gave `dr-xr-xr-x 1 root root`. `ls ~/.claude/scripts/override-log-prefilter.py` gave "No such file or directory". `python3` on a missing file exits 2 with a stderr line and no summary line, which is one of Step 3.5's fallback conditions.

**Evidence:** `skills/code-review/SKILL.md:173`; shell output in this session (cwd worktree)

---

## Claim 8a: A10 "One `[\w-]+` token set per row, the same match; a `scripts/` directory move now finishes in seconds."

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:39`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a `git mv scripts scripts-moved` commit on ec055635 (74 changed paths) and the token-set equivalence (Claim 50); does not establish timing for diffs with thousands of changed lines.
**Legibility-target:** for-orchestrator-synthesis

In a clone, `fcg2/move.sh` gave `1ed1641f ... secs 0.2` and `3a725bde ... secs 0.2`, against `5789b3ff ... secs 50.5`. The row counts differ (304 against 654) because `-M` stops counting moved lines as changed lines, which is C7's intended change.

**Evidence:** `scripts/override-log-prefilter.py:160`; `timeout 900 bash move.sh "$D"` (cwd `fcg2/`, exit 0); `fcg2/move.txt`

---

## Claim 8b: A10 "past Python's 512-pattern cache, 520 idents took 45 s and an 8,000-ident diff timed out"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:39`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 512 cache size and the order of magnitude at 520 idents; does not reproduce the 45 s figure or the 8,000-ident timeout.
**Legibility-target:** for-orchestrator-synthesis

`python3 -c "import re; print(re._MAXCACHE)"` printed `512`. A synthetic file of 260 `a_i = b_i` lines (520 idents) took 12.4 s on the 5789b3ff script and 0.3 s at HEAD, on the same Python 3.11.2. The 45.4 s figure comes from the pass-2 performance review's host run, whose raw output was not committed (rubric C16). It would need that run's inputs or the same load to reproduce.

**Evidence:** `fcg2/perf.sh`, `fcg2/perf.txt`; `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:54`

---

## Claim 9: A14 "Step 3.5 now passes `--branch <branch under review>`"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:43`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Step 3.5 command text; does not establish that a reviewer fills the placeholder correctly.
**Legibility-target:** for-orchestrator-synthesis

`skills/code-review/SKILL.md:173` reads "`python3 ~/.claude/scripts/override-log-prefilter.py --range <scope> --branch <branch under review>`". Without `--branch` the script falls back to `git branch --show-current` (`scripts/override-log-prefilter.py:189-190`), which is empty on a detached HEAD.

**Evidence:** `skills/code-review/SKILL.md:173`; `scripts/override-log-prefilter.py:189-190`

---

## Claim 10: A16 "Commit 437f11fe's message says 408 rows reached by branch, commit or ident (405, and `mention` too)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the quoted text of 437f11fe and the 405 count; does not re-judge the Accepted-immutable status.
**Legibility-target:** for-orchestrator-synthesis

`git log -1 437f11fe` contains "only path is its PR ref (408 of 1052) is reached by branch, commit or ident or not at all". The 405 count is from Claim 1, and the `mention` rule (`scripts/override-log-prefilter.py:158`) can tag such rows.

**Evidence:** commit 437f11fe; `fcg2/counts.py`

---

## Claim 11: C3 "Fixed (documented; dropped at 5789b3ff and restored in the pass-3 fix)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:55`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the docstring history across 437f11fe, 5789b3ff/3a725bde and HEAD; does not establish wording quality.
**Legibility-target:** for-orchestrator-synthesis

437f11fe's header ends "--help exits 0; an unexpected error exits 1." 3a725bde's header, the same as 5789b3ff's because 3a725bde touched only `:159-197`, has no such sentence. HEAD's `scripts/override-log-prefilter.py:25-28` has "--help also exits 0" and "as on exit 1 (a crash)".

**Evidence:** `git show 437f11fe:scripts/override-log-prefilter.py` (lines 29-32); `git diff 3a725bde 1ed1641f -- scripts/`; `scripts/override-log-prefilter.py:24-28`

---

## Claim 12: C7, C10, C11, C13 status cells (`-M` content diff with `--no-renames` names; `--help` metavar; `--no-textconv`; rubric.md states the two Scan forms)

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:59`, `:62`, `:63`, `:65`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four fixes as present at HEAD; does not establish that C13's missing contract test is harmless.
**Legibility-target:** for-orchestrator-synthesis

The argument is `ap.add_argument("--range", required=True, dest="rng", metavar="RANGE")` (`scripts/override-log-prefilter.py:174`). `--help` exited 0 with `usage: ... --range RANGE` and printed 32 non-blank lines (`fcg2/help.txt`). In the config probe, a textconv driver left the output unchanged. For the `-M` and `--no-renames` split, see Claim 51. `skills/code-review/references/rubric.md:131-132` states both forms.

**Evidence:** `scripts/override-log-prefilter.py:174`, `:192-196`; `skills/code-review/references/rubric.md:131-132`; `fcg2/help.txt`; `fcg2/config-probe.txt`

---

## Claim 13: C14 "On a range of about 1,500 commits the output (484 KB) exceeds the log (469 KB)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:66`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the output and log sizes on a range 1,500 first-parent commits deep; does not establish how "1,500 commits" was counted (that range holds 4,840 commits in all).
**Legibility-target:** for-orchestrator-synthesis

`<1500th first-parent>...ec055635` printed `1048 of 1052 rows (log 469397 bytes, rows below 483914 bytes) ... 5807 changed paths, 4840 commits`.

**Evidence:** `fcg2/perf.sh`, `fcg2/perf.txt`, `fcg2/big.txt`

---

## Claim 14: "Scan: pre-filter, 357 of 1052 rows" with rows at "log line 101" (`review/q087`) and "log line 876" (`fix/q160-iteration-cap`)

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:75-82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the summary count at 3a725bde and the two log lines; does not judge the rows' "This run's treatment" cells.
**Legibility-target:** for-orchestrator-synthesis

The 3a725bde script on `ec055635...3a725bde` printed `357 of 1052 rows (log 469397 bytes, rows below 177307 bytes)`. Log line 101 is `| 2026-09-28 | \`review/q087\` | C5: Step 3.5 match rules ...` and line 876 is `| 2026-10-15 | \`fix/q160-iteration-cap\` | Step 1a's count leaves out \`docs/\`...`.

**Evidence:** `docs/reviews/override-log.md:101`, `:876`; command output in this session (cwd worktree)

---

## Claim 15: "under 10 files and 500 lines by pr-prep step 1a's count, 526 lines by `git diff --stat` without the review reports"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:88`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both counts at 3a725bde; does not establish the tech-debt row's exact threshold semantics.
**Legibility-target:** for-author

pr-prep step 1a's command (`workflows/pr-prep.md`, `git diff --numstat ... ':(top,exclude)docs/' ...`) gives 400 at 3a725bde, so the first part holds. `git diff --shortstat ec055635...3a725bde -- . ':!docs/reviews'` gives `6 files changed, 529 insertions(+), 3 deletions(-)`, which is 532 changed lines, not 526. The conclusion (over 500) stands, but the figure should read 532.

**Evidence:** `workflows/pr-prep.md` step 1a command; command output in this session (cwd worktree)

---

## Claim 16: "the log is 469,397 bytes, 1,052 rows, read whole at `skills/code-review/SKILL.md:173`" (at ec055635)

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:3`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log at ec055635 (identical at HEAD) and SKILL.md line 173 at ec055635; does not cover later log growth.
**Legibility-target:** for-orchestrator-synthesis

`wc -c` printed `469397` and `grep -c '^| 20'` printed `1052`. Line 173 of `git show ec055635:skills/code-review/SKILL.md` begins "Read `docs/reviews/override-log.md` in full **before** rendering any findings."

**Evidence:** `fcg2/log-ec.md`; `git show ec055635:skills/code-review/SKILL.md` line 173

---

## Claim 17: roadmap "line 54 ... eight token-saving Ideas filed 2026-12-09 (lines 142-149; the roadmap's intro line says seven)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `docs/roadmap.md` at ec055635; does not judge the overlap analysis.
**Legibility-target:** for-orchestrator-synthesis

`docs/roadmap.md:54` is "**Agent: pre-filter the override log instead of reading it whole** (filed 2026-12-14, triage A6)". `:140` begins "Seven token-saving Ideas, filed 2026-12-09". Lines `:142-149` hold eight "(owner, 2026-12-09, token brainstorm)" items.

**Evidence:** `git show ec055635:docs/roadmap.md` lines 54, 140, 142-149

---

## Claim 18: "Step 3.5 (was line 173) ... Line 73 and the Important Reminders bullet restate 'read on every run'"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the base revision's lines; does not cover the match-rule paraphrase beyond the three rule names.
**Legibility-target:** for-orchestrator-synthesis

At ec055635, line 73 reads "Read `docs/reviews/override-log.md` during Step 3.5 of 'Before You Begin'". The branch diff shows the Important Reminders bullet "**The override log is append-only and must be read on every run.**", and Step 3.5's three rules are at `skills/code-review/SKILL.md:175-177`.

**Evidence:** `git show ec055635:skills/code-review/SKILL.md` lines 73, 173; `skills/code-review/SKILL.md:1330-1332`

---

## Claim 19: "1,052 dated rows ... one table with no blank lines; not strictly reverse-chronological (2026-11-26 rows at the top, 2026-12-09 at the bottom). 16 rows have more than six cells ... (11 escaped, 5 bare); only the PR ref (cell 2) is read by column. Three rows hold no path-like token at all; 405 more name no path outside their PR ref"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:21`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log at ec055635 counted with HEAD's own regexes; does not establish counts under other path definitions.
**Legibility-target:** for-orchestrator-synthesis

`fcg2/counts.py` imports the script and printed `rows 1052`, `nopath 3`, `prref_only 405` and `>6 cells 16 escaped 11`. The first rows are `| 2026-11-26 |`, the last are `| 2026-12-09 |`, and awk found no blank line after the header. Only `cells[2]` is read by index (`scripts/override-log-prefilter.py:162`).

**Evidence:** `fcg2/counts.py`; `scripts/override-log-prefilter.py:149-168`

---

## Claim 20: "Step 3.5's append text is unchanged (`test/skills/code-review-assurance-contract.bats:235` still passes)"; "Both deliverables still cite matching rows or the sentinel (`test/skills/code-review-format.bats`)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:26-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three code-review contract/format suites at HEAD; does not establish live skill behaviour.
**Legibility-target:** for-orchestrator-synthesis

Line 235 is `grep -qE 'read-only with respect to the log\*\* during the run, with one exception.*Accepted-immutable' "$SKILL"`. `timeout 500 bats test/skills/code-review-format-contract.bats test/skills/code-review-assurance-contract.bats test/skills/code-review-format.bats` exited 0 with 60 `ok` and no `not ok`.

**Evidence:** `test/skills/code-review-assurance-contract.bats:230-237`; `fcg2/contract-bats.txt` (cwd worktree, exit 0, 00:59Z)

---

## Claim 21: "A. Date window ... Fails: 16 of the 30 citations below are rows from September or October"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:43`
**Type:** Reference
**Verdict:** Stale
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the denominator against the doc's own recall section; the 16 count rests on the uncommitted cases list and is not established.
**Legibility-target:** for-author

The recall section was updated to "31 citations, all counted" (`:82`) and "30 of 31 cited rows" (`:46`) when the C15 row was found (rubric A15), but this line still says "the 30 citations below". It should say 31, plus whether C15's 2026-12-09 row changes the 16.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:43`, `:46`, `:82`

---

## Claim 22: "30 of 31 cited rows"; "31 citations, all counted: 30 printed. Eight of them only by `mention`, `ident` or `subsystem`"; "8 of 31 citations were reached only by the other rules"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:44`, `:46`, `:82-84`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers internal consistency of the three statements (they agree); does not establish the tally, whose cases list is uncommitted (rubric C6/C16).
**Legibility-target:** for-orchestrator-synthesis

The doc says its "Scratch inputs (cases list, outputs) were in the session scratchpad" (`:88`). Recomputing the tally needs the 14 rubrics' citation-to-row mapping. Claim 27 confirms two individual citations.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:82-88`

---

## Claim 23: ident rule: "git's default rule: the nearest line above the hunk that starts with a letter, `_` or `$` ...; this repo sets no diff driver ... `land`, `check` and `names` ... each matched 36 to 116 rows"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:56`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the whole-word counts over the log and the absence of a `diff=` attribute or `diff.*` config in the repo; does not establish git's funcname rule beyond the fixture's bash case.
**Legibility-target:** for-orchestrator-synthesis

Whole-word `grep -cP` over the rows gave `land 36`, `check 89` and `names 116`. `.gitattributes` has no `diff=` entry and `git config --get-regexp '^diff\.'` printed nothing. The golden fixture's `do_thing` row is reached only through the hunk header (Claim 57).

**Evidence:** `fcg2/log-ec.md`; `.gitattributes`; `test/scripts/override-log-prefilter.bats:30-32`

---

## Claim 24: "`nopath`: a row with no path-like token at all (3 rows) ... (405 rows, 158 KB) ... would add about a third of the log"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:58`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers counts and bytes; does not establish recall cost.
**Legibility-target:** for-orchestrator-synthesis

`prref_only 405 bytes 157830`, and 157,830 / 469,397 = 33.6%.

**Evidence:** `fcg2/counts.py`

---

## Claim 25: Measurement table: 29eb7c4b 184 rows / 96,032 B / 20.5%; 7cbad4ec 108 / 52,866 / 11.3%; 7c60c192 262 / 133,965 / 28.5%; this branch at 7f10210e 326 / 162,531 / 34.6% (5 paths)

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:71-76`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four rows with `--range <m>^1...<m>^2 --branch <merged branch>` against today's log, on 5789b3ff, 3a725bde and 1ed1641f (identical output); does not establish the path counts' exact definition beyond `--name-only --no-renames`.
**Legibility-target:** for-orchestrator-synthesis

All three script versions printed `184 of 1052 rows (... rows below 96032 bytes) ... 19 changed paths`, `108 ... 52866 ... 17 changed paths` and `262 ... 133965 ... 66 changed paths`, and `cmp` of the row bodies matched. The 7f10210e script on `ec055635...7f10210e` gave `326 of 1052 rows (... 162531 bytes) ... 5 changed paths`. The percentages come to 20.46%, 11.26%, 28.54% and 34.63%.

**Evidence:** `fcg2/merges.sh` (exit 0) → `fcg2/merges.txt`, `fcg2/out-*.txt`

---

## Claim 26a: "At about 117k tokens for the whole log, a run reads about 39k at the median, saving about 78k"; "the c62c12bc diff, 11 paths including `scripts/build-loop.sh` and `scripts/dev-cycle.sh`: 259 rows tagged `path`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:78`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic given the stated median, and c62c12bc with the log as its branch left it; does not establish the median (Claim 26b).
**Legibility-target:** for-orchestrator-synthesis

469,397 / 4 = 117,349, 0.335 × 117k = 39,195, and the remainder is 77,805. c62c12bc with `--branch fix/cycle-readers-answers-review-fix-loop` and the log at `c62c12bc^2` printed `457 of 1005 rows ... 11 changed paths`, with 259 `L… path` lines. The path list includes both named scripts.

**Evidence:** `fcg2/c62b.txt`, `fcg2/log-c62.md`

---

## Claim 26b: "Over the 14 reviews of the recall check ...: median 33.5%, mean 31.2%, range 11.3% to 51.9%"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:78`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency with measured points (11.3% is 7cbad4ec; c62c12bc gives 49.1%, inside the range); does not establish median or mean, whose 14-case list is uncommitted.
**Legibility-target:** for-orchestrator-synthesis

Checking these figures needs the 14 merges and their branch-left logs (rubric C6/C16). Two measured points fall inside the stated range: 221,816 / 451,811 = 49.1% for c62c12bc, and the 11.3% minimum, which is 7cbad4ec.

**Evidence:** `fcg2/c62b.txt`; `fcg2/merges.txt`

---

## Claim 27: "1 not printed: `feat/run-tests-jobs` 2026-09-30 ... the 2026-12-08 test-run-resume rubric listed and marked 'Not applicable'"; "C15 ... (`override-log.md:1122`, PR ref `feat/first-open-host-tool`, 'rubric C15'), which the script prints on 29eb7c4b by `path` and `mention`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:85-86`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these two citations; does not establish the other 29.
**Legibility-target:** for-orchestrator-synthesis

`docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:96` reads ``| `feat/run-tests-jobs` / 2026-09-30 | install.sh `/proc` scan under `--jobs` | ... | Not applicable. |``. Log line 1122 is `| 2026-12-09 | \`feat/first-open-host-tool\` | Advisory names ... (architecture final #2; rubric C…`, and the HEAD script printed `L1122 path,mention` on 29eb7c4b, both with today's log and with the branch-left log.

**Evidence:** `fcg2/out-29eb7c4b-1ed1641f.txt`, `fcg2/out29b.txt`

---

## Claim 28: "over the last 40 merges the output median is 25.6% ... most of it comes from `mention` reading paths out of `docs/working/` research docs, briefs and `questions.md`, plus bare file names (`SKILL.md`) and `docs/` tokens ... Excluding those sources would bring the median to about 7% (the performance review's estimate ...)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:94`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the citation against the pass-2 performance review; does not re-run the 40-merge counterfactual.
**Legibility-target:** for-author

The review's 6.7% counterfactual is "dropping `mention` input from files under `docs/working/` and from `docs/roadmap.md`" (`performance-review-...-pass2.md:101`). It does not exclude bare file names or `docs/` tokens, which the review treats separately as a floor (`:147-149`), and the doc's source list omits `docs/roadmap.md`. The precise wording is: "excluding `mention` input from `docs/working/` and `docs/roadmap.md` would bring the median to about 7%".

**Evidence:** `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:77`, `:101`, `:147-149`

---

## Claim 29: "The installed skill reaches the script at `~/.claude/scripts/` (a link to the root-owned `/opt/claude-workflows/scripts`) ... until then the missing file exits non-zero and Step 3.5 reads the log in full."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:95`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 7.
**Legibility-target:** for-orchestrator-synthesis

The evidence is the same as Claim 7: a node-owned symlink to a `root root dr-xr-xr-x` directory, and the file is absent.

**Evidence:** shell output in this session; `skills/code-review/SKILL.md:173`

---

## Claim 30: "`git diff A...B` and `git rev-list A...B` differ: rev-list needs `--right-only`"; "The default `git diff` hunk header names a function only when the hunk starts below its definition line; a definition inside the context lines is seen only if that line changed."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:98-99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers git's documented semantics and the script's handling; does not test a diverged-base range.
**Legibility-target:** for-orchestrator-synthesis

The handling is `side = ["--right-only"] if "..." in args.rng else []` (`scripts/override-log-prefilter.py:198`). Context lines (leading space) reach the `else: continue` branch at `:97-98`, so a definition in context is never parsed. `git rev-list A...B` is the symmetric difference.

**Evidence:** `scripts/override-log-prefilter.py:90-101`, `:197-199`

---

## Claim 31a: "405 of today's 1,052 rows are like that (about 145 mention a fact-check and 48 a commit message, with overlap ...)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:103`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts with a `fact-check|Fact-check` and a case-insensitive `commit message` regex; does not establish the "many are ordinary Consider-tier" characterisation.
**Legibility-target:** for-orchestrator-synthesis

The script printed ` fact-check 143` and ` commit message 48` over the 405 rows.

**Evidence:** `fcg2/counts.py`

---

## Claim 31b: "Tentative pick: [1], because the recall check (29 of 30 cited rows printed, none of the 29 by `nopath`) is the only measurement there is"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:103`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the doc's corrected recall section; does not establish the tally itself (Claim 22).
**Legibility-target:** for-author

The recall section now says "31 citations, all counted: 30 printed" (`:82-84`) after the C15 correction (rubric A15, 1ed1641f message "30 of 31 printed"). This sentence keeps the earlier "29 of 30". It should read "30 of 31 cited rows printed, none of the 30 by `nopath`", if that still holds for C15's row, which printed by `path,mention` (Claim 27).

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:82-86`, `:103`

---

## Claim 32: "[2] ... about 158 KB (40k tokens) more per run | the saving falls from about two thirds to about a third"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:108`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the byte/token arithmetic; does not establish overlap between these rows and rows already printed by other rules.
**Legibility-target:** for-orchestrator-synthesis

157,830 B / 4 ≈ 39.5k tokens. At the stated 33.5% median read, adding at most 33.6% of the log leaves a saving of about 33%.

**Evidence:** `fcg2/counts.py`

---

## Claim 33: "Step 3.5 ... runs this instead of reading the log whole; it never writes the log."

**Location:** `scripts/override-log-prefilter.py:4-5`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's file operations (one read-mode `open`); does not cover what Step 3.5's caller does.
**Legibility-target:** for-orchestrator-synthesis

The only `open` is `with open(log_path, encoding="utf-8") as fh:` (`:125`), in read mode. The golden bats case checks that `git hash-object` is unchanged, and it passes.

**Evidence:** `scripts/override-log-prefilter.py:123-128`; `test/scripts/override-log-prefilter.bats:72-78`; `fcg2/bats.txt`

---

## Claim 34: "Each row printed is verbatim after `L<line> <rules> `."

**Location:** `scripts/override-log-prefilter.py:9`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the output line format; does not cover the header lines.
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:211
out = [f"L{n} {','.join(tags)} {row}" for n, row, tags in tagged if tags]
```

The golden expected block matches this format.

**Evidence:** `scripts/override-log-prefilter.py:209-220`; `fcg2/bats.txt`

---

## Claim 35: "path  names a changed file (a rename as both names), a trailing part of its path or a directory holding it"

**Location:** `scripts/override-log-prefilter.py:10-11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `names_any(tokens, paths)` and `--no-renames` names; does not cover tokens the `PATH_RE` misses (e.g. names without a listed extension and no slash).
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:119-120
return any(p == b or p.endswith("/" + b) or p.startswith(b + "/")
           for b in (t.rstrip("/") for t in tokens) if b for p in paths)
```

Golden rows L11 (full path) and L12 (`tool.sh:9`) are tagged `path`. In the rename probe the old name `scripts/other.sh` row was tagged `path`.

**Evidence:** `scripts/override-log-prefilter.py:117-120`, `:154-155`; `fcg2/config-probe.txt`; `fcg2/bats.txt`

---

## Claim 36: "subsystem  names a file in a changed file's directory (the category rule), other than directly in docs/working/, its briefs/ or docs/reviews/"

**Location:** `scripts/override-log-prefilter.py:12-13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tokens that carry a slash, whose `dirname` is a changed file's directory; does not establish that bare file names (no slash) or files in the repository root count (they do not: `- {""}`), nor that a row tagged `path` also gets `subsystem` (it is an `elif`).
**Legibility-target:** for-orchestrator-synthesis

```python
# scripts/override-log-prefilter.py:156
elif any("/" in t.rstrip("/") and os.path.dirname(t) in dirs for t in tokens):
```

The directory set is `dirs = {os.path.dirname(p) for p in paths} - RECORD_DIRS - {""}` (`:204`). In the golden case, L13 (`scripts/other.sh`) is `subsystem` and L19 (`docs/working/other.md`) is dropped.

**Evidence:** `scripts/override-log-prefilter.py:39`, `:156-157`, `:204`; `fcg2/bats.txt`

---

## Claim 37: "mention  names a path a changed line names, outside docs/reviews/"

**Location:** `scripts/override-log-prefilter.py:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `+`/`-` lines of files not under `docs/reviews/`, minus the changed paths themselves; does not include hunk-header text as a mention source.
**Legibility-target:** for-orchestrator-synthesis

The changed-line branch is `elif line[:1] in ("+", "-"): text = line[1:]; if not review_record: mentions |= ...` (`:93-96`), followed by `mentions -= paths` (`:201`). Golden L15 (`hooks/guard.py`, from a `++ ` research line) is `mention`, and L20 (`far/away.sh`, named only in `docs/reviews/rubric.md`) is dropped.

**Evidence:** `scripts/override-log-prefilter.py:84-96`, `:200-201`; `fcg2/bats.txt`

---

## Claim 38: "ident  names a distinctive name (with _, -, a digit or inner capital) from a code file: defined or a snake/SCREAMING_CASE word on a changed line, or in a hunk header (git's funcname line, or a diff driver's; not always the enclosing function)"

**Location:** `scripts/override-log-prefilter.py:15-18`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the extraction (`NAME_RES` on changed lines and hunk-header text of non-prose files) and the `distinctive` filter; does not cover diff-driver behaviour beyond the probes.
**Legibility-target:** for-author

The mechanism holds: golden L14 `do_thing` is reached only through the hunk header, the plain word `check` row is dropped, and `MY_CONST_VAL` on a `.sh` changed line is `ident` in the probe. But `distinctive` also requires length ≥ 4 and excludes six common names:

```python
# scripts/override-log-prefilter.py:109-110
return (len(name) >= 4 and name not in COMMON_IDENTS
        and bool(re.search(r"[_\-0-9]|.[A-Z]", name)))
```

The header's definition of "distinctive" leaves out both qualifiers, so `a_b` or `setup_file` would not be used although the header implies they are. The precise version adds "4+ characters, not setup/teardown/main/usage".

**Evidence:** `scripts/override-log-prefilter.py:47-54`, `:99-110`; `fcg2/bats.txt`; `fcg2/config-probe.txt`

---

## Claim 39: "branch  has the branch under review as its PR ref"; "commit  names a commit in the range"

**Location:** `scripts/override-log-prefilter.py:19-20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers PR-ref cell equality (backticks stripped) and 7–40-hex lowercase prefixes; does not cover uppercase SHAs.
**Legibility-target:** for-orchestrator-synthesis

The checks are `cells[2].strip().strip("`") == branch` (`:162`) and `c.startswith(sha) for sha in SHA_RE.findall(row) for c in commits` (`:164`). Golden L16 is `branch` and L17 is `commit`. With `--branch other`, L16 is absent and L17 is still printed (bats case 2).

**Evidence:** `scripts/override-log-prefilter.py:46`, `:162-165`; `test/scripts/override-log-prefilter.bats:100-107`; `fcg2/bats.txt`

---

## Claim 40: "nopath  holds no path-like token. A row whose only path is its PR ref (405 of 1052 on 2026-12-14) is reached by the other rules or not at all"

**Location:** `scripts/override-log-prefilter.py:21-23`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `if not tokens` and the 405 count; does not establish the recall cost.
**Legibility-target:** for-orchestrator-synthesis

The check is `if not tokens: tags.append("nopath")` (`:166-167`). There are 3 such rows, and the PR-ref-only count is 405 (Claim 19). Bats case 3 shows only L18 `nopath` printed on an unrelated diff.

**Evidence:** `scripts/override-log-prefilter.py:152`, `:166-167`; `fcg2/counts.py`; `fcg2/bats.txt`

---

## Claim 41: "Exit 0: a `#` summary line (and `# no row reaches...` if none), the table header, the rows; --help also exits 0."

**Location:** `scripts/override-log-prefilter.py:24-25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stdout layout and `--help`; does not cover output when stdout is a closed pipe (a BrokenPipeError traceback and exit 1 were observed when piping to `head`, which Step 3.5 forbids).
**Legibility-target:** for-orchestrator-synthesis

The summary is printed at `:213-216`, then `if not out: print("# no row reaches this diff by any rule")`, then the body. `--help` exits 0 via `if exc.code == 0: return 0` (`:180-181`). The probe `fcg2/ff.txt` shows the "no row reaches" line, and `fcg2/help.txt` shows exit 0.

**Evidence:** `scripts/override-log-prefilter.py:171-220`; `fcg2/ff.txt`; `fcg2/help.txt`

---

## Claim 42: "Exit 2 (bad arguments or range, git failed, an empty diff, an unreadable log, a table line above the header, an undated table line): a stderr line names the gap; the caller reads the log in full, as on exit 1 (a crash)."

**Location:** `scripts/override-log-prefilter.py:25-28`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed case plus two unlisted ones that also exit 2 (no `## Entries` heading, no `| Date |` header) and a non-blank prose line after the header; does not establish caller behaviour beyond SKILL.md's text.
**Legibility-target:** for-orchestrator-synthesis

Bats cases 5 and 6 each assert exit 2, empty stdout and a named stderr line for an empty diff, `nosuchref`, an option-like range, a one-revision range, no arguments, a missing log, a headless log, a tableless log, non-UTF-8, ` |2026-1-1|` above the header, and an undated row. All pass. A git failure from config (`diff.orderFile=/nonexistent`) also exited 2 in the probe.

**Evidence:** `scripts/override-log-prefilter.py:123-146`, `:177-208`; `test/scripts/override-log-prefilter.bats:129-163`; `fcg2/bats.txt`; `fcg2/config-probe.txt`

---

## Claim 43a: (1ed1641f fixes, and the comment "Diff config is input: fixed prefixes, no textconv, all text") checkout git config and attributes do not change what is read

**Location:** `scripts/override-log-prefilter.py:194-196`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 19 settings probed via `GIT_CONFIG_COUNT` in a throwaway repo: diff.noprefix, diff.mnemonicPrefix, diff.renames=false, core.quotepath (non-ASCII spaced name), color.ui/color.diff=always, diff.foo.textconv, diff.foo.binary, diff.external, `-diff` and `binary` attributes, diff.relative, diff.suppressBlankEmpty, diff.wsErrorHighlight, diff.colorMoved with color.ui, diff.context=0, diff.interHunkContext, diff.algorithm, and diff.orderFile (git failure → exit 2); does not cover a diff driver's `xfuncname` (rubric C12, Won't-Fix).
**Legibility-target:** for-orchestrator-synthesis

All 18 non-failing settings printed the same six rows as the baseline: `path`, `ident` (hunk header), `mention`, `ident` (SCREAMING_CASE), `path` (old rename name) and `subsystem`. All exited 0.

**Evidence:** `fcg2/probe_config.sh` run as `timeout 120 bash probe_config.sh "$D" <worktree>/scripts/override-log-prefilter.py` (cwd `fcg2/`, exit 0); `fcg2/config-probe.txt`

---

## Claim 43b: "Unread input is never 'no rows' (FP-070, FP-120)."

**Location:** `scripts/override-log-prefilter.py:28`
**Type:** Invariant / Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the content-diff tokenisation by `str.splitlines()`; does not establish frequency in this repo, and does not cover the log side, where the same split makes a non-dated fragment and so fails closed (exit 2).
**Legibility-target:** for-author

`diff_facts` splits the diff with `for line in diff_text.splitlines():` (`:80`). Python's `splitlines` also breaks on `\f`, `\v`, `\x1c`–`\x1e`, `\x85`, U+2028 and U+2029. The subprocess's universal-newline decoding at `:64-65` turns a lone `\r` into a break as well. The text after such a character becomes a "line" with no `+`/`-` prefix and reaches `else: continue` (`:97-98`), so its paths and names are never read. In a throwaway repo, a `.py` changed line `x = 1\fMY_CONST_VAL = 2  # see lib/far.sh` printed:

```
# override-log-prefilter: 0 of 3 rows (...); range main...HEAD, 2 changed paths, 1 commits, branch feat/f
# no row reaches this diff by any rule
exit 0
```

The control, with a space in place of `\f`, printed `2 of 3 rows` (`L5 ident`, `L6 mention`). A form feed is ordinary in some source files (page breaks), so this is not only a hostile-author case. It belongs to the same exit-0-loss family as rubric R5, which fixed line-start header confusion but not line splitting. A fragment that begins `diff --git ` would also reset `prose`/`in_hunk` mid-file.

**Evidence:** `scripts/override-log-prefilter.py:62-71`, `:74-102`; `fcg2/ff.sh` (cwd `fcg2/`, exit 0) → `fcg2/ff.txt`; `fcg2/ff-control.sh` → `fcg2/ff-control.txt`

---

## Claim 44: comments "A path: a token with a slash, or a bare file name with a known extension." and "Definitions in python, bash and bats, and snake_case or SCREAMING_CASE words."

**Location:** `scripts/override-log-prefilter.py:43`, `:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the regex shapes; does not cover edge tokens (e.g. `~` paths).
**Legibility-target:** for-orchestrator-synthesis

`PATH_RE` alternates `(?:[\w.~-]+/)+[\w.-]*` with `[\w.-]+\.(?:sh|py|md|...)` (`:44-45`). `NAME_RES` holds `def|class`, `function`, `name() {` and an underscore-word regex (`:48-51`).

**Evidence:** `scripts/override-log-prefilter.py:42-51`

---

## Claim 45: diff_facts docstring "Paths the changed lines name, and identifiers (from code files only: names defined, and snake_case words). Changed paths come from --name-only, which also lists binary, mode-only and quoted names."

**Location:** `scripts/override-log-prefilter.py:75-77`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the returned sets and `--name-only -z`; idents also come from hunk headers (stated in the module header, not here); does not cover mode-only changes by test.
**Legibility-target:** for-orchestrator-synthesis

The idents loop is `if not prose: idents.update(...)` (`:99-101`), and the path list comes from `git(["diff", "--name-only", "-z", "--no-renames", ...])` (`:192`). Bats case 4 (binary and rename) passes.

**Evidence:** `scripts/override-log-prefilter.py:74-102`, `:192-193`; `fcg2/bats.txt`

---

## Claim 46: `# file header, not "-- x"`

**Location:** `scripts/override-log-prefilter.py:84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 5.
**Legibility-target:** for-orchestrator-synthesis

See Claim 5. The `nohunk` variant fails the golden case, whose fixture line starts `++ ` (`test/scripts/override-log-prefilter.bats:33-34`).

**Evidence:** `fcg2/variants.txt`

---

## Claim 47: distinctive docstring "Plain words such as `land` or `check` name functions here too, but each matches dozens of rows' prose, so a name needs _, -, a digit or an inner capital."

**Location:** `scripts/override-log-prefilter.py:106-108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and the regex test; the length and common-name filters are noted in Claim 38.
**Legibility-target:** for-orchestrator-synthesis

`land 36` and `check 89` whole-word rows. The test is `re.search(r"[_\-0-9]|.[A-Z]", name)` (`:110`).

**Evidence:** `scripts/override-log-prefilter.py:105-110`; `fcg2/log-ec.md`

---

## Claim 48: names_any docstring "A token is one of paths, a trailing part of one, or a directory of one."

**Location:** `scripts/override-log-prefilter.py:118`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three predicates; "trailing part" is on a `/` boundary.
**Legibility-target:** for-orchestrator-synthesis

The implementation is the code quoted in Claim 35 (`:119-120`).

**Evidence:** `scripts/override-log-prefilter.py:117-120`

---

## Claim 49: `# any table line, dated or not` (above the header)

**Location:** `scripts/override-log-prefilter.py:137`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 6.
**Legibility-target:** for-orchestrator-synthesis

See Claim 6.

**Evidence:** `scripts/override-log-prefilter.py:137-138`; `fcg2/variants.txt`

---

## Claim 50: `idents & set(re.findall(r"[\w-]+", row))  # whole-word match, one pass per row` equals the previous `(?<![\w-])` + ident + `(?![\w-])` regex

**Location:** `scripts/override-log-prefilter.py:160`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers idents made only of `[\w-]` characters, which is every `NAME_RES` capture; does not hold for an ident with other characters (none can be produced).
**Legibility-target:** for-orchestrator-synthesis

A randomized comparison of 200,000 (row, ident) pairs over the alphabet `ab_-1Zé/.\` |` gave `mismatches 0`. The three measured merges give identical row bodies on 5789b3ff, the old regex, and on 3a725bde/1ed1641f, the token set.

**Evidence:** `fcg2/equiv.py` (`timeout 120 python3 -I equiv.py`, cwd `fcg2/`, exit 0); `fcg2/merges.txt`

---

## Claim 51: "`--no-renames`: a renamed file is its old and its new path." and "-M: a move is no edit."

**Location:** `scripts/override-log-prefilter.py:191`, `:194`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--name-only` listing both names, and a pure move contributing no changed lines; does not cover copies (`-C` is not passed).
**Legibility-target:** for-orchestrator-synthesis

Bats case 4 asserts `3 changed paths` (old name, new name, blob) and `L13 path` for the old name. It passes, and it also holds under `diff.renames=false` (`fcg2/config-probe.txt`). On a `scripts/` directory move, `-M` gave 304 rows against 654 without it (Claim 8a).

**Evidence:** `scripts/override-log-prefilter.py:191-196`; `test/scripts/override-log-prefilter.bats:119-127`; `fcg2/move.txt`

---

## Claim 52: "A...B lists both sides' commits unless asked for the right side only."

**Location:** `scripts/override-log-prefilter.py:197`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers git rev-list's symmetric-difference semantics; the bats fixture has no base-side commits, so it does not exercise the difference.
**Legibility-target:** for-orchestrator-synthesis

The handling is `side = ["--right-only"] if "..." in args.rng else []` (`:198`).

**Evidence:** `scripts/override-log-prefilter.py:197-199`

---

## Claim 53: "Scan `docs/reviews/override-log.md` during Step 3.5 ... (through its pre-filter script)"

**Location:** `skills/code-review/SKILL.md:73`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the default path; Step 3.5's full-read fallback is the stated exception at `:173`, not restated here.
**Legibility-target:** for-orchestrator-synthesis

`:173` describes running the pre-filter and the full-read fallback.

**Evidence:** `skills/code-review/SKILL.md:73`, `:173`

---

## Claim 54: Step 3.5 paragraph: installed copy `python3 ~/.claude/scripts/override-log-prefilter.py --range <scope> --branch <branch under review>`, the output description, and fallback when not a git range, on non-zero exit, or when the first line is not the `# override-log-prefilter:` summary; "a missing installed copy fails the same way"; the two Scan forms

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the paragraph against the script's flags, output, exit codes and the installed path on this host; does not establish model compliance at review time.
**Legibility-target:** for-orchestrator-synthesis

The flags exist (`:174-176`). The first stdout line is `# override-log-prefilter: N of M rows ...` (`:213`), and the "no row reaches" line comes next when there is none. Every error path exits 2 with empty stdout (bats `refuses`). A missing file under `python3` exits 2. `<sha>..HEAD` works with two dots (bats case 2). The rule summary in parentheses matches the seven tags.

**Evidence:** `skills/code-review/SKILL.md:173`; `scripts/override-log-prefilter.py:171-220`; `fcg2/bats.txt`

---

## Claim 55: Important Reminders "Step 3.5 reads `docs/reviews/override-log.md` before any findings are rendered (the rows its pre-filter prints, or the whole file when the pre-filter cannot run)"

**Location:** `skills/code-review/SKILL.md:1330-1332`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with `:173` (a non-range scope is read whole, which falls under "cannot run").
**Legibility-target:** for-orchestrator-synthesis

The bullet matches `:173`'s two modes.

**Evidence:** `skills/code-review/SKILL.md:173`, `:1330-1332`

---

## Claim 56: rubric.md "Scan: pre-filter, 41 of 1052 rows" example and "The `Scan:` line stays either way and has exactly two forms: `Scan: pre-filter, <N> of <M> rows` from its summary line, or `Scan: full read (<its stderr line, or the scope>)`"

**Location:** `skills/code-review/references/rubric.md:120`, `:131-132`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with SKILL.md `:173`, the script's summary format and the golden fixture; there is no contract test for `Scan:` (rubric C13).
**Legibility-target:** for-orchestrator-synthesis

The script prints `{len(out)} of {len(rows)} rows` (`:213`), and SKILL.md gives the same two forms. `test/skills/code-review/rubric-current-format.md:48` carries `Scan: pre-filter, 41 of 1052 rows`. The format-contract suite and build-loop-check's `rubric_parse` case pass on the fixture.

**Evidence:** `skills/code-review/references/rubric.md:118-132`; `fcg2/contract-bats.txt`; `fcg2/blc.txt`

---

## Claim 57: bats header, test names and comments ("the golden case pins each rule's kept and dropped rows; the refusals exit 2. Nothing networked runs."; "do_thing's body changes below its own line, so only the hunk header names it; check() is new, a plain word the ident rule must not use."; "A changed line starting '++ ' is content"; "One row per rule, then rows each rule must drop"; "Checkout diff config (noprefix, a -diff attribute) must not change what is read."; "Each refusal exits 2 with nothing on stdout and a stderr line naming the gap"; the six test names)

**Location:** `test/scripts/override-log-prefilter.bats:4-5`, `:30-34`, `:41`, `:70-163`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name and comment against its assertions, and the fixes it pins (variants fail without them); does not establish coverage of mode-only or quoted-name changes.
**Legibility-target:** for-orchestrator-synthesis

All 6 cases pass at HEAD. The golden case's expected block keeps L11–L18 and drops L19–L22, and L14 `do_thing` is tagged `ident` only, through the hunk header, because `research.md` is prose. `refuses()` asserts status 2, empty stdout and an `override-log-prefilter: ...` stderr line (`:131-137`). Only `git` and `python3` run. Removing `--text` or the `in_hunk` guard fails the golden case.

**Evidence:** `test/scripts/override-log-prefilter.bats:1-163`; `timeout 300 bats test/scripts/override-log-prefilter.bats` (cwd worktree, exit 0, 00:57Z) → `fcg2/bats.txt`; `fcg2/variants.txt`

---

## Claim 58: golden fixture line "Scan: pre-filter, 41 of 1052 rows"

**Location:** `test/skills/code-review/rubric-current-format.md:48`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the fixture matches rubric.md's template line and its consumers pass; does not establish a test that reads the `Scan:` line.
**Legibility-target:** for-orchestrator-synthesis

It is identical to `skills/code-review/references/rubric.md:120`. `code-review-format-contract.bats` (FIXTURE) and build-loop-check's `rubric_parse` case pass.

**Evidence:** `test/skills/code-review-format-contract.bats:18`; `fcg2/contract-bats.txt`; `fcg2/blc.txt`

---

## Claim 59: commit 0ec43acb "Path A on the filter design (option D); the indexed weak tier (E) is left as a follow-up that needs a live recall check."

**Location:** commit 0ec43acb
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the research doc; does not re-judge the decision.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/research-2026-12-14-override-log-prefilter.md:46-49` reads "D. ... (chosen)" and "E is the follow-up ... it needs a live recall check first."

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:37-49`

---

## Claim 60: commit 7f10210e "Same selection on the measured diffs (184 of 1052 rows on 29eb7c4b); refusal cases table-driven through one helper; step 1a count 399."

**Location:** commit 7f10210e
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 29eb7c4b and the step 1a count at 7f10210e; "same selection" against b94b69ca was not re-run.
**Legibility-target:** for-orchestrator-synthesis

The 7f10210e script on 29eb7c4b printed `184 of 1052 rows`. pr-prep step 1a's command at 7f10210e gives `399`. The `refuses()` helper exists in the bats file.

**Evidence:** `fcg2/out29-7f10.txt`; step 1a command output in this session

---

## Claim 61: commit 5789b3ff (fixed prefixes and `--no-textconv`; misplaced dated row and range without ".." refused with bats cases; installed copy; summary-first check; `--help` prints the whole header; fixture carries Scan; counts 405 / 259)

**Location:** commit 5789b3ff
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet at 5789b3ff (its bats passes 6/6, and its golden fails on 437f11fe because of noprefix); does not cover statements later reworded at HEAD.
**Legibility-target:** for-orchestrator-synthesis

5789b3ff passes its own 6 bats cases, and the 437f11fe script fails cases 1, 5 and 6 under them. See Claims 3, 19 and 26a for the counts. `--help` uses `description=__doc__` with `RawDescriptionHelpFormatter`.

**Evidence:** `fcg2/variants.txt`; `fcg2/counts.py`; `fcg2/c62b.txt`

---

## Claim 62a: commit 3a725bde "A [\w-]+ token set per row is the same whole-word match. The content diff uses -M so a moved file's lines are not changed lines (changed paths still list both names). The three measured merges give the same rows and bytes as before."

**Location:** commit 3a725bde
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three merges (identical summary lines and `cmp`-equal bodies against 5789b3ff) and the equivalence; does not cover diffs with renames, where `-M` intentionally changes rows.
**Legibility-target:** for-orchestrator-synthesis

`fcg2/merges.txt` shows `5789=3a72 rows` for all three merges.

**Evidence:** `fcg2/merges.txt`; `fcg2/equiv.py`

---

## Claim 62b: commit 3a725bde "past Python's 512-pattern cache a large diff took 45 s to minutes"

**Location:** commit 3a725bde
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 512 cache size and a 12.4 s run at 520 idents; does not reproduce 45 s or "minutes".
**Legibility-target:** for-orchestrator-synthesis

Same evidence as Claim 8b. The slow path is real (40× slower than HEAD at 520 idents) and the scripts/ move took 50.5 s, but the specific 45 s figure is host-dependent and its raw run was not committed.

**Evidence:** `fcg2/perf.txt`; `fcg2/move.txt`

---

## Claim 63: commit 1ed1641f (a binary/-diff attribute or `diff.<driver>.binary` made the content diff print "Binary files differ", fixed by `--text`; "-- "/"++ " lines taken for headers, fixed by parsing headers only before the first hunk; golden test pins both, each failing without its fix; any table line above the header refused; Step 3.5 passes --branch; rubric.md states the two Scan forms; C15 recall row: 30 of 31 printed; 48 commit-message rows)

**Location:** commit 1ed1641f
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed fix and count; the "30 of 31" figure is the doc's own tally (Claim 22), and the message does not claim the open-question sentence was updated (it was not; Claim 31b).
**Legibility-target:** for-orchestrator-synthesis

The 3a725bde script dropped to `4 of 6 rows` under a binary driver and under `-diff`, and HEAD prints 6. The `notext` and `nohunk` variants each fail the golden case. Claims 6, 9, 31a and 56 cover the other points. The rubric-A10 sentence "a `scripts/` directory move now finishes in seconds", which the brief attributes to this commit, is in rubric A10, not in this message (Claim 8a).

**Evidence:** `fcg2/variants.txt`; `fcg2/old-minus.txt`; `fcg2/config-probe.txt`; `fcg2/counts.py`

---

## Claims Requiring Attention

### Incorrect
- **Claim 43b** (`scripts/override-log-prefilter.py:28`, `:80`): "Unread input is never 'no rows'" fails on content tokenisation. `str.splitlines()`, plus universal-newline `\r`, cuts a changed line at `\f`/`\v`/`\x1c-\x1e`/`\x85`/U+2028/U+2029, and the tail is never read. A `.py` line `x = 1\fMY_CONST_VAL = 2 # see lib/far.sh` gave "0 of 3 rows", exit 0, where the control gives 2. Fix: split the diff on `\n` only (`diff_text.split("\n")`, with `newline=""`-style decoding in `git()`), and add a bats line with a form feed.

### Stale
- **Claim 21** (`docs/working/research-2026-12-14-override-log-prefilter.md:43`): "16 of the 30 citations below". The recall section now has 31.
- **Claim 31b** (`docs/working/research-2026-12-14-override-log-prefilter.md:103`): "29 of 30 cited rows printed, none of the 29 by `nopath`". The doc now says 30 of 31.

### Mostly Accurate
- **Claim 1** (`docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:18`): R1's finding text still says 408 rows. The count is 405, as A12 records.
- **Claim 15** (`docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:88`): "526 lines by `git diff --stat`". The count at 3a725bde is 532 (529+, 3-).
- **Claim 28** (`docs/working/research-2026-12-14-override-log-prefilter.md:94`): the "about 7%" counterfactual excludes `mention` input from `docs/working/` and `docs/roadmap.md` only, not bare file names or `docs/` tokens.
- **Claim 38** (`scripts/override-log-prefilter.py:15-18`): "distinctive" also requires 4+ characters and excludes setup/teardown/setup_file/teardown_file/main/usage, which the header leaves out.

### Unverifiable
- **Claim 8b** (rubric `:39`): "520 idents took 45 s". 12.4 s was measured here; the original raw run is uncommitted.
- **Claim 22** (research `:44`, `:46`, `:82-84`): the 30-of-31 recall tally needs the uncommitted cases list.
- **Claim 26b** (research `:78`): the 14-review median/mean/range needs the same list.
- **Claim 62b** (commit 3a725bde): "45 s to minutes" is host-dependent timing, not reproduced.

---

## Goal-Alignment Note

The PR's goal: Step 3.5 reads only the rows the pre-filter ties to the diff, and under constraint H2 never reports "no rows" for input it did not read. All five fixes from the previous final pass hold under execution: `--text`, headers parsed only before a hunk, any `|` line above the header refused, `--branch` in Step 3.5, and the two `Scan:` forms. Nineteen checkout git-config and attribute settings leave the output unchanged or exit 2.

One residual exit-0 loss of the R5 family remains (Claim 43b). `splitlines()` cuts changed lines at form feeds and other Unicode line boundaries, so names and paths after them are silently dropped. That breaks H2's "never 'no rows' for unread input" on ordinary, not only hostile, input.

The remaining findings are documentation drift: two stale recall denominators in the research doc, the rubric's 408 and 526 figures, the 7% attribution, and two qualifiers missing from the ident header. None of them changes what the script prints.
