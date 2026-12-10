Commit: d7a87e99

# Performance Review — feat/first-open-check (review-fix loop pass 3, final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (10 files); the performance-relevant code is `devcontainer-config/cc-first-open.sh` and its call sites in `devcontainer-config/cc-isolated.sh` (`:927`, `:887`)
**Date:** 2026-12-06
**Based on:** Stage-1 code-fact-check k=3 at d7a87e99 (fc-summary.md; merged report `docs/reviews/code-fact-check-report-2026-12-06-first-open-check.md`), and this reviewer's pass-2 report `docs/reviews/performance-review-2026-12-06-first-open-check.md`
**Measurements:** taken by this reviewer on 2026-12-06 in the review sandbox (16 cores, load average 7-12 during the runs, mawk as `awk`), on synthetic trees in the scratch directory, calling the branch's own `fo_jq` and `fo_rec` by sourcing `cc-first-open.sh`. Numbers are inflated by load; ratios are the useful part.

## Data Flow and Hot Paths

Unchanged from pass 2: `fo_launch` runs once per `cc-isolated` launch, on the host, before `devcontainer up` (`cc-isolated.sh:927`), and `fo_trust` runs the same `fo_check` once per `--trust-config` (`:887`). It is a cold path that blocks an interactive operation over checkout-sized data, which is the hot-path gate's escalation case. The threat model for the slow cases below is a foreign checkout the owner opens, which is the case this check exists for.

What changed since pass 2 (cdc29a3d): `fo_scan` sets `end=$((SECONDS + FO_TIMEOUT))` after the walks (`:242`) and checks it at the top of each iteration of the matched-file loop (`:245`), setting `FO_ERR` and breaking when it passes. That closes pass-2 finding 1 for the case it described (many matched files). The phases are now: main walk (under `timeout`, 60 s), depth walk (under `timeout`, 60 s), matched-file loop (deadline polled between files, 60 s), then the named-script hashing at `:279` and the install-file probe at `:280-283`, which have no deadline. A check that runs out of time ends with settings off (fail-closed), so every finding below is about how long the owner waits, not about safety.

## Findings

#### 1. The deadline is checked between files only, and one settings or .mcp.json file can fan out into thousands of forks

**Severity:** Medium
**Location:** `devcontainer-config/cc-first-open.sh:164-179` (the record loop inside `fo_jq`), `:245`, `:254-255`
**Move:** Hidden multiplication / size of N
**Classification:** Macro (cost linear in the records of one file, about 35,000 at the 1 MiB `FO_MAX_BYTES` cap, with a fork-heavy constant) / Cold path that blocks the interactive launch
**Confidence:** High (per-record costs measured on the branch's own `fo_jq`; the extrapolation to the cap is linear arithmetic, and the measured growth from 300 to 1000 servers was linear or better)
**Baseline:** `fo_jq` on one `.mcp.json` of 1,000 stdio servers (29,906 bytes): 28.5 s, i.e. 28.5 ms per server; on one settings file of 1,000 hooks (62,038 bytes): 1.6 s, i.e. 1.6 ms per hook; measured by this reviewer 2026-12-06 at load average ~10.
**Evidence:**
```
  end=$((SECONDS + FO_TIMEOUT))
  while IFS= read -r -d '' p; do
    p="${p#./}"
    [ "$SECONDS" -le "$end" ] || { FO_ERR="reading the matched files took longer than FO_TIMEOUT (${FO_TIMEOUT}s)"; break; }
```
(`:242-245`; the loop continues to `:277`) and, inside one file's records:
```
  while IFS= read -r -d '' k && IFS= read -r -d '' l && IFS= read -r -d '' v; do
    case "$k" in
      CMD) fo_cmd "$root" "$l ($f)" "$v" ;;
      ARGV) a=(); argv="$(mktemp)"
            if "$FO_JQ" -j '.[] | gsub("\u0000"; "\\0"), "\u0000"' <<< "$v" > "$argv" 2>/dev/null; then
```
(`:164-168`; the ARGV arm continues with `mapfile`, `rm`, and `fo_prog`, which forks `readlink` in `fo_target`, to `:175`; the loop ends at `:179`)

**Legibility-target:** the branch author, and the owner reading the guide's "reading the matched files over another 60 s" (`guides/cc-isolated-usage.md:288-289`) and the comment at `:26` ("seconds for each walk, and for the reads after it"), both of which read as a bound on the whole check.

Each stdio MCP server costs a `mktemp`, a `jq`, an `rm` and a `readlink` fork; each hook costs a `readlink` fork. None of that is inside the deadline, which is consulted only before the next matched file. A 1 MiB `.mcp.json` (the size cap) holds about 35,000 minimal servers at the measured 29.9 bytes each, which at 28.5 ms per server is about 1,000 s, roughly 17 minutes, in one `fo_jq` call before the deadline is next consulted. A 1 MiB settings file of minimal hooks (about 16,900) costs about 27 s in `fo_jq`, plus finding 2's post-loop cost. The outcome is still settings off (or a screen of 35,000 servers the owner will not acknowledge), so this is a slow-launch nuisance a crafted checkout can impose, not a bypass.

**Recommendation:** Check the same `$end` inside `fo_jq`'s record loop (set `FO_ERR` and return 1, which the callers already turn into `break`), so the deadline bounds records, not files. Separately, pass-2 finding 2's fold (emit the ARGV records already NUL-split by the main `jq` program) removes the `mktemp` + `jq` + `rm` per server and leaves only the `readlink`.

#### 2. The named-script hashing after the loop has no deadline, runs even after the check has failed, and hashes each reference rather than each script

**Severity:** Medium
**Location:** `devcontainer-config/cc-first-open.sh:279` (with `:86` and `fo_rec` at `:185-195`)
**Move:** Work in the wrong place / hidden multiplication
**Classification:** Macro (linear in the number of hook and server references collected, not in distinct scripts) / Cold path that blocks the interactive launch
**Confidence:** High (measured; the unconditional run after `FO_ERR` is read from `:241-279` and `fo_check` at `:304-305`)
**Baseline:** 1,000 hook references to one 10-byte script hashed in 3.9 s (3.9 ms per `fo_rec`), and 1,000 MCP-server references in 3.2 s; `sha256sum` of a 1 GiB sparse file 3.8 s; measured by this reviewer 2026-12-06 at load average ~10. Fact-check replicates r2 and r3 independently measured 29 s and 34 s at `FO_TIMEOUT=1` on a 3 GiB sparse named script (fc-summary.md, r2 Claim 7, r3 Claim 6).
**Evidence:**
```
  done < "$list"
  rm -f "$list"
  for p in "${FO_NAMED[@]}"; do fo_rec "$p" || true; done
```
(`:277-279`; `fo_scan` continues with the install-file probe to `:284`, and `fo_check` at `:305` then returns on `FO_ERR` without using these records)
```
  FO_RUN+=("$label: $shown -> $FO_T")
  FO_NAMED+=("$FO_T")
```
(`:85-86`, the end of `fo_prog`)

**Legibility-target:** the branch author; the fact-check (r1 Claim 8, r2 Claim 7, r3 Claim 6) already flags the comment at `:26` for the same gap.

Three costs compound here. (a) No deadline: the loop at `:279` runs after the deadline loop, so its whole cost is added on top of `FO_TIMEOUT`. (b) It runs when the check has already failed: when `:245` breaks on the deadline, or `fo_jq || break` stops the loop with `FO_ERR` set, `:279` still hashes every reference collected so far, and `fo_check` then discards the result (`:305`). The timeout path is the one most likely to have collected many references, so the owner waits longest exactly when the answer is already "off". (c) Duplicates: `FO_NAMED` gets one entry per reference (pass-2 finding 5, unchanged), and the duplicates are dropped only by `sort -u` at `:307`. Because the matched-file loop collects a hook in about 1.6 ms and the post-loop hashes it in about 3.9 ms, 60 s of loop can queue roughly 37,000 references, which then cost about 145 s after the deadline has fired. One large named script costs its size at about 3.8 s per GiB.

**Recommendation:** Skip `:279` when `FO_ERR` is set; deduplicate `FO_NAMED` with an associative array (or dedupe in `fo_prog`); and check `$end` inside the `:279` loop. Then fix the `:26` comment and the guide sentence to say what the deadline covers.

#### 3. Single reads are unbounded, and the front-matter awk is superlinear on one long line

**Severity:** Low
**Location:** `devcontainer-config/cc-first-open.sh:203-209` (`fo_frontmatter_runs`), `:262-263`, `:251` before `:121`
**Move:** Asymptotic behaviour / size of N
**Classification:** Macro (cost grows with one file's size, superlinearly for the awk on a single line) / Cold path that blocks the launch, triggered only by a crafted or unusual checkout
**Confidence:** Medium (measured with mawk, the sandbox's `awk`; the owner's host `awk` may be gawk, whose buffer growth was not measured)
**Baseline:** the `fo_frontmatter_runs` program on a file of `---` followed by one unterminated line: 0.17 s at 8 MiB, 0.67 s at 16 MiB, 7.2-8.4 s at 32 MiB (66 MiB RSS), and killed at 120 s at 256 MiB; measured by this reviewer 2026-12-06 at load average ~10 with mawk.
**Evidence:**
```
fo_frontmatter_runs() {
  awk '{ sub(/\r$/, "") } NR == 1 { sub(/^\357\273\277/, "") }
       NR == 1 && $0 !~ /^---[ \t]*$/ { exit 1 } NR > 1 && $0 ~ /^---[ \t]*$/ { exit 1 }
       NR > 1 && /(^|[ \t{,?])["'"'"']?(hooks|mcpServers)["'"'"']?[ \t]*:/ { found = 1; exit 0 }
       NR > 1 && (/\\/ || /(^|[{,])[ \t]*(-[ \t]+)*[?*&%]/) { found = 1; exit 0 }
       END { exit !found }' "$1" 2>/dev/null
}
```
```
        FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || continue; FO_SETTINGS+=("$p")
```
(`:251`; `fo_jq`'s `FO_MAX_BYTES` check is its first line, `:121`)

**Legibility-target:** the branch author.

Skills, subagents, commands and rules have no size cap, and each is hashed in full (`fo_rec`), then read by the awk above until the closing `---`, then by `grep -q`. A file that opens with `---` and never closes the fence is read whole; with no newline after line 1, mawk grows one record buffer and the time grows much faster than the size (4x the size cost about 50x the time between 8 and 32 MiB). For settings and `.mcp.json` files, `fo_rec` hashes the whole file at `:251` before `fo_jq` refuses it as larger than `FO_MAX_BYTES` at `:121`, so the cap does not save the read. `grep` on NUL-filled input stopped at once (binary detection), so it is not the slow part. All of these are one read per file, which the between-file deadline cannot interrupt.

**Recommendation:** Refuse any matched file larger than a cap (a `wc -c` or `stat` before `fo_rec`, as `fo_jq` does) and set `FO_ERR`, which keeps the fail-closed shape and bounds every later read. Move the `FO_MAX_BYTES` test ahead of `fo_rec` for settings files.

#### 4. Pass-2 constant-factor findings carried forward unchanged

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:122`, `:160-161`, `:168`, `:329` (jq passes); `:224-230` (walk predicates); `:233` (depth walk)
**Move:** Serialization tax / asymptotic vs constant
**Classification:** Micro / Cold path
**Confidence:** High (the code at these lines is as it was at pass 2 apart from line shifts; the costs are pass 2's)
**Baseline:** pass 2's measurements on the owner's main checkout: `fo_jq` 264 ms per call (22 calls, 5.8 s), main walk 6.3-6.7 s, depth walk 0.84-0.89 s, measured by this reviewer 2026-12-06 at load average ~26 (`docs/reviews/performance-review-2026-12-06-first-open-check.md`).
**Evidence:**
```
  if [ "$("$FO_JQ" -s length "$FO_WS/$f" 2>/dev/null)" != 1 ]; then FO_ERR="$f is not one valid JSON value"; return 1; fi
```
```
  elif ! deep="$(cd -- "$FO_WS" && timeout "$FO_TIMEOUT" find . -mindepth "$((FO_MAX_DEPTH + 1))" -print -quit 2>/dev/null)"; then
```

**Legibility-target:** the branch author, if launch time on the owner's checkout becomes a complaint.

Pass-2 findings 2 (two to four `jq` runs per settings file), 3 (about 20 glob predicates on every checkout entry) and 4 (a second full traversal for the depth check) were not taken up, which was an acceptable choice at their severities. Finding 2's fold is now also the cheapest way to shrink finding 1 above. Pass-2 finding 5 (duplicate hashing) is folded into finding 2 above, because the missing deadline makes it matter more.

**Recommendation:** No change needed for merge; revisit with a timing on an unloaded host if launches on large checkouts are slow.

## Endorsements

- The pass-2 finding-1 fix holds for its case: with many matched files, the loop stops at the first file after `end` and sets `FO_ERR`, which `fo_check` turns into settings off, and a test drives it (`FO_TIMEOUT=1 launch; narrowed`, then a grep for the "took longer than FO_TIMEOUT" line) [read: devcontainer-config/cc-first-open.sh:242-245, 301-305; test/cc-first-open.bats:206-211]
- A device, FIFO or socket among the matched paths is counted and named without being opened, so a link to `/dev/zero` no longer blocks the loop [read: devcontainer-config/cc-first-open.sh:246-248]
- A settings file or skill that `fo_rec` rejects is not read further (`fo_rec "$p" || continue`) [read: devcontainer-config/cc-first-open.sh:251, 259, 185-189]
- The over-cap file count is still taken before any per-file fork [read: devcontainer-config/cc-first-open.sh:237-241]

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Deadline checked between files only; one .mcp.json can fan out to ~17 min of forks | Medium | `cc-first-open.sh:164-179`, `:245` | High |
| 2 | Named-script hashing after the loop: no deadline, runs after failure, per reference | Medium | `cc-first-open.sh:279`, `:86` | High |
| 3 | Single reads unbounded; front-matter awk superlinear on one long line; hash before size cap | Low | `cc-first-open.sh:203-209`, `:251`, `:121` | Medium |
| 4 | Pass-2 constant-factor findings 2-4 carried forward | Informational | `cc-first-open.sh:122`, `:160-168`, `:224-233` | High |

## Overall Assessment

The cdc29a3d fix does what pass-2 finding 1 asked for in the case it described, many matched files, and nothing it added costs anything measurable. The bound is still not the one the comment at `:26` and the guide describe: the deadline is polled between files, so a single file with many records (finding 1) or one large file (finding 3) runs past it, and the named-script hashing after the loop (finding 2) has no deadline and runs even when the check has already failed. All three need a checkout built to be slow, and all of them still end with settings off or the owner pressing Ctrl-C, so none of them is a blocker for a fail-closed check. Each is fixable in place with a few lines: check `$end` in `fo_jq`'s record loop and in the `:279` loop, skip `:279` when `FO_ERR` is set, deduplicate `FO_NAMED`, and refuse oversized matched files before reading them. Failing that, correct the `:26` comment and the guide sentence so the documented bound matches behaviour. My numbers come from a loaded sandbox and mawk, so re-time finding 3 with the host's `awk`.

## Goal-Alignment Note

The PR's goal is a fail-closed first-open check that does not get in the way of ordinary launches. Nothing here weakens fail-closed: every slow path found ends with project settings off. The gap is in the time bound. The branch now documents a bound ("reading the matched files over another 60 s"), and the owner, opening a foreign checkout (the case the check exists for), can be kept waiting for minutes past it by one crafted `.mcp.json` or settings file. The waits that matter most happen after the check has already decided "off" (finding 2b). The fixes cost a few lines and do not loosen any H2 rule. For ordinary checkouts, including the owner's own, the cost is as measured in pass 2, and this pass found no regression.
