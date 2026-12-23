Commit: da971548

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-health-check-missing-tools
**Scope:** Stage 2.5, submitted claims 29 to 37 only (branch fix/health-check-missing-tools at da971548)
**Checked:** 2026-12-23
**Total claims checked:** 9
**Summary:** 8 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Provenance for every executed claim:
- `$S` = /tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-missing-tools/sub (each probe's cwd) and `$WT` = the worktree.
- Each command was `timeout 60 bash pNN.sh "$S" "$WT" > NN.log 2>&1`. All probes exited 0. Start times are on the first line of each log (11:34:44 to 11:35:29 -08:00).
- The full health check was not run.
- No claim matches an entry in `docs/reviews/hallucination-patterns.md`.
- No process of mine is left running, and no locked directory remains.
- `scripts/` and `test/` had no uncommitted changes when checked after the probes. Two docs files in the worktree have uncommitted edits that are not mine.

---

## Submitted Claims

## Claim 29: "with neither bats nor shellcheck on PATH and HEALTH_CHECK_SKIP_BATS unset, the script's main exits 1 and names the unrun suites and the unlinted files"

**Submitted by:** security-reviewer
**Location:** `scripts/health-check.sh:418-421`, `scripts/health-check.sh:493-496`
**Type:** Error-handling / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `main` running the real `check_bats` and `check_shellcheck`, its exit status, and messages that name the unchecked work collectively; does not establish that individual suites or files are listed (they are not), nor a run with the other twelve checks or the lock in play (checks stubbed to no-ops, `HEALTH_CHECK_LOCK_HELD=1`).

Both branches call `fail`, which sets `FAIL=1` (`fail() { red   "  ✗ $*"; FAIL=1; }`, `:91`), and `main` ends with `exit "$FAIL"`:

```bash
# :418-421 (excerpt ends :421; enclosing check_bats() continues to :461 — read)
if ! command -v bats &>/dev/null; then
    fail "bats is not installed, so no BATS suite was run — install it (…)"
    return
fi
# :493-496 (excerpt ends :496; enclosing check_shellcheck() continues to :589 — read)
if ! command -v shellcheck &>/dev/null; then
    fail "shellcheck is not installed, so no shell file was linted — install it (…)"
    return
fi
```

The PATH was a symlink directory holding every tool except those two. The run printed both ✗ lines, then "Some checks failed.", and `main exit=1`.

**Evidence:** `scripts/health-check.sh:91`, `scripts/health-check.sh:410-461`, `scripts/health-check.sh:490-589`, `$S/p29.sh`, `$S/29.log`

---

## Claim 30: "when either find call exits non-zero on all three tries, check 6 sets FAIL=1, also when find prints nothing and the other call succeeds"

**Submitted by:** security-reviewer
**Location:** `scripts/health-check.sh:483-488`, `scripts/health-check.sh:534-547`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a non-zero exit (1 and 2) from the first, second or both `find` calls, with and without a listing printed; does not establish detection when `find` exits 0 with an incomplete listing, such as a file moved during the walk (the code comment at `:532-533` says such a file is missed).

```bash
find … -print0 || rc=1      # :485, and the same at :486
return "$rc"                # :487
_list_shell_files "${prune[@]}" >"$out/files" 2>"$out/errors" || listed=""   # :537
if [[ -z "$listed" ]]; then
    fail "could not list every shell file in three tries, …"                 # :544-545
```
(excerpts from `_list_shell_files` :483-488 and `check_shellcheck` :490-589; both read in full)

A stub `find` ran all 12 combinations: which call fails (first, second, both) × silent or printing × exit 1 or 2. Every one gave `FAIL=1` after 6 `find` calls (three tries of two). The control with no failure gave `FAIL=0`.

**Evidence:** `scripts/health-check.sh:483-488`, `scripts/health-check.sh:534-547`, `$S/p30.sh`, `$S/30.log`

---

## Claim 31: "on the worktree and on /workspace, check 6 passes the same files in the same order as main's version (git show 0e6c7173:scripts/health-check.sh)"

**Submitted by:** security-reviewer, performance-reviewer
**Location:** `scripts/health-check.sh:518-521`, `scripts/health-check.sh:537-538`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the linted set and verdict order on these two trees as they stood at 11:35 on 2026-12-23; does not establish equality on trees that change during the walk, or real lint results on /workspace (shellcheck was a stub that always passes).

The new version prunes the same five directories the old one filtered by path:

```bash
for d in .git .claude .worktrees external archive; do
    prune+=(-path "$REPO_ROOT/$d" -prune -o)
done
```
(`:519-521`; enclosing `check_shellcheck()` continues to :589 — read)

`cmp` of the complete check 6 output, old against new, found no difference: 402 files on the worktree and 438 on /workspace, both `FAIL=0`. The raw `find` listings on /workspace were also byte-identical (438 entries).

**Evidence:** `scripts/health-check.sh:483-488`, `scripts/health-check.sh:518-538`, `$S/p31.sh`, `$S/31.log`, `$S/37.log`

---

## Claim 32: "checks 2, 4 and 8 (check_workflow_crossrefs, check_fixture_verdicts, check_hook_permissions), each called alone on the worktree, leave FAIL=0"

**Submitted by:** security-reviewer
**Location:** `scripts/health-check.sh:248`, `scripts/health-check.sh:327`, `scripts/health-check.sh:634`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these three functions on the current worktree; does not establish check 8's wiring half (`check_hook_wiring`, a separate function) or any other check.

Each printed only ✓ lines and `FAIL=0`: 3 instruction files, 23 fixture sets and 7 hooks. The new failure branches were therefore not reached, for example `[[ $count -gt 0 ]] || fail "No fixtures found under test/skills/, so none were checked"` (`:373`).

**Evidence:** `scripts/health-check.sh:248-272`, `scripts/health-check.sh:327-374`, `scripts/health-check.sh:634-656`, `$S/p32.sh`, `$S/32.log`

---

## Claim 33: "the five new cases of test/scripts/health-check.bats pass, and both changed shell files lint clean with the real shellcheck under the gate's flags"

**Submitted by:** security-reviewer
**Location:** `test/scripts/health-check.bats:587`, `scripts/health-check.sh:572`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five new cases, run from a copy without `setup_file` and the lazy setup run, and the lint of the two changed files; does not establish the rest of the suite or its whole-run cases.

`bats` printed `1..5` with five `ok` lines and exited 0. `shellcheck` with the gate's flags, `shellcheck -x -e SC1091 -s bash -S warning` (`scripts/health-check.sh:572`), exited 0 with no findings on both `scripts/health-check.sh` and `test/scripts/health-check.bats`.

**Evidence:** `scripts/health-check.sh:572`, `$S/copy.bats`, `$S/p33.sh`, `$S/33.log`

---

## Claim 34: "on its normal exits (no files, success, unreadable directory) check_shellcheck leaves no temporary directory"

**Submitted by:** performance-reviewer
**Location:** `scripts/health-check.sh:551-555`, `scripts/health-check.sh:588`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three named exits plus an unreadable directory with no files; does not establish cleanup after an interrupt or kill (the function sets no trap) or when `rm` itself fails (it then only warns).

Both returns after the `mktemp -d` at `:524` remove the directory: `rm -rf "$out"` then `return` in the no-files branch (`:553-554`), and `rm -rf "$out" || warn "could not remove $out"` at the end (`:588`). With `TMPDIR` pointed at an empty directory, 0 entries were left after each of the four runs.

**Evidence:** `scripts/health-check.sh:523-589`, `$S/p34.sh`, `$S/34.log`

---

## Claim 35: "the retry adds at most 2 s of waiting per run"

**Submitted by:** performance-reviewer
**Location:** `scripts/health-check.sh:534-535`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the time spent in `sleep`; does not include the up to two repeated listings (about 0.05 s each on /workspace, claim 37).

```bash
for try in 1 2 3; do
    (( try == 1 )) || sleep 1
```
(excerpt ends :535; the loop continues to :543 — read)

A logging `sleep` stub recorded exactly two `sleep 1` calls in the worst case (every try fails) and none on the no-files and success runs. `main` calls `check_shellcheck` once. I did not get an elapsed time, because `bc` is not installed; the verdict rests on the sleep count.

**Evidence:** `scripts/health-check.sh:534-543`, `$S/p34.sh`, `$S/34.log`

---

## Claim 36: "the two retry cases (unreadable directory; deleted or renamed during the listing) pass repeatedly under load (try 8 at once, a few rounds)"

**Submitted by:** performance-reviewer
**Location:** `test/scripts/health-check.bats:598`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers 3 rounds of 8 simultaneous runs with 16 busy loops on 16 cores; does not establish a zero flake rate under heavier load or I/O pressure.

All 24 runs exited 0 with both cases `ok` (48 of 48 case passes) in 21 s in all. Confidence is medium because a finite sample cannot rule out a rare flake.

**Evidence:** `$S/copy.bats`, `$S/p36.sh`, `$S/36.log`, `$S/36.3.1.out`

---

## Claim 37: "the listing on /workspace is much faster than main's (seconds to well under one second)"

**Submitted by:** performance-reviewer
**Location:** `scripts/health-check.sh:483-488`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two `find` calls on /workspace with a warm file cache on a lightly loaded machine; does not establish cold-cache times or a comparable gain for the whole check, where the lint itself also takes time.

The direction and mechanism hold. The new listing took 0.044, 0.049 and 0.044 s; main's two `find` calls took 1.268, 1.291 and 1.376 s, about 26 to 31 times longer. "Seconds" overstates the old time as measured here; the precise version is "about 1.3 s to about 0.05 s". The gain comes from `-prune -o` (`:520`), which stops the walk, where main's `-not -path` only filtered names.

**Evidence:** `scripts/health-check.sh:483-488`, `scripts/health-check.sh:518-521`, `$S/p37.sh`, `$S/37.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 37** (`scripts/health-check.sh:483`): say "about 1.3 s to about 0.05 s (warm cache)", not "seconds".

### Unverifiable
None.
