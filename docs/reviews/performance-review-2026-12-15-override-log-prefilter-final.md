Commit: aa3530c3

# Performance Review: feat/override-log-prefilter (iteration 5, final confirming pass)

**Scope:** whole branch, `git diff refs/heads/main...HEAD` at aa3530c3: `scripts/override-log-prefilter.py`, `skills/code-review/SKILL.md` Step 3.5, `skills/code-review/references/rubric.md`, the bats suite, the fixture, `workflows/review-fix-loop.md`, the research doc and the 12 new override-log rows. Prior review reports under `docs/reviews/` are context only.
**Date:** 2026-12-15
**Based on:** the Stage-1 merged fact-check summary for this pass (`docs/reviews/code-fact-check-report-2026-12-15-override-log-prefilter-final.md`, k=3), and the previous performance report (`docs/reviews/performance-review-2026-12-14-override-log-prefilter-final.md`, at 3a725bde). Settled overrides A11, C8, C14 and C15 are not raised again. Their facts have not changed (see "Status of earlier items").

## Data Flow and Hot Paths

Each code-review pass runs the script once at Step 3.5. It runs five git commands, parses the content diff into `mentions` and `idents` (`diff_facts`, `:74-102`), and tests every log row against the rules (`row_tags`, `:149-168`). The model then reads the printed rows in place of the whole log, so **bytes printed are the cost that matters**. Runtime matters only if it blocks a pass or reaches the Bash tool's 120 s timeout. A run that times out prints no summary line, so Step 3.5 falls through to the full read (H2).

Path temperature: warm. The script runs once per review pass, but over two inputs that grow: the diff and the append-only log, which now holds 1,068 rows and 475,915 bytes at aa3530c3.

Since the last performance pass (3a725bde), the script changed in three places: `--text` on the content diff (1ed1641f, `:195`), `in_hunk` header parsing (1ed1641f, `:79-91`), and R6's fix (36a87982, `:62-71`, `:80`): git output is read as bytes, decoded once and split on `\n` only.

Measurements were taken on this host on 2026-12-15. The script ran from scratch copies of aa3530c3 ("new") and 3a725bde ("old") in a throwaway `--shared` clone, which has since been removed. Every run used the aa3530c3 log. Outputs are in `/tmp/claude-1000/s/019119643728/scratchpad/perf-final-2026-12-15/`.

- **Last 40 first-parent merges on main before cd05da1f** (`<m>^1...<m>^2`). New: median 9.7% of the log by bytes, mean 14.3%, max 43.0%, min 2.1%; runtime median 0.13 s, max 0.27 s. Old: identical output on all 40 merges (0 differ); runtime median 0.14 s, max 0.32 s. (The 25.7% median in the previous report came from an earlier window of 40 merges, before ec055635.)
- **This branch's own default scope** `cd05da1f...aa3530c3` with `--branch feat/override-log-prefilter`: 369 of 1,068 rows, 182,893 bytes (38.4%), 0.29 s, 18 MB peak RSS. Rows per rule: mention 276, subsystem 165, path 54, branch 12, ident 9, nopath 3, commit 3. `mention` drives this, the settled A11 item.
- **Loop-pass form across a merge from main** `36a87982..aa3530c3`: 510 rows, 253,701 bytes (53.3%), 197 changed paths, 152 commits. The two-dot range takes in merge 77169d2f's main-side changes. This comes from Step 1's scope rule (`SKILL.md:119`, unchanged on this branch), and every critic receives the same range. It is noted here, not filed.
- **A new 5 MB random binary file** (`assets.bin`, range `aa3530c3..HEAD`): new 3.29 s, 43 MB, 13 rows (7,448 B). Old 0.16 s, 15 MB, 3 rows (1,197 B).
- **A new 50 MB random binary file**: new 21.11 s, 328 MB peak RSS, 18 rows (9,889 B). Old 0.18 s, 105 MB, 3 rows (1,197 B). In-process split: git plus decode 0.89 s, `diff_facts` 8.43 s, `row_tags` 10.55 s. The decoded diff held 49.9 M characters, 205,558 lines, 21.7 M U+FFFD replacement characters and 204,886 NULs. It yielded 22,085 `mentions` and 3,843 `idents`.

### Status of earlier items

| Item | Status at aa3530c3 | Evidence |
|---|---|---|
| Ident cliff (pass 2 finding 1) | Still fixed | 40 merges at 0.13 s median. The branch's own scope yields 9 ident rows in 0.29 s |
| A11: `mention` reads `docs/working/` and roadmap paths | Deferred, unchanged | 276 of the 369 rows for the branch's own scope carry `mention` |
| C8: bare names and directory tokens | Deferred, unchanged | Not re-measured. The code at `:117-120` is unchanged |
| C14: output larger than the log on huge ranges | Won't-Fix, unchanged | `:211-219` unchanged |
| C15: `names_any` is O(row tokens × paths) | Won't-Fix, unchanged | `:117-120` unchanged. The binary finding below reaches the same function through `mentions` instead of `paths`, from a one-file diff |

## Findings

#### `--text` sends binary blobs through `diff_facts`: a large binary file costs seconds, hundreds of MB and a few spurious rows

**Severity:** Low
**Location:** `scripts/override-log-prefilter.py:195-196` (the `--text` flag); cost lands in `:80-102` (`diff_facts`) and `:158` (`names_any(tokens, mentions)`)
**Move:** What's the size of N? / Count the hidden multiplications
**Classification:** Macro (cost grows with the binary content's size, not with the number of changed paths) / cold (once per review pass; it blocks that pass for its runtime)
**Confidence:** High (measured)
**Legibility-target:** for-author
**Baseline:** 21.11 s wall time and 328 MB peak RSS for one new 50 MB binary file, against 0.18 s and 105 MB with the 3a725bde script (no `--text`). Measured 2026-12-15 on this host. Output: `/tmp/claude-1000/s/019119643728/scratchpad/perf-final-2026-12-15/bin-new.out`.

Evidence:
```
        # Diff config is input: fixed prefixes, no textconv, all text; -M: a move is no edit.
        diff = git(["diff", "--no-color", "--no-ext-diff", "--no-textconv", "--text", "-M",
                    "--src-prefix=a/", "--dst-prefix=b/", args.rng, "--"], top)
```
```
    for line in diff_text.split("\n"):  # not splitlines(): \f or \r inside a line
[... :81-92 header and hunk handling elided ...]
        elif line[:1] in ("+", "-"):
            text = line[1:]
            if not review_record:
                mentions |= clean_paths(PATH_RE.findall(text))
        else:
            continue
        if not prose:
            idents.update(n for rx in NAME_RES for n in rx.findall(text)
                          if distinctive(n))
    return mentions, idents
```
```
    if names_any(tokens, mentions):
        tags.append("mention")
```

1ed1641f added `--text` so that a `-diff` attribute cannot hide a text file's changed lines (R4), and the golden test pins that. The flag also makes git print every byte of a real binary file as `+` lines. `diff_facts` then runs `PATH_RE` and all four `NAME_RES` patterns over them. A `.bin`, `.png` or `.fbx` name is not in `PROSE_EXT`, so the ident patterns run as well. Random bytes produce path-shaped and snake_case-shaped fragments (22,085 mentions and 3,843 idents from 50 MB). Each row token is then tested against every mention in `names_any`, so `row_tags` cost grows with the binary's size. The same holds for `diff_facts`. Measured cost is about 0.42 s/MB end to end, which projects to the 120 s Bash timeout at roughly 280 MB of binary content in one range. Memory grows about 6.5× the blob size (decoded `str` with U+FFFD, plus the line list). Token cost stays small: 10 to 15 spurious `mention` rows (+6 to +9 KB) on top of the 3 `nopath` rows every run prints. Reach: in this repository the only binaries in main's history are a few `Zone.Identifier` files and one `.pyc` (`git log --numstat`), so this repository barely sees it. The installed copy serves code-review in every repository that uses the global skill, though, and a repository that commits image or model assets would pay the cost on every pass whose range adds or changes one. H2 bounds the worst case: a timeout or OOM falls through to the full read, so the loss is wall time plus the pre-branch token cost. No row is lost.

**Recommendation:** Keep `--text`, because R4 depends on it, but stop harvesting from a file once a changed line holds a NUL (`"\0" in text`). That is git's own binary heuristic, and a text file under a `-diff` attribute has no NUL, so R4's case still reads. Reset the flag at each `diff --git ` line, as `prose` is reset. Add a bats case with a small NUL-bearing file whose bytes contain a path-shaped fragment, and assert that it adds no `mention` row. Not needed to merge.

## Endorsements

- R6's fix has no measurable cost on real diffs. Over the last 40 merges the aa3530c3 script printed byte-identical summary lines to the 3a725bde script (0 of 40 differ), with runtime median 0.13 s against 0.14 s. The one extra copy (`bytes` → `str`, `:71`) is linear and was not visible at these sizes. `[unverified — submitted as claim]`
- R6's parse correctness (every probed diff shape keeps its row) is execution-verified by Stage 1. This review adds only the cost side above. `[fact-check: cluster V-diff — Verified]`
- The token saving holds on current merges: median 9.7% of the 475,915-byte log, max 43.0%, so no real merge in the window approaches C14's over-100% case. The branch's own default scope prints 38.4%, mostly through the deferred `mention` input (A11). `[unverified — submitted as claim]`
- `--branch <branch under review>`, now passed by Step 3.5, adds this branch's own rows (12 here). The row count grows by the rows each loop pass appends, not with the log. `[unverified — submitted as claim]`

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `--text` routes binary blobs through `diff_facts` and `names_any`: 50 MB costs 21 s and 328 MB (against 0.18 s), plus 15 spurious rows; about 280 MB reaches the 120 s timeout (falls through to the full read) | Low | `scripts/override-log-prefilter.py:195-196`, `:80-102`, `:158` | High |

## Overall Assessment

The script's performance posture is sound for its purpose. On the last 40 real merges it prints a median 9.7% of the log in about 0.13 s, and R6's bytes-and-`\n` fix left output and runtime unchanged on every one of them. The one new cost since the last performance pass comes from 1ed1641f's `--text`: a large binary in the range adds runtime and memory in proportion to its size, plus a handful of noise rows. It is bounded by H2's fall-through, it barely occurs in this repository, and a NUL check in `diff_facts` fixes it in place without touching R4. The largest token lever is still the deferred A11 narrowing of `mention`, which accounts for most of the branch's own 38.4%. No finding blocks the merge.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/performance-review-2026-12-15-override-log-prefilter-final.md, structured per the performance-reviewer skill, with a `Commit: aa3530c3` line at the top and a Goal-Alignment Note at the end.
- Answered: yes. Output size and runtime were re-measured at aa3530c3, with R6's cost side checked against 3a725bde on 40 merges; one Low finding (`--text` on binaries).
- Out of scope: the loop-pass `<sha>..HEAD` range widening across a main merge (53.3% against 38.4%), a Step 1 scope property shared by every critic; settled A11, C8, C14 and C15 were not re-raised.
- Escalate: nothing
- Decisions I made: measured on the aa3530c3 log for every range, instead of the log as each merge left it; treated the `--text` binary cost as new (it arrived after C15 was decided) rather than as C15, since its N is blob size, not changed paths.
