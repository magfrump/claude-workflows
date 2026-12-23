**Commit:** 3fa1b1bf
**Replication:** k=3

# Code Fact-Check Report

**Repository:** claude-workflows, branch fix/health-check-missing-tools
**Scope:** main...HEAD, docs/reviews/ left out
**Checked:** 2026-12-23
**Total claims checked:** 28 (after clustering; Claims 9 to 28 are summarised together)
**Summary:** 20 verified, 7 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Merged from the three replicates beside this file (`-r1-`, `-r2-`, `-r3-`), most severe verdict first. Pass 1's single-run report is in git history at 3fa1b1bf under this name. "Doc" is `docs/working/research-2026-12-23-health-check-missing-tools.md`.

## Claim 1: "7, 8's wiring half, 9, 11, 12, 13: no, only warn (but a `hooks/wiring.json` that is not JSON stops the run)"

**Location:** Doc, "The script's other checks"
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers check 11 on docs without a date or paths field; does not establish that 7, 9, 12 and 13 never stop on other input
**Evidence:** `check_doc_freshness` in `scripts/health-check.sh`: a `grep` with no match ends the script under `set -e`, exit 1, no message. Same on main
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "older than the branch; it fails closed but says nothing; a follow-up for the dev cycle"

## Claim 2: "What it can get wrong is a listing in which something vanishes on all three tries"; the code comment on when a listing counts

**Location:** Doc, "Decision"; `scripts/health-check.sh`, `check_shellcheck`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** A file moved during the walk (x.bats to x.sh between the two calls, or into a directory already read) is never listed and the check passes, on main too; no such path was found for a file that keeps its name
**Evidence:** r1 cases 5 and 6, r2 `p3.log`, r3 `races.log`
**Replicate verdicts:** r1=Mostly accurate (the comment itself: Verified) · r2=Mostly accurate (the comment itself: Verified) · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "document or close it; the author's call"

## Claim 3: "could not list every shell file in three tries, so some were not linted — make the paths below readable or remove them"

**Location:** `scripts/health-check.sh`, `check_shellcheck`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Right for an unreadable directory and a vanished path; "some were not linted" is only possible; loose for a directory without search permission; no path follows when `find` fails silently
**Evidence:** r1 cases 1, 3, 4; r2 `p3.log`; r3 `probes.log`
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

## Claim 4: "Without jq, check 8's wiring half warns: it never fails a run"

**Location:** `scripts/health-check.sh`, header
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** True without jq; with jq, a wiring.json that is not JSON exits 4
**Evidence:** `want_deny=$(jq -r '.permissions.deny // [] | length' "$wiring")`
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

## Claim 5: "only `fail` sets the exit status"

**Location:** Doc, "What exists"
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** True of `warn` against `fail`; leaves out `set -e` stops and `take_lock`
**Evidence:** `fail() { red   "  ✗ $*"; FAIL=1; }`
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

## Claim 6: guard row "or a renamed file goes unlinted"

**Location:** Doc, "Plan"
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** The case guards a file renamed after it was listed, not one moved before
**Evidence:** `mv "$root/f 13.sh" "$root/f 99.sh"` in `test/scripts/health-check.bats`
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

## Claim 7: "even when a killed run never gets to unlock them"

**Location:** `test/scripts/health-check.bats`, comment above the unreadable-directory case
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** The directories are empty and removable; no step unlocks them in any run
**Evidence:** two `chmod 000`, no later `chmod`
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "`rm -rf` not run here"; r1+r3 ran it: empty 0, not empty 1

## Claim 8: commit d419440c, "warned or said nothing"

**Location:** commit d419440c
**Type:** Behavioral (history)
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** `find`'s own error did reach the terminal; the check said nothing
**Evidence:** `git show 0e6c7173:scripts/health-check.sh`
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** none

## Claims 9 to 28: Verified

Executed by at least two replicates unless marked (static): the header's missing-tools paragraph; its check 6 line (static); `_list_shell_files`; pruned directories never entered; the other new messages; "What exists" and "Invariants" otherwise; prior art d2dc88c9 and afa1c15a5 (static); the Gotchas; FP-147, FP-174, FP-190; the decision table (options 4 to 6 read only); the other-checks rows 1 to 6, 8 and 14; the `flock` line; "Who runs it without the tools" (static); "Same files" (402 and 438, `cmp` equal); "all five fail on the old script"; the names and comments of the new cases; the race case's `find.log` sequence; "For the dev cycle" (static); commits f9051aae and 3fa1b1bf (static). Caveats kept: a checkout path holding glob characters defeats the prunes, as on main; the apt package names were not tried; on the old script the "gates 2, 4 and 8" case stops at gate 2, and r2 ran 4 and 8 there separately (both passed on nothing).

## Escalations

- `scripts/health-check.sh`, `check_shellcheck`: document or close the move-during-the-walk gap (r1, r2, r3; addressee orchestrator). Actioned: documented; security read it as finding 1.
- `scripts/health-check.sh`, `check_doc_freshness`: silent stop (r1, r2, r3; addressee orchestrator). Actioned: research doc, "For the dev cycle".

## Verdict stability

28 clusters, 24 with every reporting replicate agreeing (agreement 86%). Disagreed: Claim 2's code comment, 5, 7, 8, and `rm -rf` on mode 000 (r1 and r3 Verified by running it, r2 Unverifiable; counted under Claim 7).
