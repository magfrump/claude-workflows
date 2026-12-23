Commit: 3a725bde

# Performance Review: feat/override-log-prefilter (final pass)

**Scope:** whole branch, `ec055635...3a725bde`: `scripts/override-log-prefilter.py`, `skills/code-review/SKILL.md` Step 3.5, `skills/code-review/references/rubric.md`, the bats test
**Date:** 2026-12-14
**Based on:** the orchestrator's fact-check summary for this pass (binary/`-diff` attributes, `-- `/`++ ` lines read as headers, `xfuncname` hunk headers, doc counts). Those are not re-reported. Pass 2 report: `docs/reviews/performance-review-2026-12-14-override-log-prefilter-pass2.md`.

## Data Flow and Hot Paths

Step 3.5 of every code-review pass, loop re-reviews included, runs the script once. The script runs `git rev-parse`, `git branch`, `git diff --name-only`, `git diff -M` and `git rev-list`, parses the patch into `mentions` and `idents`, and tests each of the log's 1,052 rows (469,397 bytes) against the rules. The model then reads the printed rows instead of the whole log, so **output bytes are the cost that matters**; runtime matters only when it is long enough to block a pass or hit the Bash tool's 120 s timeout.

Path temperature: warm. Once per review pass, not per request, but over two inputs that grow: the diff and the append-only log.

All measurements were taken 2026-12-14 on this host against the log at 3a725bde, with the script at 3a725bde run from a scratch copy in a throwaway clone. Raw outputs: `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-override-log-prefilter/perff/`.

- **Last 40 first-parent merges before ec055635** (`<m>^1...<m>^2`): runtime 0.20 s min, 0.27 s median, 0.58 s max. Output median 25.7% of the log by bytes, max 46.0%.
- **`git mv scripts scripts2`** (76 paths): 0.30 s, 304 rows, 147,775 bytes (31%). With a one-line edit appended to each moved `.py`/`.sh`: 0.41 s, 312 rows, 151,069 bytes.
- **One new code file of 8,000 `a_i = b_i` lines**: 0.31 s, 3 rows.
- **Very large range** `3a725bde~1500..3a725bde` (5,818 paths, 4,845 commits): 35.66 s, 1,048 of 1,052 rows, 483,938 bytes. Root range (5,901 paths, 5,989 commits): 35.65 s, 483,972 bytes.

### Status of the pass-2 findings

| Pass-2 finding | Status at 3a725bde | Evidence |
|---|---|---|
| 1. Ident regex rebuilt per (row, ident), cliff past 512 idents | **Fixed** | `:162` is now a token-set intersection; directory rename 60.7 s → 0.30 s; 8,000 idents: killed at 300 s → 0.31 s |
| 2. `mention` harvests paths from `docs/working/` records | Deferred, documented | research doc line 94 names it as a follow-up gated on a recall re-check (S7); median still 25.7% |
| 3. Directory rename turns `ident`/`mention` into near-whole-log output | **Fixed** | content diff now uses `-M` (`:197`); 654 rows/316,200 B → 304 rows/147,775 B |
| 4. Bare basenames and `docs/` tokens match any same-named path | Deferred, documented | same research-doc line 94 |
| 5. `names_any` is rows × tokens × paths, unindexed | Still present | now the dominant cost on very large ranges; see finding 2 below |

## Findings

#### On a very large range the printed rows exceed the full log, and Step 3.5 still reads them instead of the log

**Severity:** Low
**Location:** `scripts/override-log-prefilter.py:212-221`; `skills/code-review/SKILL.md` Step 3.5
**Move:** What's the size of N?
**Classification:** Macro (output grows with the number of changed paths, up to every row plus a per-row prefix) / cold in practice (a range spanning thousands of commits is not a normal review scope)
**Confidence:** High
**Legibility-target:** the code-review orchestrator reading Step 3.5, and the author deciding the fallback rule
**Baseline:** 483,938 bytes printed against a 469,397-byte log (103.1%), 1,048 of 1,052 rows, for `--range 3a725bde~1500..3a725bde`, measured 2026-12-14.

Evidence:
```
    out = [f"L{n} {','.join(tags)} {row}" for n, row, tags in tagged if tags]
    body = "\n".join([header[0], header[1], *out]) + "\n"
    print(f"# override-log-prefilter: {len(out)} of {len(rows)} rows "
          f"(log {os.path.getsize(log)} bytes, rows below {len(body.encode())} bytes); "
```
```
Apply the checks below to the printed rows. Read `docs/reviews/override-log.md` in full instead when the scope is not a git range (`--files`, `--staged`, `--pr`), or when the script exits non-zero or its first output line is not its `# override-log-prefilter:` summary
```

Every printed row carries an `L<line> <rules> ` prefix, so when nearly every row is selected the output is larger than the log it replaces, and the pass pays more tokens than the pre-branch full read plus the script's runtime. The summary line already holds both byte counts, but neither the script nor Step 3.5 compares them. This only bites on very wide scopes (a stale `<sha>..HEAD`, a long-lived branch against an old base); the widest real merge of the last 40 printed 46%.

**Recommendation:** Optional. Either have Step 3.5 read the log in full when the summary's "rows below" bytes reach the log's bytes, or drop the per-row prefix when the share is high. Not needed to merge.

#### `names_any` is unindexed and dominates runtime on very large ranges

**Severity:** Informational
**Location:** `scripts/override-log-prefilter.py:119-122`, called at `:156` and `:160`
**Move:** Count the hidden multiplications
**Classification:** Micro (linear scan of `paths` per row token) / cold in practice (only thousands of changed paths make it visible)
**Confidence:** High
**Legibility-target:** the author, if very large scopes ever matter
**Baseline:** 35.66 s wall for `--range 3a725bde~1500..3a725bde` (5,818 changed paths), measured 2026-12-14; under cProfile, `names_any` took 49.4 s of 71.1 s total (25.8M generator steps). Real merges: 0.20–0.58 s.

Evidence:
```
def names_any(tokens, paths):
    """A token is one of paths, a trailing part of one, or a directory of one."""
    return any(p == b or p.endswith("/" + b) or p.startswith(b + "/")
               for b in (t.rstrip("/") for t in tokens) if b for p in paths)
```
```
    if names_any(tokens, paths):
        tags.append("path")
    elif any("/" in t.rstrip("/") and os.path.dirname(t) in dirs for t in tokens):
        tags.append("subsystem")
    if names_any(tokens, mentions):
        tags.append("mention")
```

This is pass-2 finding 5, unchanged. Cost is about rows × tokens per row × (paths + mentions). With the ident cliff fixed it is now the largest term, but it reaches seconds only at thousands of changed paths, still well under the Bash tool's 120 s timeout at 5,900 paths, and the output at that size is already past the log (finding 1).

**Recommendation:** None needed now. If wide scopes matter, precompute a set of each path, its `/`-suffixes and its directory prefixes, and test each token in O(1).

## Endorsements

- The pass-2 ident cliff is gone: `idents & set(re.findall(r"[\w-]+", row))` tokenises each row once, and an 8,000-ident diff ran in 0.31 s (it was killed at 300 s at 437f11fe). Whether the token set gives exactly the old regex's matches was not checked here. `[unverified — submitted as claim]`
- Building `mentions`/`idents` from a `-M` content diff, while `--name-only` keeps `--no-renames`, cut the directory-rename output from 654 to 304 rows and keeps both names in `paths` for the `path` rule. `[unverified — submitted as claim]`
- On real merges the script runs in 0.20–0.58 s, and a slow or failing run still falls through to the full read, which bounds the damage to the pre-branch cost plus wall time. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Output can exceed the log (103%) on very wide ranges; nothing falls back to the full read then | Low | `scripts/override-log-prefilter.py:212-221`, SKILL.md Step 3.5 | High |
| 2 | `names_any` unindexed; 35.7 s at 5,818 changed paths | Informational | `scripts/override-log-prefilter.py:119-122` | High |

## Overall Assessment

The two pass-2 fixes hold under measurement: the ident check no longer has a cliff (60.7 s → 0.30 s on a directory rename, >300 s → 0.31 s at 8,000 idents), and `-M` halved the rename output. On the last 40 real merges the script runs in under 0.6 s and prints a median 25.7% of the log (max 46%). The remaining items show up only on scopes spanning thousands of commits and are not merge blockers. The biggest token lever left is still pass-2 finding 2 (`mention` from `docs/working/` records, which would bring the median to about 7%), which the research doc correctly defers until the recall check is re-run.

## Goal-Alignment Note

The PR's goal is fewer tokens per review pass with a small, safe runtime and H2's fall-through to the full read. On realistic diffs it meets that goal: about a quarter of the log, under a second. Finding 1 is the one place the goal can invert (more tokens than the full read), and the fix is a one-line comparison against numbers the summary line already prints. Nothing here argues against merging; the deferred `mention` narrowing is the right follow-up for the token goal.
