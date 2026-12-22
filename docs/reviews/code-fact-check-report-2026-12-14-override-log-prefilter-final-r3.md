Commit: 3a725bde
# Code Fact-Check Report

**Replication:** k=3 replicate (final pass)
**Repository:** /workspace/.worktrees/wt-2026-12-14-override-log-prefilter (claude-workflows)
**Scope:** branch diff `ec0556357c5f899e3a90b0b3120805c1e119889f...3a725bde` (full branch): `scripts/override-log-prefilter.py`, `test/scripts/override-log-prefilter.bats`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `test/skills/code-review/rubric-current-format.md`, `docs/working/research-2026-12-14-override-log-prefilter.md`, `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md`, and the messages of the six branch commits. Review reports under `docs/reviews/` other than the rubric are records, not claims under review.
**Checked:** 2026-12-14 (executions 2026-12-15T00:38Z to 00:47Z UTC)
**Total claims checked:** 47
**Summary:** 39 verified, 1 mostly accurate, 1 stale, 4 incorrect, 2 unverifiable

Execution provenance common to every `executed` claim: cwd `/workspace/.worktrees/wt-2026-12-14-override-log-prefilter` (HEAD 3a725bde) unless a probe script says otherwise; raw output captured under `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-override-log-prefilter/fcf3/` (called `FCF3/` below); every file there starts with or sits beside a UTC timestamp (`FCF3/ts.txt` 2026-12-15T00:38:48Z for the first bats run). Python 3.11.2, git as installed in the sandbox. Probe scripts: `FCF3/probe-config.sh`, `FCF3/probe-move.sh`, `FCF3/probe-oldbats.sh`, `FCF3/fuzz_ident.py`, `FCF3/counts.py`, `FCF3/counts2.py`, `FCF3/tsonly.py`. No probe was left running (checked with `ps` before writing this report). Hallucination-pattern log read (`docs/reviews/hallucination-patterns.md`, 11 entries); no claim below matches a logged pattern, and no Incorrect verdict here is a fabricated symbol, so the log needs no new entry.

---

## Claim 1: "Fixed: paths come from `git diff --name-only -z --no-renames`; new bats case 'binary files and both sides of a rename count as changed paths' fails on 7f10210e and passes after"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:17`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the R2 status cell and the matching "a bats case that fails on the old code" line of commit 437f11fe's message; does not establish that every non-patch change kind (mode-only, submodule) is listed, only binary and rename (Claim 31 covers the rest statically).

The script now reads changed paths as the status says:

```python
# scripts/override-log-prefilter.py:193-195
        # --no-renames: a renamed file is its old and its new path.
        names = git(["diff", "--name-only", "-z", "--no-renames", args.rng, "--"], top)
        paths = set(names.split("\0")) - {""}
```

Running HEAD's bats file against 7f10210e's script (`bash FCF3/probe-oldbats.sh FCF3 <worktree>`, exit 0, 2026-12-15T00:43:08Z) gives `not ok 4 binary files and both sides of a rename count as changed paths`; against HEAD's script (`bats test/scripts/override-log-prefilter.bats`, exit 0, `FCF3/bats.txt`) it gives `ok 4`.

**Evidence:** `scripts/override-log-prefilter.py:193-195`, `test/scripts/override-log-prefilter.bats:117-125`, `FCF3/probe-oldbats.out`, `FCF3/bats.txt`

---

## Claim 2: "Fixed in 5789b3ff: content diff passes `--src-prefix=a/ --dst-prefix=b/ --no-textconv`; the golden test runs under `diff.noprefix=true` (fails on 437f11fe)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:18`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the R3 status cell: the flags, the golden test's config, and its failure on 437f11fe's script; does not establish behaviour under a `.gitattributes` diff driver (see Claim 30).

```python
# scripts/override-log-prefilter.py:196-198
        # Fixed prefixes, no textconv (diff config is input); -M: a move is no edit.
        diff = git(["diff", "--no-color", "--no-ext-diff", "--no-textconv", "-M",
                    "--src-prefix=a/", "--dst-prefix=b/", args.rng, "--"], top)
```

```bash
# test/scripts/override-log-prefilter.bats:72-74
    # diff.noprefix in the checkout's config must not change what is read.
    GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=diff.noprefix GIT_CONFIG_VALUE_0=true \
        run --separate-stderr python3 "$PF" --range main...HEAD
```

The golden test against 437f11fe's script (`bats -f golden FCF3/tree-437f11fe.*/test/scripts/override-log-prefilter.bats`, exit 1, `FCF3/oldbats-437-golden.out`) fails with "rows differ": the `L14 ident` row is missing and an extra `L21 mention` row appears, i.e. both the `a/`/`b/`-dependent ident and review-record parsing broke under `diff.noprefix`.

**Evidence:** `scripts/override-log-prefilter.py:196-198`, `test/scripts/override-log-prefilter.bats:72-95`, `FCF3/oldbats-437-golden.out`, `FCF3/probe-oldbats.out`

---

## Claim 3: "5789b3ff refuses it (exit 2) with a bats case" (a dated row above the `| Date |` header)

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:31`
**Type:** Error-handling / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a dated row between `## Entries` and the header; does not establish handling of table rows placed above the `## Entries` heading, which are outside the scanned section by design.

```python
# scripts/override-log-prefilter.py:136-140 (excerpt ends :140; enclosing read_rows() continues to :148 — read)
        if header is None:
            if line.startswith("| Date |"):
                header = (line, lines[i + 1] if i + 1 < len(lines) else "")
            elif ROW_RE.match(line):
                raise PrefilterError(f"{log_path}:{i + 1} is a row above the table header")
```

HEAD's bats case 6 (`refuses "d.md:2 is a row above the table header"`) passes (`FCF3/bats.txt`); against 7f10210e's and 437f11fe's scripts it fails with `exit 0, want 2: ... 0 of 0 rows` (`FCF3/probe-oldbats.out`).

**Evidence:** `scripts/override-log-prefilter.py:125-148`, `test/scripts/override-log-prefilter.bats:157-158`, `FCF3/bats.txt`, `FCF3/probe-oldbats.out`

---

## Claim 4: "5789b3ff calls `~/.claude/scripts/override-log-prefilter.py` (the root-owned image copy). Until an image ships it, the missing file exits non-zero and the skill reads in full."

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:32`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the path in SKILL.md, the link target and its ownership in this container, and the missing-file exit; does not establish the image build that will install the script.

`skills/code-review/SKILL.md:173` names `python3 ~/.claude/scripts/override-log-prefilter.py --range <scope>`. `readlink -f /home/node/.claude/scripts` prints `/opt/claude-workflows/scripts`, which is `dr-xr-xr-x ... root root` and holds no `prefilter` file (`FCF3/installed.out`). `timeout 30 python3 /home/node/.claude/scripts/override-log-prefilter.py --range main...HEAD` exited 2 with empty stdout and stderr `python3: can't open file '/home/node/.claude/scripts/override-log-prefilter.py': [Errno 2] No such file or directory` (`FCF3/missing.err`), so both of Step 3.5's fallback conditions (non-zero exit, first line not the summary) fire.

**Evidence:** `skills/code-review/SKILL.md:173`, `FCF3/installed.out`, `FCF3/missing.err`, `FCF3/missing.out`

---

## Claim 5: "One `[\w-]+` token set per row, the same match; a `scripts/` directory move now finishes in seconds."

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:35`
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers equivalence of the new ident test to 5789b3ff's per-ident regex and the run time of a whole-`scripts/` move; does not reproduce the finding's exact "520 idents took 45 s" figure (an 864-ident set took 58.7 s under the old test, which is consistent).

```python
# scripts/override-log-prefilter.py:162-163
    if idents & set(re.findall(r"[\w-]+", row)):  # whole-word match, one pass per row
        tags.append("ident")
```

5789b3ff's line was `if any(re.search(r"(?<![\w-])" + re.escape(n) + r"(?![\w-])", row) for n in idents):` (`diff FCF3/pf-5789b3ff.py scripts/override-log-prefilter.py`). Every name `NAME_RES` can yield is `[\w-]+` (`scripts/override-log-prefilter.py:48-53`), so a bounded occurrence equals a maximal `[\w-]+` token. Fuzz (`python3 -I FCF3/fuzz_ident.py ...`, exit 0, `FCF3/fuzz.out`): `fuzz mismatches: 0` over 200,000 random rows, `NAME_RES yields outside [\w-]+: 0`. Move probe (`bash FCF3/probe-move.sh`, exit 0, 2026-12-15T00:40:08Z, `FCF3/probe-move.out`): 38 files moved, HEAD script `exit 0 216ms`, 5789b3ff script `exit 0 40994ms`. Isolating the matcher on the old `--no-renames` diff's 864 idents (`FCF3/tsonly.out`): token set 0.03 s, old regex 58.70 s, same 344 rows.

**Evidence:** `scripts/override-log-prefilter.py:48-53`, `:162-163`, `FCF3/fuzz.out`, `FCF3/probe-move.out`, `FCF3/tsonly.out`

---

## Claim 6: "excluding them would cut the median output from 25.6% to 6.7%"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:36`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with the cited pass-2 performance review; does not re-run the 40-merge measurement.

The performance review says: "Counterfactual over the same 40 merges: dropping `mention` input from files under `docs/working/` and from `docs/roadmap.md` cuts the median from 25.6% to 6.7%" (`docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:101`).

**Evidence:** `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:17`, `:101`

---

## Claim 7: "a range without `..` is now refused with a bats case"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:37`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers ranges with no `..` and ranges starting with `-`; does not establish that every string containing `..` is a valid range (git then fails and exits 2 via `git()`).

```python
# scripts/override-log-prefilter.py:187-188
        if args.rng.startswith("-") or ".." not in args.rng:
            raise PrefilterError(f"range {args.rng!r} is not A..B or A...B")
```

Bats case 5 runs `refuses "is not A..B or A...B" --range HEAD~1` and passes (`FCF3/bats.txt`).

**Evidence:** `scripts/override-log-prefilter.py:186-188`, `test/scripts/override-log-prefilter.bats:137-145`, `FCF3/bats.txt`

---

## Claim 8: "`--help` exit 0 and an unexpected error's exit 1 were undocumented" — Status "Fixed (documented)"

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:47`
**Type:** Staleness / Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the documentation the status names still exists at HEAD; does not judge whether it should.

437f11fe added the line `"no rows" (FP-070, FP-120). --help exits 0; an unexpected error exits 1.` to the script header (`git show 437f11fe:scripts/override-log-prefilter.py`, header line 31). `git log --format=%h -S"unexpected error exits 1" -- scripts/override-log-prefilter.py` lists 5789b3ff and 437f11fe (`FCF3/c3-pickaxe.out`): 5789b3ff removed it. HEAD's header ends at the exit-2 list:

```text
# scripts/override-log-prefilter.py:25-28
Exit 0: a `#` summary line, the table header, the rows. Exit 2 (bad arguments
or range, git failed, an empty diff, an unreadable log, a row above the table
header, an undated table line): a stderr line names the gap; the caller reads
the log in full. Unread input is never "no rows" (FP-070, FP-120).
```

No file in scope mentions `--help`'s exit or exit 1 (paraphrased — no quote available because the claim covers absence: `grep -n -i "exit 1\|help"` over the script, SKILL.md and the research doc finds only the code comment `# --help` at `:182`). The behaviour itself is unchanged: `--help` exits 0 (`FCF3/help.out`), and an uncaught exception exits 1 (seen as a `BrokenPipeError` traceback when the output was piped to `head`). The C3 row, written at pass 1, was not updated when 5789b3ff rewrote the header.

**Evidence:** `scripts/override-log-prefilter.py:25-28`, `:181-183`, `FCF3/c3-pickaxe.out`, `FCF3/help.out`

---

## Claim 9: C7 "Fixed: the content diff uses `-M`; changed paths keep `--no-renames`", C10 "`--help` printed one line with the placeholder `RNG`" Fixed, C11 "`git diff` ran textconv commands from checkout config" Fixed: `--no-textconv`

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:51`, `:54`, `:55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three status cells; for C11, covers a textconv driver set through config plus `.gitattributes` on `.sh` and `.py` files; does not establish that no other diff attribute (e.g. `xfuncname`) is honoured (it is, Claim 30).

Flags quoted in Claim 2 (`:194`, `:197-198`). `--help` (`FCF3/help.out`, exit 0) prints 36 lines whose usage reads `--range RANGE` (`metavar="RANGE"`, `:176`). In `FCF3/probe-config.sh` a `diff.tc.textconv` command that appends to a marker file never ran (`ls: cannot access '.../textconv-ran.txt'`) and the output equalled the baseline (`FCF3/probe-config.out`).

**Evidence:** `scripts/override-log-prefilter.py:174-176`, `:193-198`, `FCF3/help.out`, `FCF3/probe-config.out`

---

## Claim 10: "Scan: pre-filter, 326 of 1052 rows (this branch's own script, run by hand ...)" and the cited log lines 101 (`review/q087` / 2026-09-28) and 876 (`fix/q160-iteration-cap` / 2026-10-15)

**Location:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:61-66`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count for range `ec055635...7f10210e` and the two line numbers; does not establish that the two rows were the only applicable ones.

`python3 scripts/override-log-prefilter.py --range ec0556357c5f...7f10210e --branch feat/override-log-prefilter` (exit 0 apart from the pipe into `head`) printed `326 of 1052 rows (log 469397 bytes, rows below 162531 bytes); ... 5 changed paths, 3 commits` with both HEAD's and 7f10210e's script. `sed -n 101p` gives `| 2026-09-28 | \`review/q087\` | C5: Step 3.5 match rules ...`, and `sed -n 876p` gives `| 2026-10-15 | \`fix/q160-iteration-cap\` | Step 1a's count leaves out \`docs/\` ...` in `docs/reviews/override-log.md`.

**Evidence:** `docs/reviews/override-log.md:101`, `:876`; command output recorded in this claim (re-runnable; summary line only)

---

## Claim 11: "the log is 469,397 bytes, 1,052 rows, read whole at `skills/code-review/SKILL.md:173` (cite: ec055635 ...)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:3`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log size and row count (unchanged by this branch) and the line at ec055635; does not cover later log growth.

`wc -c docs/reviews/override-log.md` → `469397`; every measurement run prints `of 1052 rows (log 469397 bytes` (`FCF3/meas-29eb7c4b.txt`). `git show ec0556357c5f:skills/code-review/SKILL.md | sed -n 173p` → `Read \`docs/reviews/override-log.md\` in full **before** rendering any findings.`

**Evidence:** `docs/reviews/override-log.md`, `FCF3/meas-29eb7c4b.txt`, `FCF3/counts.out`

---

## Claim 12: "`docs/roadmap.md` ... holds this item itself (line 54 ...) and eight token-saving Ideas filed 2026-12-09 (lines 142-149; the roadmap's intro line says seven)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:8`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the roadmap at ec055635; does not judge the overlap analysis that follows.

At ec055635, roadmap line 54 starts `- **Agent: pre-filter the override log instead of reading it whole** (filed 2026-12-14, triage A6)`, line 140 starts `Seven token-saving Ideas, filed 2026-12-09`, and lines 142-149 are eight bullets each tagged `(owner, 2026-12-09, token brainstorm)` or a 12-09 spike.

**Evidence:** `docs/roadmap.md:54`, `:140`, `:142-149` (at ec055635)

---

## Claim 13: "1,052 dated rows ... not strictly reverse-chronological (2026-11-26 rows at the top, 2026-12-09 at the bottom). 16 rows have more than six cells ... (11 escaped, 5 bare) ... Three rows hold no path-like token at all; 405 more name no path outside their PR ref"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:21`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers counts made with the script's own `read_rows`, `PATH_RE` and `clean_paths`; does not establish the "one table with no blank lines" clause beyond the fact that `read_rows` accepts the file.

`python3 -I FCF3/counts.py <worktree>` (exit 0, `FCF3/counts.out`): `rows 1052`, `no path-like token: 3`, `PR-ref-only: 405 bytes 157830`, `rows >6 cells: 16 escaped 11 bare 5`, `first date | 2026-11-26 | last | 2026-12-09 |`.

**Evidence:** `scripts/override-log-prefilter.py:44-45`, `:115-116`, `:125-148`, `FCF3/counts.out`

---

## Claim 14: "Step 3.5's append text is unchanged (`test/skills/code-review-assurance-contract.bats:235` still passes)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cited test and the two other code-review contract suites; does not establish the full test suite.

Line 235 sits inside `@test "Accepted-immutable is a valid override verdict and is marked machine-written"` (`:230-237`). `timeout 500 bats test/skills/code-review-format-contract.bats test/skills/code-review-format.bats test/skills/code-review-assurance-contract.bats` → `1..60`, 60 `ok`, exit 0 (`FCF3/bats-contract.txt`).

**Evidence:** `test/skills/code-review-assurance-contract.bats:230-237`, `FCF3/bats-contract.txt`

---

## Claim 15: "`ident`: ... a name in a hunk header (git's default rule: the nearest line above the hunk that starts with a letter, `_` or `$`, often but not always the enclosing function; this repo sets no diff driver) ... Plain lowercase words are dropped: `land`, `check` and `names` ... each matched 36 to 116 rows."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:56`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's default funcname rule, the repo's `.gitattributes` and config, and the three word counts; does not establish behaviour in other repos that do set a driver.

A probe repo with lines `_under_score` and `$dollar_x` above a change gives `@@ -4,4 +4,4 @@ _under_score` and `@@ -4,4 +4,4 @@ $dollar_x` (`FCF3/funcname.out`). The worktree's only `.gitattributes` has no `diff=` entry and `git config --get-regexp '^diff\.'` returns nothing (exit 1). Whole-token counts over the 1,052 rows: `land 36`, `check 89`, `names 116` (`FCF3/counts.out`). `distinctive()` drops them (`:111-112`: needs `_`, `-`, a digit or an inner capital).

**Evidence:** `scripts/override-log-prefilter.py:107-112`, `FCF3/funcname.out`, `FCF3/counts.out`, `.gitattributes`

---

## Claim 16: "`nopath`: a row with no path-like token at all (3 rows) is always printed. A row whose only path-like token is its PR ref (405 rows, 158 KB) is not"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:58`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rule as coded and the counts; does not measure the recall cost of the gap (see Claims 18a, 19a).

```python
# scripts/override-log-prefilter.py:168-169
    if not tokens:
        tags.append("nopath")
```

`tokens` comes from the whole row including the PR-ref cell (`:154`). Counts: 3 and 405 rows, 157,830 bytes (`FCF3/counts.out`).

**Evidence:** `scripts/override-log-prefilter.py:151-170`, `FCF3/counts.out`

---

## Claim 17: Measurement table — 29eb7c4b 184 rows / 96,032 B / 20.5% (19 paths); 7cbad4ec 108 / 52,866 / 11.3% (17); 7c60c192 262 / 133,965 / 28.5% (66); this branch at 7f10210e 326 / 162,531 / 34.6% (5)

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:69-76`
**Type:** Performance / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four rows against today's log with HEAD's script; does not cover the 14-review statistics in the next paragraph.

`python3 scripts/override-log-prefilter.py --range <m>^1...<m>^2 --branch <branch>` (exit 0 each): `184 of 1052 rows (... rows below 96032 bytes) ... 19 changed paths`, `108 of 1052 rows (... 52866 bytes) ... 17 changed paths`, `262 of 1052 rows (... 133965 bytes) ... 66 changed paths` (`FCF3/meas-*.txt`). The 7f10210e row: see Claim 10. Shares 0.2046, 0.1126, 0.2854, 0.3463 of 469,397.

**Evidence:** `FCF3/meas-29eb7c4b.txt`, `FCF3/meas-7cbad4ec.txt`, `FCF3/meas-7c60c192.txt`

---

## Claim 18a: "Over the 14 reviews of the recall check ...: median 33.5%, mean 31.2%, range 11.3% to 51.9%."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:78`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond noting the 11.3% minimum equals the measured 7cbad4ec row; does not establish the median, mean or maximum.

The fourteen cases are not listed (paraphrased — no quote available because the claim covers absence: the doc says "Scratch inputs (cases list, outputs) were in the session scratchpad", `:88`, and no committed file names the 14 merges). Needed: the cases list (merge, branch) to re-run each with the log as the branch left it.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:78`, `:88`

---

## Claim 18b: "At about 117k tokens for the whole log, a run reads about 39k at the median, saving about 78k tokens per pass. ... the c62c12bc diff, 11 paths including `scripts/build-loop.sh` and `scripts/dev-cycle.sh`: 259 rows tagged `path`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:78-79`
**Type:** Performance / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic from the stated median (at ~4 bytes a token) and the c62c12bc count with the log as that branch left it; does not establish the 33.5% median itself (Claim 18a).

469,397 / 4 = 117,349; × 0.335 = 39.3k; difference 78.0k. `python3 scripts/override-log-prefilter.py --range c62c12bc^1...c62c12bc^2 --branch fix/cycle-readers-answers-review-fix-loop --log FCF3/log-c62.md` (the log at `c62c12bc^2`, exit 0, `FCF3/c62-own.txt`): `457 of 1005 rows ... 11 changed paths`, and `grep -c "^L[0-9]* path"` = 259; both named scripts are among the paths. Against today's log the same count is 260 (`FCF3/c62.txt`).

**Evidence:** `FCF3/c62-own.txt`, `FCF3/c62.txt`

---

## Claim 19a: "31 citations, 30 counted: 29 printed. Eight of them only by `mention`, `ident` or `subsystem`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:82-84`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers nothing beyond the two citations checked in Claims 19b and 20; does not establish the 29 or the 8.

Same blocker as Claim 18a (paraphrased — no quote available because the cases list is not committed, `:88`). Claim 20 shows the count of citations is itself off by one.

**Evidence:** `docs/working/research-2026-12-14-override-log-prefilter.md:82-88`

---

## Claim 19b: "1 not printed: `feat/run-tests-jobs` 2026-09-30 (install.sh's `/proc` scan), which the 2026-12-08 test-run-resume rubric listed and marked 'Not applicable'."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:85`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this one citation on merge f975ba97; does not establish that it is the only miss.

The rubric has `| \`feat/run-tests-jobs\` / 2026-09-30 | install.sh \`/proc\` scan under \`--jobs\` | 🟡 → Acknowledged | measured | Not applicable. |` (`docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:96`). On merge f975ba97 ("Merge branch 'feat/test-run-resume'") with the log at `f975ba97^2` (row at its line 199), the script printed `343 of 1012 rows` and zero lines matching `run-tests-jobs.*proc` (`FCF3/trr.txt`).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-08-feat-test-run-resume.md:96`, `FCF3/trr.txt`, `FCF3/log-trr.md:199`

---

## Claim 20: "One citation (2026-12-09 first-open-wiring, 'C15') has no row in the log under that label; it was not counted."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:86`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the log holds the cited C15 row, at the branch's own log and today's; does not change the recall direction (the row is printed, so recall would read 30 of 31).

The wiring rubric cites "C15 (advisory names in a worktree under `.claude/`, Won't-Fix)" (`docs/reviews/code-review-rubric-2026-12-09-feat-first-open-wiring.md:84`). The log as `29eb7c4b^2` left it, and today's, hold it:

```text
# docs/reviews/override-log.md:1122
| 2026-12-09 | `feat/first-open-host-tool` | Advisory names inside a worktree under `.claude/` are counted as configuration, `devcontainer-config/cc-first-open.sh:265` (architecture final #2; rubric C15) | 🟢 Consider (Minor) | Won't-Fix | ...
```

The measurement on 29eb7c4b prints it: `L1122 path,mention | 2026-12-09 | \`feat/first-open-host-tool\` | Advisory names i...` (`FCF3/c15.out`). So the citation has a row, was printed, and should count; "31 citations, 30 counted, 29 printed" becomes 31 counted, 30 printed.

**Evidence:** `docs/reviews/override-log.md:1122`, `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-wiring.md:84`, `FCF3/c15.out`, `FCF3/meas-29eb7c4b.txt`

---

## Claim 21: "over the last 40 merges the output median is 25.6% of the log ... Excluding those sources would bring the median to about 7%"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:94`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with the cited review (25.6%, 6.7% when `docs/working/` and `docs/roadmap.md` mention input is dropped); does not re-run the 40 merges, and the review's counterfactual did not also drop bare file names, which could only lower the figure further.

Quoted in Claim 6 (`performance-review-...-pass2.md:101`).

**Evidence:** `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md:17`, `:101`

---

## Claim 22: "The installed skill reaches the script at `~/.claude/scripts/` (a link to the root-owned `/opt/claude-workflows/scripts`) ... until then the missing file exits non-zero and Step 3.5 reads the log in full."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:95`
**Type:** Configuration / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 4; does not establish when an image will ship.

See Claim 4 (`FCF3/installed.out`, `FCF3/missing.err`: exit 2, empty stdout).

**Evidence:** `FCF3/installed.out`, `FCF3/missing.err`

---

## Claim 23: "`git diff A...B` and `git rev-list A...B` differ: rev-list needs `--right-only`, or it lists the base side's commits too." (and the script comment "A...B lists both sides' commits unless asked for the right side only")

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:98`; `scripts/override-log-prefilter.py:199`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's symmetric-difference semantics and the script's use; does not cover two-dot ranges, which correctly get no flag.

```python
# scripts/override-log-prefilter.py:199-201
        # A...B lists both sides' commits unless asked for the right side only.
        side = ["--right-only"] if "..." in args.rng else []
        commits = git(["rev-list", *side, args.rng, "--"], top).split()
```

`git diff A...B` diffs from the merge base, while `rev-list A...B` is the symmetric difference (paraphrased — no quote available because this is git's documented range semantics, not repo code). The c62c12bc run reports 16 commits for `^1...^2`, the right side's count (`FCF3/c62.txt`), and the golden test pins `1 commits` for `main...HEAD`.

**Evidence:** `scripts/override-log-prefilter.py:199-201`, `test/scripts/override-log-prefilter.bats:79`, `FCF3/c62.txt`

---

## Claim 24: "The default `git diff` hunk header names a function only when the hunk starts below its definition line; a definition inside the context lines is seen only if that line changed."

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git's default funcname behaviour and the script's harvesting from changed lines and headers only; does not cover diff drivers.

`diff_facts` reads names from hunk headers and `+`/`-` lines only (`:92-100`: `m = HUNK_RE.match(line)` ... `elif line[:1] in ("+", "-")` ... `else: continue`). The bats fixture pins the header case (`do_thing` reached only through the header, `test/scripts/override-log-prefilter.bats:30-31`, golden `L14 ident`), passing in `FCF3/bats.txt`.

**Evidence:** `scripts/override-log-prefilter.py:76-104`, `test/scripts/override-log-prefilter.bats:30-32`, `FCF3/bats.txt`

---

## Claim 25: "405 of today's 1,052 rows are like that (143 mention a fact-check and 88 a commit message, with overlap ...)"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:103`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** executed
**Scope:** The 405 is right (Claim 13); the verdict rests on the "88 a commit message" part; does not establish the exact regex the earlier count used.

Among the 405 rows (`python3 -I FCF3/counts2.py <worktree>`, exit 0, `FCF3/counts2.out`): `fact-check(ci) 145`, `commit message(ci) 48`, `message(ci) 80`, `Accepted-immutable 59`. The pass-2 fact-check report that the figure came from says "88 contain 'message' (broad regex)" (`docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-pass2.md:350-351`), so 88 counts rows naming any "message", not a commit message; rows naming a commit message are 48. The 143 is close to 145 (match-criterion variance).

**Evidence:** `FCF3/counts2.out`, `docs/reviews/code-fact-check-report-2026-12-14-override-log-prefilter-pass2.md:350-351`

---

## Claim 26: Open-question options: "[2] ... about 158 KB (40k tokens) more per run | the saving falls from about two thirds to about a third"; "[3] ... about 50 KB more per run"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:107-109`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the arithmetic from the measured 157,830 bytes and the stated 33.5% median; [3]'s 50 KB is an estimate (405 rows × ~125 bytes), not a measurement.

157,830 / 4 ≈ 39.5k tokens. Read share rises from 0.335 to 0.335 + 157,830/469,397 = 0.671, so the saving falls from 66.5% to 32.9%. 405 × (date + PR ref + 100 chars ≈ 125 B) ≈ 50.6 KB.

**Evidence:** `FCF3/counts.out`

---

## Claim 27: Script header rules `path`, `subsystem`, `mention`, `branch`, `commit`, `nopath` (descriptions at lines 11-15, 20-22)

**Location:** `scripts/override-log-prefilter.py:10-22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each rule's keep and drop on the golden fixture and the code paths in `row_tags`; does not cover the `ident` wording (Claim 28) or recall on real logs.

```python
# scripts/override-log-prefilter.py:156-161 (excerpt ends :161; enclosing row_tags() continues to :170 — read)
    if names_any(tokens, paths):
        tags.append("path")
    elif any("/" in t.rstrip("/") and os.path.dirname(t) in dirs for t in tokens):
        tags.append("subsystem")
    if names_any(tokens, mentions):
        tags.append("mention")
```

`dirs` excludes `RECORD_DIRS` (`:206`), `mentions` skips changed lines under `docs/reviews/` (`:97-98`), `branch` compares cell 2 (`:164`), `commit` prefix-matches SHAs against `rev-list` output (`:166`). The golden case pins one kept row per rule and drops rows r9-r12 (sibling-record, review-cited path, plain word); it passes (`FCF3/bats.txt`). A rename lists both names (`FCF3/probe-config.out`: `L7 path` old name, `L8 path` new name).

**Evidence:** `scripts/override-log-prefilter.py:151-170`, `:206`, `test/scripts/override-log-prefilter.bats:51-95`, `FCF3/bats.txt`, `FCF3/probe-config.out`

---

## Claim 28: "ident names a function defined on a changed line, a name in a hunk header (git's nearest line above that starts with a letter, not always the enclosing function) or a snake_case word on a changed code line"

**Location:** `scripts/override-log-prefilter.py:16-19`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the hunk-header parenthetical and the three sources; does not establish behaviour under a diff driver beyond the probe below.

Git's default rule also takes a line starting with `_` or `$` (`FCF3/funcname.out`: `@@ ... @@ _under_score`, `@@ ... @@ $dollar_x`), as the research doc says (`:56`). And a `.gitattributes` `diff=<driver>` with `diff.<driver>.xfuncname` replaces the rule: with `xfuncname=^zzz` on `*.sh`, the `do_thing` row lost its `ident` tag (`FCF3/probe-config.out`: baseline `L5 ident,nopath`, driver `L5 nopath`); `--no-textconv` does not disable funcname attributes. Precise version: "git's funcname line above the hunk (by default the nearest line starting with a letter, `_` or `$`; a diff driver can change it)". The rest (definitions on changed lines, snake_case/SCREAMING_CASE words on code lines, prose files excluded) matches `NAME_RES` and `PROSE_EXT` (`:48-55`, `:101-103`).

**Evidence:** `scripts/override-log-prefilter.py:16-19`, `:48-57`, `:92-103`, `FCF3/funcname.out`, `FCF3/probe-config.out`

---

## Claim 29: "A row whose only path is its PR ref (405 of 1052 on 2026-12-14) is reached by the other rules or not at all"

**Location:** `scripts/override-log-prefilter.py:22-24`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and that `nopath` does not take such rows; does not measure the recall cost.

See Claims 13 and 16 (`FCF3/counts.out`: `PR-ref-only: 405`).

**Evidence:** `scripts/override-log-prefilter.py:151-170`, `FCF3/counts.out`

---

## Claim 30: "Exit 2 (bad arguments or range, git failed, an empty diff, an unreadable log, a row above the table header, an undated table line): a stderr line names the gap ... Unread input is never 'no rows'"

**Location:** `scripts/override-log-prefilter.py:25-28`
**Type:** Error-handling / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every listed case (plus no `## Entries` heading, no table header and non-UTF-8 log as forms of "unreadable"), and that checkout git config (`diff.noprefix`, `diff.mnemonicPrefix`, `diff.renames=false|copies`, `core.quotepath=true|false`, `color.ui=always`, `color.diff=always`, `diff.context=0`, `diff.external`, `diff.relative`, textconv) does not change what is read; does not establish (a) that a `.gitattributes` funcname driver leaves `ident` unchanged — it does not (Claim 28), which narrows a rule on input that was read rather than reporting unread input as no rows; (b) that an uncaught exception's exit 1 is documented (Claim 8) — it is non-zero, so Step 3.5 still falls through; (c) rows placed above `## Entries`, which are outside the scanned section.

Bats cases 5 and 6 assert exit 2, empty stdout and the stderr text for: empty diff, unknown ref (`exited`), option-like range, one-revision range, no arguments, missing log, no heading, no header, non-UTF-8 log, row above header, undated row (`refuses()` at `:129-135`); all pass (`FCF3/bats.txt`). Config probe (`bash FCF3/probe-config.sh`, exit 0, `FCF3/probe-config.out`): every config above gives output identical to the baseline (rename both names `path`, hunk-header `ident`, non-ASCII `.py` file `ident`); the `do_thing` hunk-header row keeps `ident` under `diff.noprefix` in HEAD's golden test. Detached HEAD prints `branch (none)` and exits 0.

**Evidence:** `scripts/override-log-prefilter.py:64-73`, `:125-148`, `:173-222`, `test/scripts/override-log-prefilter.bats:127-161`, `FCF3/bats.txt`, `FCF3/probe-config.out`

---

## Claim 31: "Changed paths come from --name-only, which also lists binary, mode-only and quoted names."

**Location:** `scripts/override-log-prefilter.py:77-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers binary files (bats case 4), renames and a non-ASCII name under `core.quotepath=true` (probe); mode-only rests on `--name-only` listing every changed entry, not run here.

`-z` disables quoting (paraphrased — no quote available because this is git's documented `-z` behaviour); the probe's `lib/café.py` change is read under both `core.quotepath` values (`FCF3/probe-config.out`, `L9 ident`). Bats case 4 (`3 changed paths`, `L13 path`) passes.

**Evidence:** `scripts/override-log-prefilter.py:76-79`, `:193-195`, `FCF3/bats.txt`, `FCF3/probe-config.out`

---

## Claim 32: "# whole-word match, one pass per row"

**Location:** `scripts/override-log-prefilter.py:162`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 5.

See Claim 5 (`FCF3/fuzz.out`: 0 mismatches; one `re.findall` per row).

**Evidence:** `scripts/override-log-prefilter.py:162`, `FCF3/fuzz.out`

---

## Claim 33: "# --no-renames: a renamed file is its old and its new path." / "# Fixed prefixes, no textconv (diff config is input); -M: a move is no edit."

**Location:** `scripts/override-log-prefilter.py:193`, `:196`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pure moves and the prefix/textconv flags; does not cover a rename with edits, where `-M` still shows the edited lines (as intended).

Quoted in Claims 1-2. Pure move of `scripts/`: 0 idents with `-M` versus 864 with `--no-renames` (`FCF3/fuzz.out`); `diff.renames=false` in config does not override the explicit `-M` (`FCF3/probe-config.out`, unchanged output).

**Evidence:** `scripts/override-log-prefilter.py:193-198`, `FCF3/fuzz.out`, `FCF3/probe-config.out`

---

## Claim 34: SKILL.md Step 3.5: installed copy `python3 ~/.claude/scripts/override-log-prefilter.py --range <scope>`; scope `main...HEAD` by default, `<sha>..HEAD` on a loop pass; prints a `#` summary line, the header and rows "verbatim after `L<line> <rules>`"; "never writes the log"; full read when the scope is not a range, the script exits non-zero, or "its first output line is not its `# override-log-prefilter:` summary"; "a missing installed copy fails the same way"; `Scan:` line forms

**Location:** `skills/code-review/SKILL.md:173`
**Type:** Behavioral / Configuration / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's output shape, the fallback triggers, the range forms against Step 1, and the missing-copy case; does not establish that a model following the paragraph applies the ±20-line and category checks correctly.

Output shape: `print(f"# override-log-prefilter: {len(out)} of {len(rows)} rows ...")` then header and `f"L{n} {','.join(tags)} {row}"` (`:213-221`); the script opens the log read-only (`open(log_path, encoding="utf-8")`, `:127`) and the golden test checks the hash is unchanged. Step 1 sets the default `git diff main...HEAD` and the loop-pass scope `<sha>..HEAD` (`skills/code-review/SKILL.md:100`, `:119`); both forms pass the range check. Missing copy: exit 2, no stdout (Claim 4). Each refusal writes nothing to stdout (`refuses()` asserts `[ -z "$output" ]`), so the first-line check also catches them.

**Evidence:** `skills/code-review/SKILL.md:95-125`, `:173`, `scripts/override-log-prefilter.py:125-128`, `:213-221`, `FCF3/bats.txt`, `FCF3/missing.err`

---

## Claim 35: "Scan `docs/reviews/override-log.md` during Step 3.5 ... (through its pre-filter script)" and "Step 3.5 reads `docs/reviews/override-log.md` before any findings are rendered (the rows its pre-filter prints, or the whole file when the pre-filter cannot run)"

**Location:** `skills/code-review/SKILL.md:73`, `:1331-1332`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with Step 3.5; the line-73 parenthetical does not itself mention the non-range-scope full read, which Step 3.5 states.

Step 3.5 (`:173`) runs the pre-filter and reads in full on failure or a non-range scope; both restatements match it (paraphrased — no quote available because Claim 34 quotes the governing paragraph).

**Evidence:** `skills/code-review/SKILL.md:73`, `:173`, `:1330-1333`

---

## Claim 36: Rubric template `Scan: pre-filter, 41 of 1052 rows` and "The `Scan:` line stays either way; when the pre-filter could not run, it reads `Scan: full read (<its stderr line, or the scope>)` (SKILL.md Step 3.5)"; golden fixture carries the same line

**Location:** `skills/code-review/references/rubric.md:120`, `:131-132`; `test/skills/code-review/rubric-current-format.md:48`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line's form against Step 3.5's two forms and the fixture-sync contract test; does not establish that 41 is a measured count (it is an example value).

Both files hold `Scan: pre-filter, 41 of 1052 rows` (diff hunks at `rubric.md:@@ -117,6 +117,8` and `rubric-current-format.md:@@ -45,6 +45,8`). SKILL.md Step 3.5 gives `Scan: pre-filter, <N> of <M> rows` and `Scan: full read (<the stderr line, or the scope>)`. The contract suite that reads the fixture (`test/skills/code-review-format-contract.bats:14-18`) passes (`FCF3/bats-contract.txt`).

**Evidence:** `skills/code-review/references/rubric.md:118-133`, `test/skills/code-review/rubric-current-format.md:46-50`, `FCF3/bats-contract.txt`

---

## Claim 37: bats header "the golden case pins each rule's kept and dropped rows, the refusals exit 2 and the gap. Nothing networked runs." and the six test names

**Location:** `test/scripts/override-log-prefilter.bats:4-5`, `:69`, `:98`, `:107`, `:117`, `:137`, `:147`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name against its assertions; "the gap" (rows reachable only by PR ref) is pinned only indirectly, by row r9-type drops, not by a dedicated PR-ref-only row.

Each test asserts what its name says: golden checks the hash and the exact eight kept rows; test 2 passes `--branch other`, `--log` and `main..HEAD` and checks `L16 branch` gone, `L17 commit` kept; test 3 checks `1 of 12 rows` with `L18 nopath`; test 4 checks `3 changed paths` and `L13 path`; tests 5-6 list the refusals named in their titles. Only `git` and `python3` run (paraphrased — no quote available because the claim covers absence: no `curl`, `gh`, `wget` or `claude` call in the file). All six pass (`FCF3/bats.txt`).

**Evidence:** `test/scripts/override-log-prefilter.bats:1-161`, `FCF3/bats.txt`

---

## Claim 38: "do_thing's body changes below its own line, so only the hunk header names it; check() is new, a plain word the ident rule must not use."

**Location:** `test/scripts/override-log-prefilter.bats:30-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fixture as written and its golden expectations.

The change is `echo one` → `echo two` six lines below `do_thing() {` (`:25`, `:32`), so the `+`/`-` lines name no definition; the golden output keeps `L14 ident` (the `do_thing` row) and drops r12 (`the check word in \`elsewhere/w.sh\``), which `distinctive()` rejects (`check` has no `_`, `-`, digit or inner capital).

**Evidence:** `test/scripts/override-log-prefilter.bats:25-32`, `:64`, `:81-95`, `scripts/override-log-prefilter.py:107-112`, `FCF3/bats.txt`

---

## Claim 39: "# diff.noprefix in the checkout's config must not change what is read."

**Location:** `test/scripts/override-log-prefilter.bats:72`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the setting's effect; the test injects it with `GIT_CONFIG_COUNT` (command scope) rather than writing `.git/config`, which git reads with the same meaning; does not test a `.git/config` file directly.

Quoted in Claim 2; the golden case passes with it set, and fails on 437f11fe's script (`FCF3/oldbats-437-golden.out`).

**Evidence:** `test/scripts/override-log-prefilter.bats:72-74`, `FCF3/bats.txt`, `FCF3/oldbats-437-golden.out`

---

## Claim 40: "Each refusal exits 2 with nothing on stdout and a stderr line naming the gap: the fall-through Step 3.5 turns into a full read."

**Location:** `test/scripts/override-log-prefilter.bats:127-128`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the helper's three assertions.

```bash
# test/scripts/override-log-prefilter.bats:129-135
refuses() {
    local want="$1"; shift
    run --separate-stderr python3 "$PF" "$@"
    [ "$status" -eq 2 ] || fail "exit $status, want 2: $output"
    [ -z "$output" ] || fail "stdout not empty: $output"
    [[ "$stderr" == *"override-log-prefilter: "*"$want"* ]] || fail "stderr: $stderr"
}
```

**Evidence:** `test/scripts/override-log-prefilter.bats:127-135`, `FCF3/bats.txt`

---

## Claim 41: Commit b94b69ca: "prints the override-log rows that name a changed file, its directory, a path the changed lines name, an edited function, the branch or its commits, or no file"

**Location:** commit `b94b69ca` message
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rule descriptions in the message against HEAD's code; does not re-check b94b69ca's own code. Already recorded as rubric A5 (Accepted-immutable).

"an edited function" — `ident` takes functions defined on a changed line or named in a hunk header, which may be the previous function (Claim 28). "or no file" — `nopath` takes rows with no path-like token; 405 rows that name no file outside their PR ref are not printed (Claim 16). The rest ("reads in full when the script exits non-zero or the scope is not a git range", "470 KB") holds.

**Evidence:** `scripts/override-log-prefilter.py:16-24`, `:168-169`; `git log -1 b94b69ca`

---

## Claim 42: Commit 7f10210e: "Same selection on the measured diffs (184 of 1052 rows on 29eb7c4b) ...; step 1a count 399."

**Location:** commit `7f10210e` message
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the 29eb7c4b count with 7f10210e's script and a count of 399 changed lines outside `docs/`; the exact definition of step 1a's count was not read, so the 399 match is by reconstruction.

`python3 FCF3/pf-7f10210e.py --range 29eb7c4b^1...29eb7c4b^2 --branch feat/first-open-wiring` → `184 of 1052 rows (... 96032 bytes)`. `git diff --numstat ec0556357c5f 7f10210e`: script 227 + bats 155 + SKILL.md 10/3 + rubric.md 4 = 396 added + 3 deleted = 399 outside `docs/` (the log's row 876 says Step 1a "leaves out `docs/`").

**Evidence:** `git log -1 7f10210e`; command output recorded in this claim; `docs/reviews/override-log.md:876`

---

## Claim 43: Commit 437f11fe: "a row whose only path is its PR ref (408 of 1052) is reached by branch, commit or ident or not at all"

**Location:** commit `437f11fe` message
**Type:** Configuration / Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and rule list in the message; the corrected texts are in the script header and research doc (rubric A12); commit messages are immutable on the branch.

The count is 405 (Claim 13, `FCF3/counts.out`), and `mention` also reaches such rows (a PR ref such as `review/q086` is a path-like token that `names_any(tokens, mentions)` can match, `:160-161`). The script header at HEAD says "reached by the other rules". The message's other lines (R2 via `--name-only -z --no-renames`, a bats case failing on old code) are verified (Claim 1).

**Evidence:** `scripts/override-log-prefilter.py:22-24`, `:160-161`, `FCF3/counts.out`; `git log -1 437f11fe`

---

## Claim 44: Commit 5789b3ff: fixed prefixes and `--no-textconv`, golden test under `diff.noprefix=true`; dated row above header and range without ".." refused with bats cases; SKILL.md calls the installed copy and checks the first line; "--help prints the whole header; the rubric golden fixture carries the Scan: line"; "405 PR-ref-only rows, 259 path rows, hunk-header rule as git applies it"

**Location:** commit `5789b3ff` message
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each bullet against HEAD and the bats runs; "hunk-header rule as git applies it" is verified for the research doc's wording (Claim 15); the script header's shorter wording is Mostly accurate (Claim 28).

Claims 2, 3, 4, 7, 9, 13, 15, 18b, 34 and 36 cover each item; HEAD's bats file passes against 5789b3ff's script (`FCF3/probe-oldbats.out`: six `ok`).

**Evidence:** `FCF3/probe-oldbats.out`, `FCF3/help.out`, `FCF3/counts.out`, `FCF3/c62-own.txt`; `git log -1 5789b3ff`

---

## Claim 45: Commit 3a725bde: "past Python's 512-pattern cache a large diff took 45 s to minutes. A [\w-]+ token set per row is the same whole-word match. The content diff uses -M so a moved file's lines are not changed lines (changed paths still list both names). The three measured merges give the same rows and bytes as before."

**Location:** commit `3a725bde` message
**Type:** Performance / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the cache size on this Python (3.11.2, `re._MAXCACHE` = 512), the timing order of magnitude, equivalence, `-M`, and byte-identical output on the three merges versus 5789b3ff's script; does not establish the cache size on other Python versions.

`python3 -c "import re; print(re._MAXCACHE)"` → 512. Old matcher on 864 idents: 58.70 s (`FCF3/tsonly.out`); whole old script on the move: 40,994 ms (`FCF3/probe-move.out`). Equivalence: Claim 5. Both rename names stay changed paths (`FCF3/probe-config.out`, `L7`/`L8 path`). `cmp FCF3/old-<m>.txt FCF3/meas-<m>.txt` → `identical` for 29eb7c4b, 7cbad4ec and 7c60c192 (5789b3ff script vs HEAD script, exit 0 each).

**Evidence:** `FCF3/tsonly.out`, `FCF3/probe-move.out`, `FCF3/fuzz.out`, `FCF3/old-29eb7c4b.txt`, `FCF3/meas-29eb7c4b.txt`; `git log -1 3a725bde`

---

## Claims Requiring Attention

### Incorrect
- **Claim 20** (`docs/working/research-2026-12-14-override-log-prefilter.md:86`): C15 does have a log row (`override-log.md:1122`, "rubric C15", `feat/first-open-host-tool`), and the pre-filter prints it on 29eb7c4b; the recall tally should read 31 counted, 30 printed. Legibility-target: for-author
- **Claim 25** (`docs/working/research-2026-12-14-override-log-prefilter.md:103`): "88 a commit message" counts rows containing any "message"; 48 of the 405 name a commit message (fact-check is 145, close to 143). Legibility-target: for-author
- **Claim 41** (commit `b94b69ca`): "an edited function" and "or no file" describe rules the code does not have; already recorded as rubric A5 (Accepted-immutable). Legibility-target: for-author
- **Claim 43** (commit `437f11fe`): "408 of 1052" is 405, and `mention` also reaches PR-ref-only rows; the fixed texts are in the header and research doc; the message is immutable. Legibility-target: for-author

### Stale
- **Claim 8** (`docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:47`): C3's "Fixed (documented)" is no longer true; 5789b3ff removed the header line "--help exits 0; an unexpected error exits 1". Legibility-target: for-author

### Mostly Accurate
- **Claim 28** (`scripts/override-log-prefilter.py:16-19`): git's default funcname line also starts with `_` or `$`, and a `.gitattributes` diff driver replaces the rule (seen removing an `ident` tag in a probe). Legibility-target: for-author

### Unverifiable
- **Claim 18a** (`docs/working/research-2026-12-14-override-log-prefilter.md:78`): the 14-review median/mean/range needs the uncommitted cases list. Legibility-target: for-orchestrator-synthesis
- **Claim 19a** (`docs/working/research-2026-12-14-override-log-prefilter.md:82-84`): "29 printed, eight only by weak rules" needs the same cases list. Legibility-target: for-orchestrator-synthesis

All Verified claims (1-7, 9-17, 18b, 19b, 21-24, 26-27, 29-40, 42, 44-45): Legibility-target: for-orchestrator-synthesis.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved at the OUTPUT path below, first line `Commit: 3a725bde`, with header line `**Replication:** k=3 replicate (final pass)`, every claim verdicted per the skill.
- Answered: yes — all seven priority areas checked, mostly by execution (bats, three merges, config probes, move timing, fuzz, recounts).
- Out of scope: review records under docs/reviews other than the rubric; whether the PR-ref-only gap is an acceptable recall cost (open question, owner's judgment).
- Escalate: the H2 residue in Claim 30 — a `.gitattributes` funcname driver in the reviewed checkout narrows `ident` while the script exits 0 (input read, rule narrowed; repo sets no driver today) — for the orchestrator to weigh against S1 (hostile author out of scope).
- Decisions I made: treated rubric status cells as claims at HEAD, so C3's pass-1 "Fixed" is Stale after 5789b3ff; counted "143/88" by case-insensitive substring, matching the pass-2 report's own description of its 88 as "message".
