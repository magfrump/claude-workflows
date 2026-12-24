Commit: a3f42d18

# API Consistency Review — feat/mod-check-gate-code

**Scope:** `git diff main...HEAD` (a3f42d18), worktree `/workspace/.worktrees/wt-2026-12-23-mod-check-gate-code`
**Date:** 2026-12-23
**Based on:** the fact-check summary in the shared block (29 claims). By reading and search only; I ran no tests.

### Baseline Conventions
- `GATE_CODE` is one regex in `scripts/lib/dev-cycle-read.sh`. It is copied literally in dev-cycle step 7, as PATHS in step 0.1, and in the orchestrator test. It is copied in prose in the `build-loop.sh` header.
- Script stems in the regex are alphabetical, and exact files are anchored with `$`.
- The hook has two single-quoted set lines, `enforcement` (`Live-verified:`) and `host_tools` (`Host-tool-tested:`). `scripts/live-verify-trailer-scan.sh` parses both.
- Files gated but not hashed under their repo path are named as explicit exceptions beside the list. `install.sh` (decision 035) is the precedent.
- The release paste's count is PATHS + 3 (the `cd`, the tip, the installer).

### Name-Pattern Audit
The diff adds no functions, flags, exit codes or trailers. It adds one member to each of two lists.

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `cc-mod-check` in `GATE_CODE` | list member | `build-loop`, `d6`, `dev-cycle` | `scripts/lib/dev-cycle-read.sh:1065` | Consistent: same group, alphabetical, anchored |
| `^scripts/cc-mod-check\.sh$` in `enforcement` | list member | `install\.sh$`, `cc-isolated\.sh` | `hooks/live-verify-gate.sh` | Consistent: anchored like `install\.sh$`; first path outside `devcontainer-config/` |

### Findings

#### 1. code-review's mechanic 7 still describes the enforcement set without the mod check
**Severity:** Minor
**Location:** `skills/code-review/SKILL.md:763-767`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** an agent running a loop pass, deciding whether a diff is an "enforcement file"

Evidence:
```
7. **Security on enforcement files.** If the reviewed diff touches an enforcement file (a path
   matched by the `enforcement` or the `host_tools` regex in `hooks/live-verify-gate.sh`, which
   mirror `devcontainer-config/cc-isolated.sh`'s `enforcement_files()` and `host_tool_files()`,
   the owners of the lists, plus `install.sh`; host tools carry their own trailer but are
```
The regex is the operative definition, so an agent that reads it still behaves correctly. The gloss names the one exception that existed before, and there are now two. A reader who trusts the gloss would skip the security critic on a short-circuited pass over `scripts/cc-mod-check.sh`. The branch corrected the same "plus install.sh" wording in the hook and both guides, but not here.

**Recommendation:** change to "plus `install.sh` and `scripts/cc-mod-check.sh`". The brief's scope limit names `skills/dev-cycle/SKILL.md`, not this file.

#### 2. The setup guide's own definition of "enforcement files" omits the mod check
**Severity:** Minor
**Location:** `guides/devcontainer-setup.md:322-326`
**Move:** 3 (documentation drift)
**Confidence:** High on the text, Medium on the impact
**Legibility-target:** the owner or an agent following "The sequence, every time an enforcement file changes"

Evidence:
```
Enforcement files are what `enforcement_files()` in `cc-isolated.sh` hashes:
`Dockerfile`, `devcontainer.json`, `init-firewall.sh`, `cc-sni-proxy.py`,
`link-claude-home.sh`, `cc-isolated.sh`, the `egress/*.txt` lists, every registered
`projects/*.profile`, and the staged
`claude-home/`.
```
Row 96 calls the script "an enforcement file", and this guide's trailer bullet (edited by the branch, about 35 lines up) now lists it. The definition covers it only through `claude-home/`, which a reader will not connect to `scripts/cc-mod-check.sh`. The sequence does apply: `--probe-only` runs the script after an install. `install.sh` is missing from the same list, which is an older gap.

**Recommendation:** add one sentence: "In the repo, `scripts/cc-mod-check.sh` (staged under `claude-home/`) follows this sequence too."

#### 3. The guide's repair steps for the script do not mention its new cost
**Severity:** Informational
**Location:** `guides/devcontainer-setup.md:443` and the "If exit 4 persists" paragraph just after it
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** the owner, with launches blocked, following "When the mod check fails"

Evidence:
```
Commit every edit made in 1, 3, 4 or 5 (the file needs a `Live-verified:` trailer) and run
```
```
If exit 4 persists, no mod was admitted, and the log wording has changed, the fix is in
`judge()` in the script, and in the stub in `test/scripts/cc-mod-check.bats`.
```
The trailer reminder covers steps 1, 3, 4 and 5, which edit config files. An edit to `judge()` or `plant()` now needs the trailer as well. If a build loop makes it, it also needs an owner-answered merge entry. The hook's refusal explains the trailer, so nothing fails silently.

**Recommendation:** append "(that edit needs a `Live-verified:` trailer too)".

#### 4. "The gate that runs differs" is not literally true for a mod-check-only change
**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:307`; same framing at `scripts/lib/dev-cycle-read.sh:1055` and `docs/decisions/log.md:119`
**Move:** 3 (semantics of a widened list)
**Confidence:** Medium
**Legibility-target:** the dev cycle writing an `image-lag` entry, and the owner reading it

Evidence:
```
   Exit 1: the gate that runs differs from main's. File one `you: terminal` entry
```
The merge gate never runs the mod check. When only that script changed, the image's merge gate equals main's and only its launch check differs. The lib comment gives the correct reason ("because the image build and every launch go on only when it passes"). Only step 0.1's summary sentence, and the refusal text "the gate's own code", are loose.

**Recommendation:** no change here, because other wording in that file is out of scope. If the file is next edited, "gate code in the image differs from main's" is accurate for every member.

#### 5. Two prose copies of the list are still unpinned, and the settled item's revisit trigger has fired
**Severity:** Informational
**Location:** `scripts/build-loop.sh:574-577`; `scripts/lib/dev-cycle-read.sh:1055-1062`
**Move:** 3 (contract copies)
**Confidence:** High
**Legibility-target:** whoever adds the next gate-code file

Evidence:
```
#                 lower-cased, is the gate's own code (the lib's GATE_CODE:
#                 scripts/build-loop.sh, cc-mod-check.sh, d6.sh, dev-cycle.sh, questions.sh, anything
```
Both copies are correct today. The override log (L1175) settled hand-kept copies as Won't-Fix until "the next gate-code file", which is this branch. The branch pins "PATHS' nine" only. The plan's line 9 ("tests pin the copies that had no pin") overstates that, as the fact-check already reports.

**Recommendation:** correct the plan sentence, and record in the rubric that the trigger was reached and what was decided. A new test is optional.

### What Looks Good
- **All literal copies agree.** The lib regex, the step 7 heading rule, the PATHS line and the test literal match. PATHS has nine entries, the paste says 12 in both places, and the prose says twelve and nine. I found no leftover "eleven", "11 checks" or "PATHS' eight" in skills, scripts, guides or tests.
- **The trailer choice is right.** `--probe-only` runs this script in the container. `cc-verify` stages `claude-home/` from the merge tree, so the `Live-verified:` trailer it prints is true for a branch that changes the script.
- **The hook's parse contract is kept.** The new alternative sits inside the existing quotes on the one `enforcement=` line, so the scan should still read it.
- **Consumers that defer to the regex need no edit:** `workflows/research-plan-implement.md:235`, `docs/constraints.md` (H1's check), the header of `scripts/live-verify-trailer-scan.sh`, `hooks/wiring.json`, and watch Q-387.
- **The `CLAUDE.md` caller list is accurate.** The script calls `claude -p` with no `--bare`, with `--tools ""` and `--strict-mcp-config`. Its working directory holds a planted skill rather than being empty, which the probe needs.
- **Compatibility:** additive tightening. Commits to the script that passed before now need a trailer. Until the next release the image's old gate still applies, and the research doc says so.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Mechanic 7's gloss omits the mod check | Minor | `skills/code-review/SKILL.md:763-767` | High |
| 2 | Guide's "Enforcement files are" list omits it | Minor | `guides/devcontainer-setup.md:322-326` | High / Medium |
| 3 | Repair steps omit the trailer | Informational | `guides/devcontainer-setup.md:443` ff. | Medium |
| 4 | "The gate that runs differs" is loose for this member | Informational | `skills/dev-cycle/SKILL.md:307` | Medium |
| 5 | Two prose copies unpinned; revisit trigger fired | Informational | `scripts/build-loop.sh:574-577`, `scripts/lib/dev-cycle-read.sh:1055-1062` | High |

### Overall Assessment
The change is consistent with the repo's conventions. Every machine-read copy of the gate-code list, the trailer contract and the release paste agree. There are no Breaking or Inconsistent findings. What the diff left behind is two prose definitions of "enforcement file", each fixable in one line. Neither changes what a gate does.

### Goal-Alignment Note
- **Success criterion restated:** a complete critique in the api-consistency-reviewer structure, covering the `GATE_CODE` copies, the trailer contract, the release paste and the docs that state them.
- **Answered:** yes. I searched the repo for the hook's scope, "enforcement file" definitions and gate-code lists. Two definitions were left behind (findings 1 and 2), and no literal copy was missed.
- **Out of scope:** what the check does and its exit codes, other `GATE_CODE` paths, other dev-cycle skill wording (finding 4 is a note only), and the older gaps the fact-check lists (README's host-tool list, comment-only wording).
- **Escalate:** nothing blocks landing on consistency grounds.
