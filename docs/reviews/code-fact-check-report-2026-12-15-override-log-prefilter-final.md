Commit: aa3530c3

# Code Fact-Check Report

**Repository:** claude-workflows (worktree of `feat/override-log-prefilter`)
**Scope:** `git diff refs/heads/main...HEAD` at aa3530c3, the 8 files under review (`scripts/override-log-prefilter.py`, `test/scripts/override-log-prefilter.bats`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `test/skills/code-review/rubric-current-format.md`, `workflows/review-fix-loop.md`, `docs/working/research-2026-12-14-override-log-prefilter.md`, the 12 rows `docs/reviews/override-log.md` gains), plus the branch's commit messages. Earlier passes' review reports excluded. Final confirming pass, iteration 5 of 5.
**Checked:** 2026-12-15
**Total claims checked:** 64 clusters (r1 58 claims, r2 61, r3 65)
**Summary:** 54 verified, 8 mostly accurate, 0 stale, 0 incorrect, 2 unverifiable
**Commit:** aa3530c3
**Replication:** k=3

Merged most-severe-wins from `code-fact-check-report-2026-12-15-override-log-prefilter-final-r1.md`, `-r2.md` and `-r3.md` (all stamped `Commit: aa3530c3`). The 54 Verified clusters are listed in the table under "Verified clusters" rather than as full claim sections; each replicate report carries their evidence. The claim sections below are every cluster whose merged verdict is not Verified.

## Claim 1: "an undated table line" exits 2 and "Unread input is never 'no rows'", on the log side

**Location:** `scripts/override-log-prefilter.py:27-28`, `:126`, `:139-143`; restated at `docs/working/research-2026-12-14-override-log-prefilter.md:28`, `:97`
**Type:** Error-handling / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers lines after the table header. Does not cover lines above `## Entries` (never read by design) or the diff side (Verified, cluster V-diff below).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "Below the header, `read_rows` skips every line that starts `|---`, whatever it holds (`:139`) ... a plain ASCII line `|--- stray \`scripts/t.sh:4\` |` after a row ... prints `0 of 1 rows` and `# no row reaches this diff by any rule`, exit 0"; the same for a row tail after U+2028, \f or a lone \r that starts `|---` (E7). Fix: accept only the line directly after the header as the separator, or split the log on `\n` like the diff. · r1: "A separator mid-row exits 2 (safe) though the line number in the message is off by one; a separator at the end of a row exits 0 but shifts every later `L<line>` by one; a separator followed by `|---` cuts the row short with exit 0" (claims 34, 39). · r3: "a separator inside a row exits 2; a separator at the very end of a row only shifts every later `L<n>` up by one; no row is dropped, and the live log has none of these characters" (claim 29 Scope).

A `|---`-prefixed line after the header is skipped as a separator whatever it holds, so its content is unread while the run exits 0; the "never" in the header is unqualified. Today's log holds no such line or character.

**Evidence:** `scripts/override-log-prefilter.py:123-146`; r2 E7 (`/tmp/claude-1000/s/019119643728/scratchpad/cfc-final-r2-2026-12-15/probe/p6.out`)

## Claim 2: Research doc: "A line in the entries section that is not a dated row exits 2"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:65`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `read_rows`' handling of lines after `## Entries`.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r1: "Non-table lines above the header, blank lines and any `|---` line are skipped. The real log's `<!-- Add new entries at the top. -->` line sits in the entries section and is accepted."

Only table lines above the header and non-separator lines after it exit 2.

**Evidence:** `scripts/override-log-prefilter.py:134-143`

## Claim 3: Research doc "Failure-pattern skip:" line lists the fix commits' shapes

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:93`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list against the branch's fix commits; not whether skipping an FP entry is right.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r1+r2: omits 36a87982's instance, "a form feed or a stray \r inside a changed line split it".

**Evidence:** commit 36a87982; research doc `:93`

## Claim 4: SKILL.md:73 "Scan ... (through its pre-filter script)"

**Location:** `skills/code-review/SKILL.md:73`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the parenthesis against Step 3.5.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: "Step 3.5 sends the scan through the script only for a git-range scope with a clean run ... line 73 still names only the script. Precise version: '(through its pre-filter script, or in full where Step 3.5 says to)'."

**Evidence:** `skills/code-review/SKILL.md:73`, `:173`, `:1348-1350`

## Claim 5: Research doc: PR-ref-only rows "are reached by `branch`, `commit`, `ident` or `mention`"

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:58`, `:108`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 405 / 158 KB figures and the rules that reach these rows on the ec055635 log; the omission widens reach, never narrows it.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r3: "`subsystem` also reaches PR-ref-only rows ... a PR ref such as `docs/relax-referenced-prose-stops` has dirname `docs` ... 3 log rows. The script header's wording ('the other rules') is exact."

**Evidence:** `scripts/override-log-prefilter.py:39`, `:156`, `:204`

## Claim 6: Override-log row C13 cites `skills/code-review/references/rubric.md:118`

**Location:** `docs/reviews/override-log.md:1144`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the citation; the Defer stands.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2+r3: `:118` is the `## ↩️ Considered Overrides` heading; the `Scan:` line is `:120` (two-forms sentence `:131-132`).

**Evidence:** `skills/code-review/references/rubric.md:118-132`

## Claim 7: Override-log row C14: "a range of about 1,500 commits"

**Location:** `docs/reviews/override-log.md:1145`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit count and the byte figures.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: `3a725bde~1500..3a725bde` is 1,500 first-parent steps but holds 4,845 commits; 484 KB and 469 KB reproduce.

**Evidence:** `git rev-list --count 3a725bde~1500..3a725bde` = 4845

## Claim 8: Override-log row C16 credits commit 3a725bde with "45 s for 520 idents"

**Location:** `docs/reviews/override-log.md:1147`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the attribution; does not re-measure.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: the commit says "45 s to minutes"; "520 idents" is rubric A10's figure.

**Evidence:** commit 3a725bde; `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md:42`

## Claim 9: Research doc recall-check tallies (31 citations, 30 of 31, 16 of 31, 8 of 31, 33.5% median)

**Location:** `docs/working/research-2026-12-14-override-log-prefilter.md:43-46`, `:78`, `:82-84`, `:108`
**Type:** Quantitative
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The cases list was never committed (already Deferred, override-log row C6); the named miss and the C15 find were re-derived and match.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** none beyond the Scope.

**Evidence:** none committed

## Claim 10: Override-log row C15: "35.7 s at 5,818 changed paths"

**Location:** `docs/reviews/override-log.md:1146`
**Type:** Quantitative
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** The mechanism (`names_any` scans every changed path per row token) is Verified by all three; only the timing is host-dependent.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Unverifiable
**Replicate annotations:** r3: "the same range took 13.2 s here".

**Evidence:** r3 scratch `/tmp/claude-1000/s/019119643728/scratchpad/fcr3/`

## Verified clusters

All three replicates Verified each of these (a replicate that did not surface one is noted):

| Cluster | Subject | Replicate verdicts |
|---|---|---|
| V-rows | Override-log rows A5, A16, A11, C4, C6, C8, C9, C12 (`docs/reviews/override-log.md:1136-1143`) | r1=V · r2=V · r3=V |
| V-doc-facts | Research doc: ec055635 log 469,397 bytes / 1,052 rows; roadmap's eight Ideas; 16 wide rows (11/5); 3 no-path rows; 405 PR-ref-only rows / 158 KB; land/check/names 36-116 rows; 145 / 48 rows; assurance-contract :235 | r1=V · r2=V · r3=V |
| V-measure | Research doc measurement table (29eb7c4b, 7cbad4ec, 7c60c192, 7f10210e), 259 `path` rows on c62c12bc, 25.6% / 6.7% medians (re-derived 25.7% / 7.0% after later script changes), 117k / 39k / 78k tokens, option [2] figures | r1=V · r2=V · r3=V |
| V-git | `--right-only` for A...B; default hunk-header behaviour; installed path `~/.claude/scripts` links to `/opt/claude-workflows/scripts`, which install.sh / Dockerfile ship; the copy is absent today and exits 2 | r1=V · r2=V · r3=V |
| V-header | Script header rules, `L<line> <rules>` layout, exit 0 / `--help` / exit 2 list / crash exit 1 | r1=V · r2=V · r3=V |
| V-diff | R6's fix (bytes, split on `\n`): every probed diff shape (\f, \v, \x1c-\x1e, U+0085, U+2028/9, lone \r, CRLF, NUL, invalid UTF-8, quoted / spaced names, no final newline, submodule, criss-cross, noprefix / mnemonicPrefix / color.ui, a pure move under `diff.renames=false`) keeps its row | r1=V · r2=V · r3=V |
| V-comments | Inline comments at `:64`, `:80`, `:84-85`, `:191`, `:194`, `:197`; `diff_facts`, `distinctive`, `names_any` docstrings | r1=V · r2=V · r3=V |
| V-skill | SKILL.md Step 3.5 text (installed copy, range forms, output description, fallback conditions), Important Reminders bullet; rubric.md `Scan:` two forms; fixture and the suites that read it; review-fix-loop.md sentence | r1=V · r2=V · r3=V |
| V-tests | Bats header and six case names; fixture comments; mutation runs: removing either half of R6's fix, `--text`, header-only-before-hunk or the fixed prefixes each fails the golden test; suite 6/6 | r1=V · r2=V · r3=V |
| V-commits | aa3530c3 (402 code lines, listed doc changes, 12 rows), 36a87982 (400 lines, either-half claim), 1ed1641f, 5789b3ff, 3a725bde, 7f10210e (399 lines, 184 rows), markers 1ac03417 / d1a1f380 | r1=V · r2=V · r3=V (markers r3 only) |

## Escalations

- `scripts/override-log-prefilter.py:126`, `:139` (r1, r2, r3; addressee security-reviewer / orchestrator): log-side `splitlines()` and the unconditional `|---` skip; one exit-0 loss of read input (Claim 1).
- `scripts/override-log-prefilter.py` crash path (r2 E9; addressee orchestrator): under `PYTHONIOENCODING=ascii` the script prints its summary line and then crashes with exit 1; Step 3.5's non-zero rule catches it, but a caller that checks only the first line would not.

## Verdict stability

- Clusters: 64 (10 sections above plus 54 Verified clusters counted at claim level).
- All reporting replicates agreed: 57.
- Disagreed (7): Claim 1 (V/MA/V), Claim 3 (MA/MA/V), Claim 4 (MA/V/V), Claim 5 (V/V/MA), Claim 6 (V/MA/MA), Claim 8 (V/MA/V), Claim 10 (V/V/U).
- Agreement rate: 57/64 = 89%. Every disagreement is between Verified and a softer verdict; none involves Incorrect.

## Submitted Claims

Stage 2.5 (k=1, opus), from `code-fact-check-submitted-claims-2026-12-15-override-log-prefilter.md`: claims 11-14 from security-reviewer, 15 from performance-reviewer. 11-14 Verified (executed); 15 Mostly accurate (executed).

### Claim 11: "R6's diff-side fix keeps a changed line whole when it holds U+2028, \x1c, U+0085 or \v"

**Submitted by:** security-reviewer
**Location:** `scripts/override-log-prefilter.py:62-71`, `scripts/override-log-prefilter.py:80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff side only: `git()` returning bytes decoded as UTF-8, and `diff_facts` splitting on `"\n"`, for the four named separators on `+` lines in a prose file (`mention`) and in a code file (`ident`). It does not establish the log side (`read_rows` at `:126` still uses `splitlines()`, so a log row holding one of these characters is split; the run then fails closed with exit 2, tested below). It does not cover separators outside the four named (`\x1d`, `\x1e`, U+2029; `\f`/`\r` are covered by the bats golden case), lone non-UTF-8 bytes such as a bare `0x85` (decoded to U+FFFD, not run), or the `--name-only`/`rev-list` outputs, which split on `\0` and whitespace.

The fix reads git's output as bytes and decodes it without text-mode newline handling:

```python
# scripts/override-log-prefilter.py:62-71
def git(args, cwd):
    try:
        # Bytes: text mode would turn a stray \r inside a line into a newline.
        res = subprocess.run(["git", *args], cwd=cwd, capture_output=True)
    except OSError as exc:
        raise PrefilterError(f"git could not run: {exc}") from exc
    if res.returncode != 0:
        last = (res.stderr.decode(errors="replace").strip().splitlines() or ["no message"])[-1]
        raise PrefilterError(f"git {' '.join(args)} exited {res.returncode}: {last}")
    return res.stdout.decode(errors="replace")
```

and the diff loop splits on `"\n"` only:

```python
# scripts/override-log-prefilter.py:80 (excerpt ends :80; enclosing diff_facts() continues to :102 — read)
    for line in diff_text.split("\n"):  # not splitlines(): \f or \r inside a line
```

The rest of `diff_facts` (`:81-102`, read) sends a `+`/`-` line's text to `PATH_RE` (mentions, unless the file is under `docs/reviews/`) and, for non-prose files, to `NAME_RES` (idents). So a line kept whole has its tail scanned like its head.

Execution. For each separator, a fixture repo was built with two changed lines: `see<SEP>hooks/guard.py now` in `docs/working/notes.md` and `echo a<SEP>my_func_name` in `scripts/t.sh`. A two-row log names `hooks/guard.py:10` and `my_func_name`. `od -c` confirmed the raw diff bytes carry each separator inside the `+` line (`342 200 250`, `034`, `302 205`, `\v`). Results:

| Separator | aa3530c3 | 1ed1641f (pre-R6, `splitlines()`) |
|---|---|---|
| U+2028 | exit 0, `2 of 2 rows`: L5 `mention`, L6 `ident` | exit 0, `0 of 2 rows`, `# no row reaches this diff by any rule` |
| `\x1c` | exit 0, `2 of 2 rows`: L5 `mention`, L6 `ident` | exit 0, `0 of 2 rows` |
| U+0085 | exit 0, `2 of 2 rows`: L5 `mention`, L6 `ident` | exit 0, `0 of 2 rows` |
| `\v` | exit 0, `2 of 2 rows`: L5 `mention`, L6 `ident` | exit 0, `0 of 2 rows` |

The pre-fix script dropped both tails with exit 0, which is the R6 failure. The fixed script keeps each line whole for all four separators.

Log-side residue, executed in the claim 14 probe: a log row `| 2026-01-01 | `a` | text<U+2028>more | x | y | r |` makes the script exit 2 with `sep-log.md:6 is not a dated table row; read the log in full`. Log-side splitting therefore fails closed, as H2 requires, but this claim's "diff-side" qualifier is load-bearing.

- Command: `timeout 120 bash probe.sh "$D/new.py" "$D/old.py" "$D"`, which runs `python3 <script> --range main...HEAD --branch none` in each fixture repo
- cwd: `/tmp/claude-1000/s/019119643728/scratchpad/fc-sub-c11.k8CDY8` (fixture repos under it)
- Exit: 0 (probe); per-run exits in the table
- Timestamp: 2026-12-15T19:06:06Z

**Evidence:** `scripts/override-log-prefilter.py:62-71`, `scripts/override-log-prefilter.py:74-102`, `scripts/override-log-prefilter.py:123-126`; captured output `/tmp/claude-1000/s/019119643728/scratchpad/fc-sub-c11.k8CDY8/c11-output.txt`; log-side run in `/tmp/claude-1000/s/019119643728/scratchpad/fc-sub-c14.9rEyy2/c14-output.txt`
**Legibility-target:** for-orchestrator-synthesis

---

### Claim 12: "`--range` reaches git only as an argv element: no shell, a leading `-` refused, `--` after the range"

**Submitted by:** security-reviewer
**Location:** `scripts/override-log-prefilter.py:185-199`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's handling of the `--range` value from argparse to every git call: list argv, no shell, the leading-`-` refusal, and the trailing `--` on all three git calls that take the range. It does not establish the shell line the orchestrator types from SKILL.md Step 3.5 (`--range <scope>` is substituted into a Bash-tool command line that a shell does parse, outside the script). Git still reads the value as revision syntax (`@{...}`, `:/text`, `^!`), which the script does not narrow. `--log` and `--branch` are out of scope: `--branch` never reaches git, and `--log` goes only to `open()`.

```python
# scripts/override-log-prefilter.py:185-199 (excerpt; enclosing main() runs :171-220 — read)
        if args.rng.startswith("-") or ".." not in args.rng:
            raise PrefilterError(f"range {args.rng!r} is not A..B or A...B")
        top = git(["rev-parse", "--show-toplevel"], os.getcwd()).strip()
        ...
        names = git(["diff", "--name-only", "-z", "--no-renames", args.rng, "--"], top)
        ...
        diff = git(["diff", "--no-color", "--no-ext-diff", "--no-textconv", "--text", "-M",
                    "--src-prefix=a/", "--dst-prefix=b/", args.rng, "--"], top)
        ...
        commits = git(["rev-list", *side, args.rng, "--"], top).split()
```

(The `...` lines elide `:188-191`, `:193-194` and `:197-198`, all read. None of them passes `args.rng` to a subprocess.) The only subprocess call is `subprocess.run(["git", *args], cwd=cwd, capture_output=True)` at `:65`, with a list and no `shell=` argument. A grep of the whole file for `shell` returns no code hit.

Execution. A `git` shim placed first on `PATH` logged each call's argv elements in brackets, then exec'd the real git. The fixture repo has one changed file.

| `--range=` value | Exit | git calls logged |
|---|---|---|
| `main...HEAD` | 0 | `diff [...] [main...HEAD] [--]` twice and `rev-list [--right-only] [main...HEAD] [--]`, each range one element followed by `[--]` |
| `-x..y` | 2, `is not A..B or A...B` | none |
| `--output=OUT..HEAD` | 2, `is not A..B or A...B` | none |
| `main..--output=OUT2` | 2, git `bad revision 'main..--output=OUT2'` | `[main..--output=OUT2] [--]`, one element, not read as an option |
| `$(touch PWNED1)..HEAD` | 2, git `bad revision` | one element, verbatim |
| `main..HEAD;touch PWNED2` | 2, git `bad revision` | one element, verbatim |
| ``main..HEAD`touch PWNED3` `` | 2, git `bad revision` | one element, verbatim |

After all runs, `ls` of the fixture repo and the temp dir found no `PWNED*` or `OUT*` file.

- Command: `timeout 120 bash probe.sh "$D"`, with a PATH-shimmed git, running `python3 new.py "--range=$rng" --branch none` per value
- cwd: fixture repo `/tmp/claude-1000/s/019119643728/scratchpad/fc-sub-c12.uZI7Mg/repo`
- Exit: 0 (probe); per-run exits in the table
- Timestamp: 2026-12-15T19:06:22Z

**Evidence:** `scripts/override-log-prefilter.py:62-71`, `scripts/override-log-prefilter.py:171-220`; captured output `/tmp/claude-1000/s/019119643728/scratchpad/fc-sub-c12.uZI7Mg/c12-output.txt`
**Legibility-target:** for-orchestrator-synthesis

---

### Claim 13: "With the installed copy `~/.claude/scripts/override-log-prefilter.py` missing, as it is today, the SKILL.md Step 3.5 command exits non-zero, so Step 3.5 reads the log in full"

**Submitted by:** security-reviewer
**Location:** `skills/code-review/SKILL.md:173`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers three things on this host today: the installed copy is absent, the exact Step 3.5 command exits non-zero with empty stdout, and SKILL.md's text routes that outcome to a full read. It does not establish that an orchestrator model obeys the instruction (prose, not a gate) or behaviour once an image with the installed copy exists. It also does not cover a host where `~/.claude/scripts` is not this read-only `/opt` link.

Step 3.5's fallback text:

> Read `docs/reviews/override-log.md` in full instead when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary (do not pipe it or drop its stderr, which names what it could not read; a missing installed copy fails the same way). — `skills/code-review/SKILL.md:173`

Execution (captured):

```
$ ls -l ~/.claude/scripts/override-log-prefilter.py
ls: cannot access '/home/node/.claude/scripts/override-log-prefilter.py': No such file or directory
$ readlink -f ~/.claude/scripts
/opt/claude-workflows/scripts
$ (cwd worktree) python3 ~/.claude/scripts/override-log-prefilter.py --range main...HEAD --branch feat/override-log-prefilter
exit 2
stdout bytes: 0
stderr:
python3: can't open file '/home/node/.claude/scripts/override-log-prefilter.py': [Errno 2] No such file or directory
```

Both of Step 3.5's triggers fire: the exit is non-zero, and the first output line is not the summary because stdout is empty. The stderr line is the text the rubric's `Scan: full read (<the stderr line ...>)` would carry. `/opt/claude-workflows/scripts` is `dr-xr-xr-x root`, so the branch cannot install the copy itself.

- Command: `timeout 30 python3 ~/.claude/scripts/override-log-prefilter.py --range main...HEAD --branch feat/override-log-prefilter`
- cwd: `/workspace/.worktrees/wt-2026-12-14-override-log-prefilter`
- Exit: 2
- Timestamp: 2026-12-15T19:06:29Z

**Evidence:** `skills/code-review/SKILL.md:173`; captured output `/tmp/claude-1000/s/019119643728/scratchpad/fc-sub-c13.C7bHzB/c13-output.txt`
**Legibility-target:** for-orchestrator-synthesis

---

### Claim 14: "The script opens the log read-only and never writes it"

**Submitted by:** security-reviewer
**Location:** `scripts/override-log-prefilter.py:123-128` (whole file)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every file operation the script performs on the log path: the one `open()` in default read mode, `os.path.getsize`, and no write, rename or delete call anywhere in the file. Its git subcommands (`rev-parse`, `branch --show-current`, `diff`, `rev-list`) were also run and observed. It does not establish what a caller does with the script's stdout (a shell redirect onto the log is outside the script), and it does not cover any `.git/` side effects of the git subcommands, which do not touch the log.

```python
# scripts/override-log-prefilter.py:123-128 (excerpt ends :128; enclosing read_rows() continues to :146 — read)
def read_rows(log_path):
    try:
        with open(log_path, encoding="utf-8") as fh:
            lines = fh.read().splitlines()
    except (OSError, UnicodeDecodeError) as exc:
        raise PrefilterError(f"cannot read the log {log_path}: {exc}") from exc
```

`open()` gets no mode, so it opens read-only. A whole-file grep for `open(|write|remove|unlink|rename|shutil|Path(` hits only `:125` (this open) and `:219` (`sys.stdout.write(body)`), plus two docstring lines. The only other use of the log path is `os.path.getsize(log)` at `:214` (paraphrased — no quote available because the claim covers absence of code (no other matching grep results); the grep output is listed in this paragraph).

Execution:
1. On the worktree's own log, sha256 `1982375d…` and mtime `2026-12-15 00:26:57.495368449` were identical before and after a full run (exit 0, `369 of 1068 rows`).
2. A copy of the log, `chmod 444` inside a `chmod 555` directory, run as uid 1000 (non-root, so the permission bits are enforced), gave exit 0 with empty stderr. A write-mode open, or a temp file created next to the log, would have raised `OSError`, which the script maps to exit 2.

- Command: `timeout 60 python3 scripts/override-log-prefilter.py --range main...HEAD --branch feat/override-log-prefilter [--log "$D/ro-log.md"]`
- cwd: `/workspace/.worktrees/wt-2026-12-14-override-log-prefilter`
- Exit: 0 (both runs)
- Timestamp: 2026-12-15T19:06:41Z

**Evidence:** `scripts/override-log-prefilter.py:123-146`, `scripts/override-log-prefilter.py:188`, `scripts/override-log-prefilter.py:205`, `scripts/override-log-prefilter.py:214`, `scripts/override-log-prefilter.py:219`; captured output `/tmp/claude-1000/s/019119643728/scratchpad/fc-sub-c14.9rEyy2/c14-output.txt`
**Legibility-target:** for-orchestrator-synthesis

---

### Claim 15: "R6's fix costs nothing measurable: over the last 40 merges on main, the aa3530c3 script prints the same summary line as the 3a725bde script on all 40, runtime median 0.13 s vs 0.14 s"

**Submitted by:** performance-reviewer
**Location:** `scripts/override-log-prefilter.py:62-80`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers output equality and single-run wall time of three script versions (aa3530c3, 3a725bde, 1ed1641f) over main's last 40 merges as of cd05da1f, run with identical inputs (the worktree's log, 1068 rows; `--branch` from each merge subject). It does not establish the reviewer's own run (main may have moved, and its log and `--branch` inputs are not recorded). It does not establish timing beyond one sample per merge on a loaded host (load average 18-20). It also does not measure R6's benefit: none of the 40 diffs carries the separators claim 11 tests, so identical output is the expected result.

Result over the 40 merges (`git log --merges -n 40 refs/heads/main`, main at `cd05da1f`; range `<merge>^1...<merge>^2`):

- Output: identical on all 40. On 38, both versions exit 0 and the full stdout is byte-identical, summary line included. On 2 (`2a4eba16`, `d8a13fef`), both versions exit 2 with the same stderr refusal (`names no changed file; read the log in full`) and print **no** summary line. The claim's "prints the same summary line ... on all 40" is therefore literally true on 38. On the other two, neither version prints one, and they agree.
- Baseline: 3a725bde is two script commits before R6's parent. Between them is 1ed1641f (the R3-R5 fixes: `--text`, `in_hunk`, any table line above the header). The comparison therefore spans R3-R6, not R6 alone. Against R6's actual parent, 1ed1641f, full stdout is also identical on all 40, so the attribution to R6 holds.
- Runtime, one run per merge per version: aa3530c3 median 0.119 s (mean 0.135), 3a725bde median 0.125 s (mean 0.137), 1ed1641f median 0.124 s (mean 0.137). The reported 0.13 s vs 0.14 s is not reproduced exactly. It is the same small gap in the same direction, within single-sample noise on this host.

The conclusion holds: no output change on these 40 merges, and no runtime cost. It earns Mostly accurate rather than Verified for three imprecisions: two of the 40 have no summary line, the baseline is not R6's parent, and the timing figures are one host's numbers.

- Command: `timeout 900 python3 -I run.py "$D" "$WT"`. Per merge and per version it runs `python3 pf-<sha>.py --range <M>^1...<M>^2 --branch <from subject> --log "$D/log.md"`, timed with `time.perf_counter()`, versions interleaved per merge
- cwd: `/workspace/.worktrees/wt-2026-12-14-override-log-prefilter` for the script runs; harness in `/tmp/claude-1000/s/019119643728/scratchpad/fc-sub-c15.XmAhfl`
- Exit: 0
- Timestamp: 2026-12-15T19:07:15Z

**Evidence:** `scripts/override-log-prefilter.py:62-80`, `scripts/override-log-prefilter.py:171-220`; captured output `/tmp/claude-1000/s/019119643728/scratchpad/fc-sub-c15.XmAhfl/c15-output.txt`, harness `/tmp/claude-1000/s/019119643728/scratchpad/fc-sub-c15.XmAhfl/run.py`, merge list `/tmp/claude-1000/s/019119643728/scratchpad/fc-sub-c15.XmAhfl/merges.txt`
**Legibility-target:** for-author

---

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved at the output path below, structured per the code-fact-check skill, with a `Commit: aa3530c3` line at the top and a Goal-Alignment Note at the end.
- Answered: yes (merged from three replicates)
- Out of scope: earlier passes' review reports; old commit messages b94b69ca and 437f11fe (Accepted-immutable)
- Escalate: Claim 1's log-side exit-0 loss to the security critic and the synthesis
