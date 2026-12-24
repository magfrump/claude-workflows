Commit: f351b14c

# API Consistency Review — feat/mod-check-gate-code (pass 2, confirming)

**Scope:** `main...HEAD` at f351b14c, plus a repo-wide search for statements the diff left behind
**Date:** 2026-12-23
**Based on:** block-2.md (merged fact-check summary, settled items)

Result: no Breaking or Inconsistent findings. Three Minor, one Informational. None needs to block the landing.

### Baseline Conventions
- **`GATE_CODE`:** one regex in `scripts/lib/dev-cycle-read.sh`. Copies are the skill's PATHS line, the skill's heading rule, the test literal, and two prose comments. Script names inside the group are alphabetical.
- **Hook:** two single-line patterns, one per trailer. `enforcement` asks for `Live-verified:` and `host_tools` asks for `Host-tool-tested:`. Changes to comments or blank lines only are exempt. `live-verify-trailer-scan.sh` reads both pattern lines and refuses any form it does not model.
- **Release paste:** the count is the `cd`, the tip, each PATHS entry and the installer.
- **"Enforcement file" has two senses, both already documented:**
  - What `enforcement_files()` hashes (the setup guide's sequence).
  - What the hook's patterns match (code-review mechanic 7, RPI's pre-mortem rule).

### Name-Pattern Audit
The diff adds no new public function, flag, trailer or exit code. It adds one list member.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `cc-mod-check` in `GATE_CODE` | list member | `build-loop`, `d6`, `dev-cycle` | `scripts/lib/dev-cycle-read.sh:1065` | Consistent: alphabetical, inside the end-anchored group |
| `^scripts/cc-mod-check\.sh$` in `enforcement` | list member | `install\.sh$` | `hooks/live-verify-gate.sh:119` | Consistent: anchored like the other addition that is outside the hashed list |

### Findings

#### 1. The setup guide sends mod-check changes through a sequence whose test step omits the mod check's suite

**Severity:** Minor
**Location:** `guides/devcontainer-setup.md:327-328` (new text) against `:351-352` (left behind)
**Move:** 3, trace the consumer contract (documentation drift)
**Confidence:** High on the text, Medium on impact
**Legibility-target:** someone editing `scripts/cc-mod-check.sh` by following the guide

Evidence:
```
`claude-home/`. The install stages `scripts/cc-mod-check.sh` under `claude-home/`, so a
change to that script follows this sequence too.
```
```
1. **Unit layer, in the editing session.** `bats test/init-firewall-rules.bats
   test/cc-isolated-functions.bats test/hooks/live-verify-gate.bats`, `shellcheck
```
Step 1 does not name `test/scripts/cc-mod-check.bats`, which exists and is the script's own suite. `cc-isolated-functions.bats` stubs the script's output and exit status, so it does not exercise the script. A reader who follows the sequence gets a green unit layer that never ran it. The only other mention in the guides is `:452`, for the "exit 4 persists" case. A full suite run or the image build would still catch a break.

**Recommendation:** add to step 1: "`test/scripts/cc-mod-check.bats` if the mod check changed", beside the existing "if the proxy changed" clause.

#### 2. The README states the hook's trailer contract without the comment-only exemption that both guides now state

**Severity:** Minor
**Location:** `README.md:162`
**Move:** 7, asymmetry between copies of one contract
**Confidence:** High (also the fact-check's Mostly accurate, 3 of 3)
**Legibility-target:** a README reader deciding whether a commit needs a trailer

Evidence:
```
blocks a `git commit` touching a cc-isolated enforcement file (`scripts/cc-mod-check.sh` included) unless the message carries a `Live-verified:` trailer
```
Compare `guides/devcontainer-setup.md:290-291`:
```
  message carries a `Live-verified:` trailer (a change to comments or blank lines only
  passes without one).
```
The omission predates this branch, but the branch rewrote this line and added the exemption to both guides. The README errs towards writing a trailer, so nothing slips through.

**Recommendation:** add "(a change to comments or blank lines only passes without one)", or accept it as a summary.

#### 3. The hook's `host_tools` comment describes `enforcement` as "not end-anchored", which now fits it less well

**Severity:** Minor
**Location:** `hooks/live-verify-gate.sh:125-126`
**Move:** 3, documentation drift
**Confidence:** High (fact-check, 1 of 3)
**Legibility-target:** the next person adding a path to either pattern

Evidence:
```
# Not end-anchored, like `enforcement`: a stray sibling such as cc-push.sh.orig is
# gated too (it was, while the tools sat in `enforcement`).
```
Compare `:119`: `...|install\.sh$|egress/)|^scripts/cc-mod-check\.sh$'`

Two `enforcement` entries are now end-anchored; before this branch only `install\.sh$` was. A maintainer could take "not anchored" as the rule for both lists. Behaviour is right, and the new test covering `.orig` pins it.

**Recommendation:** "Not end-anchored, like most of `enforcement`". A comment-only edit needs no trailer from the hook, but the scan lists it, so carry the trailer anyway.

#### 4. The hook wiring's description still uses the bare term "cc-isolated enforcement file"

**Severity:** Informational
**Location:** `hooks/wiring.json:32-33`
**Move:** 3, places the diff left behind
**Confidence:** High on the text, Low that it misleads
**Legibility-target:** someone reading the wiring file to learn what the hook blocks

Evidence:
```
    "live-verify-gate.sh (blocks a `git commit` of a cc-isolated enforcement file whose",
    "message has no Live-verified: trailer, or of a host tool with no Host-tool-tested:",
```
This stays true in the hook-pattern sense, and it lists no files, so nothing in it is stale. The README made the same phrase explicit with "`scripts/cc-mod-check.sh` included".

**Recommendation:** none needed. Leaving it avoids another copy to maintain.

### What Looks Good
- **All `GATE_CODE` copies agree:** the lib, PATHS, the heading rule, the test literal, the `build-loop.sh` header and the comment above the pattern. The paste says 12 in both places, and the prose "twelve" and "PATHS' nine" match (1 + 1 + 9 + 1). "PATHS' nine" is newly pinned by a test.
- **The trailer choice fits the contract.** `Live-verified:` is debt a probe can pay, and `--probe-only` runs this script. `Host-tool-tested:` alone is refused, and a test covers that.
- **The scan needs no edit.** The new alternative stays inside the one quoted pattern line that the scan models.
- **Definitions by reference stay correct without edits:** `workflows/research-plan-implement.md:235`, root `CLAUDE.md:11`, watch Q-387, the scan's header and `docs/dev-cycle.md`. `docs/constraints.md:4` asks for new gate paths to join `GATE_CODE`, which this branch does.
- **No leftover** "eleven", "11 checks" or "PATHS' eight" in live files. No other live file quotes the old `cc-verify.sh` step 6 heading.
- **Tests I ran:** `live-verify-gate.bats` and `live-verify-trailer-scan.bats` gave 69 ok, 0 failures. The five `build-loop-orchestrator.bats` cases on PATHS, the paste and the heading rule also passed. I did not run the full suite, `build-loop-check.bats` or `build-loop-merge.bats`.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Sequence step 1 omits the mod check's own suite | Minor | `guides/devcontainer-setup.md:327-328`, `:351-352` | High / Medium |
| 2 | README omits the comment-only exemption | Minor | `README.md:162` | High |
| 3 | "Not end-anchored, like `enforcement`" is looser now | Minor | `hooks/live-verify-gate.sh:125` | High |
| 4 | Wiring description uses the bare term | Informational | `hooks/wiring.json:32` | High / Low |

### Overall Assessment
The change is consistent with the repo's gate-code and trailer contracts. Every copy that something acts on agrees and is pinned by a test. The remaining points are wording, each fixable in one line. No consumer breaks. Existing commits are unaffected; the one new obligation is a trailer on future non-comment changes to the script, and it is documented wherever the hook's file set is spelled out.

### Goal-Alignment Note
- **Success criterion restated:** a complete consistency critique in the skill's structure, covering the `GATE_CODE` copies, the trailer contract, the release paste and the docs that state them.
- **Answered:** yes. All copies agree; three Minor and one Informational finding, none blocking.
- **Out of scope:** the settled pass-1 items (not re-filed), what the mod check does, and the stale plan, pre-mortem and research wording already in the fact-check.
- **Escalate:** nothing.
