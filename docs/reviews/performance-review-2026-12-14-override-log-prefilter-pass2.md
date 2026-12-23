Commit: 437f11fe

# Performance Review: feat/override-log-prefilter (pass 2)

**Scope:** whole branch, `ec055635...437f11fe`: `scripts/override-log-prefilter.py`, `skills/code-review/SKILL.md` Step 3.5, `skills/code-review/references/rubric.md`, the bats test, and the research doc's size claims
**Date:** 2026-12-14
**Based on:** the orchestrator's fact-check summary for this pass (`+++` parsing under `diff.noprefix`, single-revision `--range`, ident wording, research-doc counts). Those are not re-reported here.

## Data Flow and Hot Paths

Step 3.5 of every code-review pass, loop re-reviews included, runs the script once. The script runs `git diff --name-only`, `git diff` and `git rev-list` over the range. It parses the whole patch into `mentions` (paths named on changed lines, `docs/reviews/` excluded) and `idents` (definitions and snake_case words on changed non-prose lines). Then it tests each of the log's 1,052 rows (469,397 bytes) against six rules. The model reads the output instead of the whole log, so the **output size is the cost that matters** (about 117k tokens for the full log). Runtime matters less but blocks a review pass.

Path temperature: warm. The script runs once per pass, not per request, but it runs over two inputs that grow without bound: the diff (up to a few thousand lines, or tens of thousands on a rename) and the log (append-only). Under the skill's hot-path gate, a "cold path over large data" is escalated, and I apply that below.

Measurements, all taken on this host with Python 3.11.2 (`re._MAXCACHE` is 512). Raw outputs are in `/tmp/claude-1000/s/793368012320/scratchpad/2026-12-14-override-log-prefilter/perf2/`.

- **Last 40 first-parent merges on main**, each run as `<m>^1...<m>^2` with its branch: runtime 0.06–0.76 s. Output median 25.6% of the log by bytes, max 44.3% (444 rows, 216 KB, merge 6dbe468b). This matches the research doc's 33.5% median over its own 14 cases.
- **Rename of `scripts/` → `scripts2/` in a scratch clone at 437f11fe** (76 paths, 32.5k diff lines): **60.7 s**, 654 of 1,052 rows, 316,200 bytes (67%).
- **Rename of `skills/`** (102 paths, 29.8k lines): 0.48 s, 326 rows, 163 KB.
- **Synthetic repo, rename of 3,000 one-function `.py` files**: 116.4 s, of which about 148 s is projected for the ident loop alone from a 50-row sample, and 2.1 s for `names_any`.
- **Synthetic, one new file with 4,000 `a_i = b_i` lines** (8,000 idents): killed by `timeout 300` with no output.

## Findings

#### Ident rule recompiles one regex per (row, ident) pair, with a cliff past 512 idents

**Severity:** Medium
**Location:** `scripts/override-log-prefilter.py:163-164` (fed by `:104-106`)
**Move:** Count the hidden multiplications; asymptotic behaviour (cliff)
**Classification:** Macro (rows × idents regex builds; the cache thrashes past 512 patterns) / warm path (once per review pass, over a large diff)
**Confidence:** High
**Baseline:** 60.7 s wall for the prefilter on a `git mv scripts scripts2` commit at 437f11fe (864 idents), measured 2026-12-14 in a scratch clone. For comparison: 0.06–0.76 s on the last 40 real merges.

Evidence:
```
    if any(re.search(r"(?<![\w-])" + re.escape(n) + r"(?![\w-])", row) for n in idents):
        tags.append("ident")
```
```
        if not prose:
            idents.update(n for rx in NAME_RES for n in rx.findall(text)
                          if distinctive(n))
```

`row_tags` builds a fresh pattern string for every ident in every row, and most rows miss, so `any` scans all idents. The cost is rows × idents calls to `re.search`. Each one only stays cheap while `re`'s internal cache (512 entries on 3.11) holds every pattern. Past 512 distinct idents the cycle evicts each pattern before it is reused, so every call recompiles.

I measured this against the real 1,052-row log with synthetic idents:

| Idents | Time |
|---|---|
| 50 | 0.75 s |
| 400 | 6.2 s |
| 500 | 8.3 s |
| 520 | 45.4 s |
| 700 | 69.9 s |

The same check done as a set intersection took 0.03 s at every size.

Diffs that reach this cliff are ordinary:
- a rename or move of a code directory (`--no-renames` turns every definition into a removed line and an added line);
- a large generated or vendored code file;
- a non-JSON/YAML lockfile (`Cargo.lock`, `uv.lock`, `poetry.lock` are not in `PROSE_EXT`, so every package name with an underscore becomes an ident).

The cost grows linearly with the log too.

There is a second effect. The Bash tool's default 120 s timeout kills the run when the diff is large enough. Step 3.5 then falls back to the full read, so the pass pays the minutes and still pays the full ~117k tokens.

**Recommendation:** Replace the per-ident regex with a token-set test: `idents & set(re.findall(r"[\w-]+", row))`. Because the pattern's boundaries are `(?<![\w-])`/`(?![\w-])` and every ident is made only of `[\w-]` characters, "matches the pattern" is exactly "is a whole maximal `[\w-]+` run", so the result is the same. Optionally tokenise each row once and reuse the tokens for all rules. A bats case with more than 512 idents under a short `timeout` would pin the fix.

#### `mention` rule over-selects from the unit's own record files (docs/working/), the main driver of output size

**Severity:** Medium
**Location:** `scripts/override-log-prefilter.py:98-101` (only `docs/reviews/` is excluded), `:161-162`
**Move:** What's the size of N? (output size, the PR's headline benefit)
**Classification:** Macro (output grows with how many paths a unit's research doc and brief name, times the rows that cite each hub path) / warm path (every pass)
**Confidence:** High for the size measurement, Medium for the recall side
**Baseline:** median output 25.6% of the log by bytes over the last 40 first-parent merges (max 44.3%), measured 2026-12-14 with the branch's script against today's log.

Evidence:
```
        elif line[:1] in ("+", "-"):
            text = line[1:]
            if not review_record:
                mentions |= clean_paths(PATH_RE.findall(text))
```
```
# Every unit adds its own records here, so sharing the directory says nothing.
RECORD_DIRS = {"docs/working", "docs/working/briefs", "docs/reviews"}
# Review output (rubrics, reports, this log) cites every path the log does.
REVIEW_DIR = "docs/reviews/"
```

The script already accepts that every unit writes its own records: `RECORD_DIRS` keeps `docs/working` out of `subsystem`. But `mention` still harvests every path named on a changed line of a research doc, brief, `questions.md` or roadmap.

Per-file breakdown on real merges:
- 3967c19f: its one research doc alone names 40 paths, which reach 320 rows.
- 0eff7593: `docs/working/questions.md` alone reaches 302 rows, and each brief reaches 80–115.

A few hub paths do most of it. Rows naming `scripts/build-loop.sh` (89 rows), `scripts/lib/dev-cycle-read.sh` (77) and `skills/dev-cycle/SKILL.md` (56) come back whenever any record merely names those files.

Counterfactual over the same 40 merges: dropping `mention` input from files under `docs/working/` and from `docs/roadmap.md` cuts the median from 25.6% to 6.7%. That equals the median with no `mention` rule at all, so almost all of `mention`'s median contribution comes from record files. The max stays 44.0%, because that case is code-driven.

The research doc's own measurement notes this ("this doc's own path mentions drive most rows"), but nothing in the rules addresses it. The output also grows as the log grows, because hub paths gain rows on every review that touches them.

**Recommendation:** Treat changed lines in `docs/working/**` (and `docs/roadmap.md`) like `docs/reviews/`, so they are not a `mention` source. Alternatively, keep them as a source only for design-review-only diffs, where no code path changed. Either change has to be gated on re-running the research doc's 30-citation recall check: the `answers-2026-09-20` rows that justified `mention` came from a design review, which may be exactly the case this cuts.

#### Rename or move of a code directory turns `ident` and `path` into near-whole-log output

**Severity:** Low
**Location:** `scripts/override-log-prefilter.py:195-197` (`--no-renames`), `:104-106`
**Move:** What's the size of N?
**Classification:** Macro (output proportional to every definition in the moved tree) / warm path
**Confidence:** High
**Baseline:** 654 of 1,052 rows, 316,200 bytes (67% of the log) for `git mv scripts scripts2` at 437f11fe; 344 rows tagged `ident`, 162 of them reached by `ident` alone. Measured 2026-12-14.

Evidence:
```
        # --no-renames: a renamed file is its old and its new path.
        names = git(["diff", "--name-only", "-z", "--no-renames", args.rng, "--"], top)
        paths = set(names.split("\0")) - {""}
        diff = git(["diff", "--no-color", "--no-ext-diff", "--no-renames", args.rng, "--"], top)
```

`--no-renames` is right for `paths`: the old name must match rows. But it also makes the patch list every line of every moved file as removed and re-added. So every function in the tree becomes a "changed" ident, and every path in its prose becomes a mention.

A pure move changes no behaviour, so the `ident` and `mention` hits it produces are noise. The output still stays under the full log in this case, so this costs tokens rather than correctness.

**Recommendation:** Build `idents` and `mentions` from a rename-detecting diff (`-M`, where a 100%-similar rename has no hunks), and keep `--no-renames` only for `--name-only`. This also removes most of the first finding's large-diff trigger.

#### Trailing-part matching on common basenames pulls unrelated rows

**Severity:** Low
**Location:** `scripts/override-log-prefilter.py:122-125`
**Move:** What's the size of N?
**Classification:** Micro (a fixed set of rows per common basename) / warm path
**Confidence:** Medium
**Baseline:** no baseline available — flagged as speculative. The row counts below are measured, but the selection's token cost was not separated out.

Evidence:
```
def names_any(tokens, paths):
    """A token is one of paths, a trailing part of one, or a directory of one."""
    return any(p == b or p.endswith("/" + b) or p.startswith(b + "/")
               for b in (t.rstrip("/") for t in tokens) if b for p in paths)
```

A row token like `SKILL.md` (in 16 rows), `install.sh` (13), `CLAUDE.md` (6) or `questions.md` (6) matches any changed or mentioned path with that basename, in any directory. So every skill edit pulls the same 16 `SKILL.md` rows.

Directory tokens `docs/` and `.claude/` (10 rows each) match any path under them. That covers nearly every diff, since every unit adds `docs/working/` records, and it is the constant floor of 12 `path` rows seen on 4-line diffs.

The cost is small today (about 9 KB on trivial diffs) and fixed per basename, but it grows with the log.

**Recommendation:** Require at least one `/` in a row token before using the trailing-part and directory-prefix forms, or exclude top-level directory tokens like `docs/`. Gate this on the recall check, since bare basenames are how rows written as `build-loop.sh:123` get reached.

#### `names_any` is rows × tokens × paths with no index

**Severity:** Informational
**Location:** `scripts/override-log-prefilter.py:122-125`, called at `:157` and `:161`
**Move:** Count the hidden multiplications
**Classification:** Micro / warm path
**Confidence:** High
**Baseline:** 2.14 s for the `names_any` pass over 6,000 changed paths (synthetic 3,000-file rename), 0.08–0.09 s for real 76–102 path renames. Measured 2026-12-14.

Evidence: same lines as the previous finding.

The test is linear in paths per token, so it costs about 1,052 rows × ~6 tokens × P. That is harmless at real sizes and about 2 s at 6,000 paths.

**Recommendation:** None needed now. If the ident fix lands and very large diffs matter, precompute `set(paths)`, a set of every directory prefix and a set of every `/`-suffix, and test each token in O(1).

## Endorsements

- The output is a subset of log rows plus a `L<n> <tags> ` prefix of about 20–30 bytes per row. So it can exceed the full log only when nearly every row is selected, and then by at most about 30 KB (about 6%). The worst real-shaped case I produced was 67%. `[unverified — submitted as claim]`
- On the last 40 merges the script ran in 0.06–0.76 s, and memory is the patch text plus the log, held once (about 2 MB on the largest rename). No resource is held across the run. `[unverified — submitted as claim]`
- The fallback to a full read on a non-zero exit (SKILL.md Step 3.5) bounds the damage of a slow or failed run to the pre-branch cost (one full read) plus wall time. It cannot drop rows. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Ident regex rebuilt per (row, ident); 60 s at 864 idents, more than 300 s at 8,000 | Medium | `scripts/override-log-prefilter.py:163-164` | High |
| 2 | `mention` harvests paths from `docs/working/` records: median output 25.6%, which would be 6.7% without them | Medium | `scripts/override-log-prefilter.py:98-101` | High (size) / Medium (recall) |
| 3 | Directory rename gives 67% of the log via `ident`/`mention` noise | Low | `scripts/override-log-prefilter.py:195-197` | High |
| 4 | Bare-basename and top-dir tokens match any same-named path | Low | `scripts/override-log-prefilter.py:122-125` | Medium |
| 5 | `names_any` rows × tokens × paths, unindexed | Informational | `scripts/override-log-prefilter.py:122-125` | High |

## Overall Assessment

The change delivers its main claim on real diffs: median 25.6% (max 44%) of the log over 40 recent merges, in under a second. Every issue can be fixed inside the script without a structural change.

The most important fix is the ident check (finding 1). It is a one-line change with identical results, and it removes a real cliff that turns a directory move into a minute-plus run, or a timeout followed by a full read anyway.

The biggest remaining token lever is finding 2. Excluding `docs/working/` records as a `mention` source would roughly quarter the median output, but it must be gated on re-running the research doc's recall check, which is also how the branch justified `mention` in the first place.

None of this needs profiling beyond the measurements above.

## Goal-Alignment Note

The PR's goal is token cost per review pass, with a small, safe runtime. Findings 2–4 bear directly on that goal: they are where the printed share comes from, and finding 2 shows that most of today's median comes from the unit's own records rather than from code ties. Finding 1 bears on the "small runtime" side. It also affects tokens, because a timed-out run falls back to the full 117k-token read. No finding argues against merging the approach. Findings 1 and 3 are fixable in this loop; finding 2 changes recall and should go through the recall check first, so it may belong in a follow-up.
