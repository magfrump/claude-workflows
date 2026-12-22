Commit: aa3530c3

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-14-override-log-prefilter (branch feat/override-log-prefilter)
**Scope:** Submitted claims 11-15 only (security-reviewer 11-14, performance-reviewer 15), checked against `scripts/override-log-prefilter.py` at aa3530c3 and `skills/code-review/SKILL.md:173`; earlier script versions 3a725bde and 1ed1641f (R6's parent) for claims 11 and 15. Final confirming pass, Stage 2.5, k=1.
**Checked:** 2026-12-15
**Total claims checked:** 5
**Summary:** 4 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

The worktree's `scripts/override-log-prefilter.py` matches aa3530c3 (`git status` shows only untracked review reports). Every probe ran from a `mktemp -d` directory under the session scratchpad (`/tmp/claude-1000/s/019119643728/scratchpad/`) and wrote nothing into the repository. Script versions were taken with `git show <sha>:scripts/override-log-prefilter.py`. Captured outputs live in those scratch directories and are named on each claim's `Evidence:` line. The scratchpad may be cleared later. No process was left running.

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 8 entries) was read. No entry matches these claims. The nearest family is the miscounted totals in entries 26-30 and 33, which is why claim 15's "all 40" was recounted and not taken as given.

---

## Submitted Claims

## Claim 11: "R6's diff-side fix keeps a changed line whole when it holds U+2028, \x1c, U+0085 or \v"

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

## Claim 12: "`--range` reaches git only as an argv element: no shell, a leading `-` refused, `--` after the range"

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

## Claim 13: "With the installed copy `~/.claude/scripts/override-log-prefilter.py` missing, as it is today, the SKILL.md Step 3.5 command exits non-zero, so Step 3.5 reads the log in full"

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

## Claim 14: "The script opens the log read-only and never writes it"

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

## Claim 15: "R6's fix costs nothing measurable: over the last 40 merges on main, the aa3530c3 script prints the same summary line as the 3a725bde script on all 40, runtime median 0.13 s vs 0.14 s"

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

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 15** (`scripts/override-log-prefilter.py:62-80`): the conclusion holds (40 of 40 outputs identical, and identical against R6's parent 1ed1641f too), but 2 of the 40 merges are empty diffs where both versions exit 2 with no summary line. The baseline 3a725bde spans R3-R6, not R6 alone. This host measured medians of 0.119 s vs 0.125 s, not 0.13 s vs 0.14 s.

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a report saved to docs/reviews/code-fact-check-submitted-claims-2026-12-15-override-log-prefilter.md with a `Commit: aa3530c3` line at the top, a `## Submitted Claims` section verdicting only the listed claims, and a Goal-Alignment Note at the end.
- Answered: yes. Claims 11-15 are verdicted, all executed, under `Commit: aa3530c3`, with no harvested claims.
- Out of scope: claims not on the submitted list. The log-side `splitlines()` at `:126` is recorded only as claim 11's residue, because the claim says "diff-side" and the path fails closed (exit 2).
- Escalate: nothing.
- Decisions I made: I verdicted claim 15 against R6's parent 1ed1641f as well as the named 3a725bde, so the R6 attribution is tested directly. I counted the two empty-diff merges, which print no summary line in either version, as an imprecision rather than a mismatch.
