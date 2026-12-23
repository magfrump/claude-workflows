# Code Fact-Check Report

Commit: 862d8779

**Repository:** /workspace/.worktrees/wt-2026-12-23-three-test-gaps (branch test/three-test-gaps)
**Scope:** Three submitted claims only; none harvested from the diff
**Checked:** 2026-12-23
**Total claims checked:** 3
**Summary:** 3 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

How it was run: `git archive 862d8779` was unpacked into a scratch copy, so the worktree's uncommitted docs edits are not in it. Each fault went into its own fresh copy (`<scratch>/w`, the cwd for every run). An unedited control passed (exit 0) for each of the three test selections. Each log holds the UTC timestamp, cwd, command, planted diff, output and exit code; the sweep log is terser (see Claim 36).

`<scratch>` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-three-test-gaps/sub`

---

## Submitted Claims

## Claim 36: "Adding a name to a top-level egress profile, or changing a listed name's port, fails the new case, for each of these edits: a name appended to rust.txt; an indented name with a trailing `# x`; `pypi.org` widened to `pypi.org:443,22`; a NUL byte before a name; a CR after a name; `crates.io` in python.txt; `registry.npmjs.org` in python.txt; `#scholar.google.com` uncommented; a new `egress/zz.txt`."

**Submitted by:** security-reviewer
**Location:** `test/cc-isolated-functions.bats:718-758`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all nine listed edits, plus one new name appended to each of the 10 profiles and `,22` added to the ports of each of the 49 listed names; does not establish that an exact second copy of a name the same profile lists is caught (the test's comment says it is not), that dot-named or subdirectory profiles are walked, or that an edit made to the profile and the test's list together is caught.

Every listed edit gave `not ok` and exit 1. Eight fail at the comparison:

```bash
# test/cc-isolated-functions.bats:753
[ "$got" = "$want" ] || { echo "egress/$p.txt (< grants, > listed here):"; diff <(echo "$got") <(echo "$want"); return 1; }
```
(excerpt ends :753; the enclosing case continues to :758 — read)

The new `egress/zz.txt` fails at `:746` instead: `*) echo "egress/$p.txt has no list in this test: add an arm with its names"; return 1 ;;`, printing `egress/zz.txt has no list in this test`.

- **Ambiguous wording:** for "indented", "NUL before" and "CR after", I ran both readings (a new name, and a name already listed). All fail. For NUL and CR, a second copy of a listed name also fails.
- **NUL:** it fails for a different reason from the others. The composer's `grep -hvE '^[[:space:]]*(#|$)' "${files[@]}" | sort -u` (`devcontainer-config/init-firewall.sh:75`) treats the file as binary and prints `binary file matches`. The diff therefore shows all of rust's names missing and does not show the added name.
- **Sweep:** 59 of 59 edits (10 appends, 49 port changes) gave exit 1, and each failure named the edited profile.

Command for each fault: `timeout 300 bats -f 'every egress profile grants exactly' test/cc-isolated-functions.bats`; exit 1 for each fault, 0 for the control. The nine edits ran 2026-12-23T20:08:00Z to 20:08:37Z, the sweep 20:09:30Z to 20:11:35Z. The sweep log records one line per edit (edit, exit code, whether the profile was named), not the full output.

**Evidence:** `test/cc-isolated-functions.bats:718-758`, `devcontainer-config/init-firewall.sh:55-84`, `<scratch>/logs/c1.log`, `<scratch>/logs/sweep.log`

---

## Claim 37: "Removing any one of the three in-loop `fo_due` checks makes a deadline test fail, and the failure names the matching loop."

**Submitted by:** security-reviewer
**Location:** `test/cc-first-open.bats:55-59, 231, 243, 249`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers deleting each of the three in-loop checks alone, and keeping each call but dropping its `break`; does not establish what happens when several are removed at once, when the final `fo_due || true` after the loops is removed, or when a check is moved later inside its loop.

The three checks, each edited alone:

| Check removed | Source | Test that fails | Message |
|---|---|---|---|
| records loop, `devcontainer-config/cc-first-open.sh:160` | `! fo_due \|\| break; case "$k" in` | "the deadline holds inside…", at `:243` | `one file's records: 2 slow reads, expected 1` |
| matched-files loop, `:277` | `! fo_due \|\| break` | "reading the matched files past FO_TIMEOUT…", at `:231` | `the matched files: 2 slow reads, expected 1` |
| named-scripts loop, `:312` | `for p in "${FO_NAMED[@]}"; do ! fo_due \|\| break; fo_rec "$p" \|\| true; done` | "the deadline holds inside…", at `:249` | `the named scripts: 2 slow reads, expected 1` |

(excerpts are single lines; enclosing `fo_jq()` and `fo_scan()` — read)

In each run only the matching test failed; the other deadline test passed. Replacing `! fo_due || break` with `fo_due || true` gave the same three failures. The message comes from `stopped() { [ "$SLOW_READS" -eq 1 ] || { echo "$1: $SLOW_READS slow reads, expected 1"; return 1; }; }` (`test/cc-first-open.bats:59`).

Command for each fault: `timeout 300 bats -f 'past FO_TIMEOUT keeps settings off|the deadline holds inside' test/cc-first-open.bats`; exit 1 for all six faults, 0 for the control; 2026-12-23T20:08:37Z to 20:08:56Z.

**Evidence:** `test/cc-first-open.bats:52-59`, `test/cc-first-open.bats:218-251`, `devcontainer-config/cc-first-open.sh:160`, `devcontainer-config/cc-first-open.sh:277`, `devcontainer-config/cc-first-open.sh:312`, `<scratch>/logs/c2.log`

---

## Claim 38: "A scrub loop that stops after 2000 deletions in a line, or does not rewind after a deletion, makes the scrub test fail."

**Submitted by:** security-reviewer
**Location:** `test/scripts/dev-cycle.bats:167-190`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a stop after 2000 deletions (written two ways) and a loop that resumes at the deletion point with no rewind; does not establish that a stop at 2040 or more deletions is caught (a stop at exactly 2040 passes), nor that a shorter rewind than 3 bytes is caught.

- **Stop after 2000:** both forms (`while ($n++ < 2000)` and `last if $n++ >= 2000`) fail at the `no_csi` call on `:180` with `U+009B left in the output`. The boundary is 2040: a stop after 2039 fails, a stop after 2040 passes. That matches the fixture, `"\xC2" x 2040, "\x9B" x 2040` (`:177`).
- **No rewind:** I changed `$i = $s > 3 ? $s - 3 : 0;` (`scripts/lib/dev-cycle-read.sh:128`) to `$i = $s;`. The test fails, but **first at `:165`, which is outside the cited range**: `[[ "$output" == *"if abcdef."* && "$output" == *"if ghijkl."* ]]`. That check is already on main, so this branch did not add the detection of a missing rewind.
- **The cited lines also catch it:** with the `:165` check neutralised in the copy, the no-rewind fault fails at `:180` with `U+009B left in the output`.

(excerpts are single lines; the enclosing `scrub()` and the whole test case — read)

Command for each fault: `timeout 300 bats -f 'the scrub strips C0' test/scripts/dev-cycle.bats`; exit 1 for stop-2000 (both forms), stop-2039, no-rewind, and no-rewind without `:165`; exit 0 for the control and stop-2040; 2026-12-23T20:08:56Z to 20:12:02Z.

**Evidence:** `test/scripts/dev-cycle.bats:156-201`, `scripts/lib/dev-cycle-read.sh:114-131`, `<scratch>/logs/c3.log`, `<scratch>/logs/c3b.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
None.

### Unverifiable
None.

Nothing was written in the worktree. No probe process is still running, and the logs remain in `<scratch>/logs/`.

## Goal-Alignment Note
- **Success criterion:** A `## Submitted Claims` section, per the skill, with a verdict for each of the three claims.
- **Answered:** yes, all three Verified by execution.
- **Out of scope:** none
- **Escalate:** nothing. If the claims are quoted in the rubric, Claim 38's no-rewind half is caught first by the existing check at `test/scripts/dev-cycle.bats:165`, not by the cited lines.
