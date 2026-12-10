Commit: 6f46d46a

# Performance Review — feat/first-open-check (review-fix loop pass 2)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (11 files); performance-relevant code is `devcontainer-config/cc-first-open.sh` and its one call site in `devcontainer-config/cc-isolated.sh`
**Date:** 2026-12-06
**Based on:** Stage-1 code-fact-check k=1 at 6f46d46a (fc-summary.md); none of its attention items is a performance claim
**Measurements:** taken by this reviewer on 2026-12-06 in the review sandbox, read-only against `/workspace` (the owner's main checkout) and a synthetic scratch tree. Host load average was 25-27 on 16 cores throughout, so absolute numbers are inflated; ratios between phases are the useful part.

## Data Flow and Hot Paths

`fo_launch` runs once per `cc-isolated` launch, on the host, synchronously before `devcontainer up` (`cc-isolated.sh:927`); `fo_trust` runs the same `fo_check` once per `--trust-config`. Neither is a request path, but the launch is interactive: the owner waits on it before the session starts, so this is a cold path that blocks a latency-sensitive operation and runs over checkout-sized data (the hot-path gate's escalation case).

Per launch the cost is: (1) one `find` over the whole checkout (`.git` pruned) with about 20 `-path`/`-name` predicates, capped by `FO_TIMEOUT`; (2) a second unbounded-depth `find -mindepth 41 -print -quit`, also under `FO_TIMEOUT`; (3) a bash loop over every matched path, forking per file: `readlink`+`sha256sum`+`cut` (fo_rec), `awk` (front matter), `grep` for skills/agents/commands; `wc`, `mktemp`, two `jq` runs (plus one per MCP server) for each settings or `.mcp.json` file; `grep` per instruction file; (4) a re-hash of every resolved hook target; (5) when settings stay off, the screen re-parses every settings file with `jq .`.

Measured on the owner's main checkout (456,520 entries outside `.git`, 22 settings files, 34 digest records, 77 instruction lines): `fo_check` 10.6 s in one run, `fo_scan` 15.1 s in another (research doc `:90` recorded 4.4 s on an unloaded host). Phase split of the 15.1 s run: main walk 6.3-6.7 s, depth walk 0.8-0.9 s, `fo_jq` 5.8 s for 22 calls, `fo_rec` 0.29 s for 34 calls, remainder about 1.6 s.

## Findings

#### 1. FO_TIMEOUT bounds only the walks; the per-file loop after them is unbounded in time and costs up to ~22 minutes at the FO_MAX_FILES cap

**Severity:** Medium
**Location:** `devcontainer-config/cc-first-open.sh:213-263` (fo_scan loop), `:111-173` (fo_jq), `:23`, `:226`
**Move:** Hidden multiplication / size of N
**Classification:** Macro (cost linear in matched files with a high per-file constant, cap 5000) / Cold path that blocks the interactive launch (`cc-isolated.sh:927`, before `devcontainer up`)
**Confidence:** High (per-file costs measured; the cap arithmetic follows from the code)
**Baseline:** 264 ms per `fo_jq` call (22 calls, 5.8 s) on the owner's main checkout, and 8.1 ms per skill-style file (1,000 files, 8.06 s for `fo_rec` + `fo_frontmatter_runs` + `grep`) on a synthetic tree; both measured by this reviewer 2026-12-06 at load average ~26.
**Evidence:**
```
FO_MAX_FILES="${FO_MAX_FILES:-5000}"    # matching files
FO_TIMEOUT="${FO_TIMEOUT:-60}"          # seconds for each walk
...
  ( cd -- "$FO_WS" && timeout "$FO_TIMEOUT" find . -maxdepth "$FO_MAX_DEPTH" ...
...
  while IFS= read -r -d '' p; do
    ...
        FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p"; FO_SETTINGS+=("$p")
        ...
          *.mcp.json) fo_jq "$d" "$p" mcp || break ;;
```
(loop excerpt; the loop body continues to `:261`, then `:263` re-hashes FO_NAMED)

**Legibility-target:** the branch author and the owner reading the guide's description of the caps: "FO_TIMEOUT" reads as a bound on the check, and it is a bound on the two `find` runs only.

The two `find` runs are under `timeout`, but the classification loop is not, and its per-file cost is fork-dominated. The walk admits up to `FO_MAX_FILES` = 5000 matched files. At the measured costs that is about 40 s when they are all skill files (5000 x 8.1 ms) and about 1,320 s, 22 minutes, when they are all small valid settings files (5000 x 264 ms; `fo_jq` breaks only on an error, so `{}` files pass). A real checkout already pays 5.8 s of `jq` for 22 nested `settings.local.json` files. The failure is benign (settings stay off, Ctrl-C ends the launch), so this is about launch latency and a slow-launch nuisance from a crafted checkout, not about safety.

**Recommendation:** Either cap the loop too (check `$SECONDS` against a deadline in the loop and set `FO_ERR` when it passes, which keeps the fail-closed H2 shape), or lower the per-file constant (Finding 2), or both. Fix the comment at `:23` so it does not read as a bound on the whole check.

#### 2. Two to four jq processes per settings file, where one would do

**Severity:** Low
**Location:** `devcontainer-config/cc-first-open.sh:113-114`, `:152-153`, `:159-162`, `:313`
**Move:** Serialization tax (the same file parsed repeatedly)
**Classification:** Micro (process start and program compile per file) / Cold path blocking launch, multiplied by the count of settings files
**Confidence:** Medium (per-call total measured; the split between jq start-up and compiling the long program is inferred, not profiled)
**Baseline:** 264 ms per `fo_jq` call, 22 calls = 5.8 s of a 15.1 s `fo_scan` on the owner's main checkout; a bare `jq -s length` on a small file is ~35 ms (10 runs, 0.355 s); measured by this reviewer 2026-12-06 at load average ~26.
**Evidence:**
```
  if [ "$("$FO_JQ" -s length "$FO_WS/$f" 2>/dev/null)" != 1 ]; then FO_ERR="$f is not one valid JSON value"; return 1; fi
...
  if ! "$FO_JQ" -j --arg inert "$FO_INERT" --arg helpers "$FO_HELPERS" --arg envok "$FO_ENV_OK" \
         "$prog"' | .[] | gsub("\u0000"; "\\0"), "\u0000"' "$FO_WS/$f" > "$recs" 2>/dev/null; then
...
      ARGV) a=(); argv="$(mktemp)"
            if "$FO_JQ" -j '.[] | gsub("\u0000"; "\\0"), "\u0000"' <<< "$v" > "$argv" 2>/dev/null; then
...
    "$FO_JQ" . "$FO_WS/$f" 2>/dev/null | scan_vis \
```

**Legibility-target:** the branch author, when choosing whether to fold the passes.

Each settings or `.mcp.json` file is parsed by `jq -s length` (validity), then by the main program, then once more per MCP stdio server to split its argv, and once more by `jq .` in `fo_screen` when settings stay off. That is 2 + servers + 1 processes per file, plus `wc` and `mktemp` forks, and the main program text is recompiled per file. The one-value check can be folded into the main call (for example `-n` with `input` and a `try input` probe for a second value), and the ARGV records can be emitted already NUL-split by the main program, which leaves one `jq` per file on the decision path. The screen pass only runs when settings stay off and is bounded by output, so it can stay.

**Recommendation:** Fold the validity check and the argv split into the main `jq` call, keeping the write-whole-output-to-a-file-first rule at `:149-150`; re-time on the owner's checkout against the 5.8 s baseline.

#### 3. The main walk evaluates about 20 glob predicates on every entry of the checkout

**Severity:** Low
**Location:** `devcontainer-config/cc-first-open.sh:213-219`
**Move:** Asymptotic vs constant (constant per entry, entries = the whole checkout)
**Classification:** Micro (per-entry predicate cost) / Cold path blocking launch, over checkout-sized data (456,520 entries on the owner's main checkout, nested worktrees and `node_modules` included)
**Confidence:** Medium (two timed runs each; the comparison predicate is not equivalent as written, see below)
**Baseline:** main walk 6.3 s and 6.7 s on `/workspace` (456,520 entries outside `.git`), versus 3.5 s for a walk with one `-path '*/.claude/*'` plus the `-name` tests; measured by this reviewer 2026-12-06 at load average ~26.
**Evidence:**
```
      \( -path '*/.claude/settings.json' -o -path '*/.claude/settings.local.json' -o -path '*/.claude/skills/*' \
         -o -path '*/.claude/agents/*' -o -path '*/.claude/commands/*' -o -path '*/.claude/workflows/*' \
         -o -path '*/.claude/rules/*' -o -path '*/.claude/CLAUDE.md' -o \( \( -name .claude -o -path '*/.claude/*' \) -type l \) \
         -o -name .mcp.json -o -name CLAUDE.md -o -name CLAUDE.local.md -o -name AGENTS.md -o -name .gitattributes \
         -o -name .gitmodules -o -name .lfsconfig -o -path '*/.vscode/tasks.json' -o -name .envrc -o -name .devcontainer \) \
```

**Legibility-target:** the branch author; and the owner, who sees the launch delay on a large checkout.

A non-matching file (almost every file) is tested against every alternative, and the ten `-path '*/.claude/...'` globs each scan the full path string. One `-path '*/.claude/*'` alternative, with the existing `case` at `:233-259` doing the classification, roughly halved the walk in the test above. The cheaper walk prints more paths (11,995 versus the real predicate's set on this checkout, because it matches every file under any `.claude/`), so the `case` would need an explicit "ignore" arm for `.claude/` files that are neither modelled nor links, and the `FO_MAX_FILES` count would have to be taken after that filter. This also moves the main walk further from the 60 s `FO_TIMEOUT` cliff: at the measured ~14 us per entry under load, about 4 million entries would time out and turn settings off.

**Recommendation:** Optional. If launch time on the owner's checkout matters, collapse the `.claude` globs into one test and classify in bash; keep the current predicate if its exactness is worth more to the reviewers of H2 than 3 s.

#### 4. The depth check is a second full traversal, without the .git prune

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:222`
**Move:** Work in the wrong place (a second pass for a property the first pass could report)
**Classification:** Micro (one extra traversal) / Cold path
**Confidence:** High
**Baseline:** 0.84-0.89 s per run on `/workspace` (515,887 entries including `.git`), measured by this reviewer 2026-12-06 at load average ~26.
**Evidence:**
```
  elif ! deep="$(cd -- "$FO_WS" && timeout "$FO_TIMEOUT" find . -mindepth "$((FO_MAX_DEPTH + 1))" -print -quit 2>/dev/null)"; then
```

**Legibility-target:** the branch author.

On any checkout within the cap, `-print -quit` never fires, so this walks every entry, `.git` included, to find nothing. Running the main walk with `-maxdepth $((FO_MAX_DEPTH + 1))` and an extra `-mindepth $((FO_MAX_DEPTH + 1)) -print0` alternative emitting a marker (or checking depth in the bash loop) would answer the same question in one pass. Note it would then count deep paths only outside `.git`, which differs from today's behaviour.

**Recommendation:** Fold into the main walk only if Finding 3 is taken up; on its own it is under a second.

#### 5. Hook targets are hashed once per reference

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:82`, `:263`, `:291`
**Move:** Hidden multiplication
**Classification:** Micro / Cold path
**Confidence:** High
**Baseline:** no baseline available — flagged as speculative (8.6 ms per `fo_rec` call measured, 34 calls 0.29 s, but no checkout measured with many repeated hook targets)
**Evidence:**
```
  FO_NAMED+=("$FO_T")
...
  for p in "${FO_NAMED[@]}"; do fo_rec "$p"; done
...
  FO_DIGEST="$(printf '%s\n' cc-first-open-v1 "${FO_REC[@]}" | LC_ALL=C sort -u | sha256sum | cut -d' ' -f1)"
```

**Legibility-target:** the branch author.

A script named by N hooks is read and hashed N times, and the duplicates are removed only at digest time by `sort -u`. With the cap at 5000 files this is at most a few seconds and usually nothing; deduplicating `FO_NAMED` with an associative array before `:263` removes it.

**Recommendation:** Deduplicate if touching the loop anyway; not worth a change on its own.

## Endorsements

- The walk writes NUL-separated output to a temp file and counts matches with `tr -cd '\0' | wc -c` before the loop starts, so an over-cap checkout fails before any per-file fork [read: devcontainer-config/cc-first-open.sh:213-230]
- `FO_MAX_BYTES` is checked with `wc -c` before any `jq` parse of a settings file, so a single huge file is refused without being parsed [read: devcontainer-config/cc-first-open.sh:113]
- Screen output is bounded: `FO_SHOW` lines per group and 200 lines per settings file [read: devcontainer-config/cc-first-open.sh:272-280, 311-315]
- The walk prunes `.git`, the largest directory the check never needs to read [read: devcontainer-config/cc-first-open.sh:213]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | FO_TIMEOUT bounds only the walks; per-file loop unbounded (~22 min at the cap) | Medium | `cc-first-open.sh:213-263`, `:111-173` | High |
| 2 | 2-4 jq processes per settings file | Low | `cc-first-open.sh:113-114`, `:152-162`, `:313` | Medium |
| 3 | ~20 glob predicates on every checkout entry | Low | `cc-first-open.sh:213-219` | Medium |
| 4 | Depth check is a second full traversal | Informational | `cc-first-open.sh:222` | High |
| 5 | Hook targets hashed once per reference | Informational | `cc-first-open.sh:82`, `:263` | High |

## Overall Assessment

The check is linear in the checkout and every growth axis has a cap, so there is no structural problem. The cost sits in per-file process forks rather than in the walk's complexity, and the one control that reads as a time bound, `FO_TIMEOUT`, does not cover that part. The owner's main checkout already takes 10-15 s under load (4.4 s unloaded per the research doc), split about evenly between the main walk and `jq`. The most important fix is Finding 1: add a deadline to the classification loop that fails closed, or fix the comment, so the documented bound matches behaviour. Findings 2 and 3 are fixable in place and together would remove most of the measured launch delay. Re-time on an unloaded host before and after, since every number here was taken at load average ~26.

## Goal-Alignment Note

The PR's goal is a fail-closed first-open check that does not get in the way of ordinary launches. Nothing found here weakens the fail-closed property: every slow path ends with settings off or with the owner pressing Ctrl-C. The tension is between the second half of the goal and the cost: a check that adds 5-15 s to every launch of a large checkout (including the owner's own, acknowledged ones, which are re-walked and re-hashed on every launch) taxes the attention budget the repo cares about. Findings 1-3 address that without loosening any H2 rule. None of the findings asks for pruning `node_modules` or nested worktrees from the walk, which would be faster but would let configuration hide there.
