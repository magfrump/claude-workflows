Commit: 90b2e60d

# Architecture Review — feat/first-open-host-tool (pass 1)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (`devcontainer-config/cc-first-open.sh`, `test/cc-first-open.bats`, `docs/working/research-2026-12-04-first-open-check-build.md`, `docs/working/research-2026-12-09-first-open-host-tool.md`), read with `devcontainer-config/cc-isolated.sh`, `hooks/live-verify-gate.sh`, `test/hooks/live-verify-gate.bats` and `test/cc-host-tool-sources.bats` for context
**Date:** 2026-12-09
**Based on:** `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p1.md` (Claims Requiring Attention: claims 13 and 15 used); prior architecture reviews `architecture-review-2026-12-06-first-open-check{,-final}.md`; override-log rows 2026-12-07 for `feat/first-open-check` (C10, C12 settled, not re-raised)

Scope check: in scope under **module structure** (a new module, `cc-first-open.sh`, landing internal-only and unwired). The skill's edge case says a new internal-only module is reviewed for the structural decision even when it exposes nothing yet. Public APIs, data models: no change on main (the `--trust-config` CLI and the `.first-open` record arrive with the second unit). Cross-cutting: the commit-gate hook is touched only as a deferral, which is reviewed below.

Trust-boundary cross-reference: the most recent security review on the first-open check is `docs/reviews/security-review-2026-12-06-first-open-check-final.md` (Commit: `d7a87e99`; security review predates this diff, so its boundaries may be stale). Its `B5` (installed `cc-first-open.sh` → `verify_host_tools` hash check → sourced into `cc-isolated.sh`) is not crossed on main at all in this unit, because nothing sources the tool. No finding below moves a trust-boundary crossing.

## Dependency Map

- `cc-first-open.sh` (new, inert) depends **upward** on two symbols from the files that will source it: `scan_vis` (defined in `cc-exit-scan.sh`, loaded by `cc-isolated.sh` only after `verify_host_tools` passes, `cc-isolated.sh:746-753`) and `projects_dir` (`cc-isolated.sh:85-87`). It also reads ambient `FO_*`/`FO_JQ`. It writes one global the launcher will read, `FO_CLAUDE`. That two-way, namespace-level coupling was raised as pass-2 architecture #4 and accepted ("contract now written down; the upward dependency remains, accepted at this size"). The split adds no new evidence against it, so it is not re-raised.
- On main, **nothing depends on the tool**: `cc-isolated.sh` has no `source` of it, `install.sh:121` PAYLOAD does not list it, `host_tool_files()` (`cc-isolated.sh:212-217`) does not name it, and the hook's `enforcement` and `host_tools` patterns (`hooks/live-verify-gate.sh:116,124`) do not match it.
- `test/cc-first-open.bats` depends on `cc-isolated.sh` (sourced whole, for `scan_vis` via its host-tool load and for `projects_dir`) and then on the tool, sourced directly. Sourcing the launcher also brings its `set -euo pipefail` (`cc-isolated.sh:79`) into the bats shell.
- Three lockstep lists make the second unit move as one piece: the hook's `host_tools` regex, `host_tool_files()` (pinned both ways by `test/hooks/live-verify-gate.bats:396`), and PAYLOAD (pinned ⊆ enforcement ∪ host_tool_files by `test/install-host.bats`). A fourth guard, `test/cc-host-tool-sources.bats`, ties any new `source` line in an entry point to its `verify_host_tools` list and to `host_tool_files`.

## Findings

#### 1. §9's checklist for the second unit omits reverting the tool's own "NOT YET WIRED" header and its present-tense caller comments

**Severity:** Minor
**Location:** `docs/working/research-2026-12-04-first-open-check-build.md:165-173`; `devcontainer-config/cc-first-open.sh:3-5`, `:344`, `:347`, `:392`
**Move:** 2 (responsibility boundaries: which unit owns which change), applied to the split
**Confidence:** High
**Legibility-target:** the implementer of the second unit (a build loop that will read §9 as its work list), then the reviewer of that unit

Evidence:

```
docs/working/research-2026-12-04-first-open-check-build.md:165
**What the second unit wires** (all at facc8648, `git diff 22e0d3bb facc8648 -- <path>`):
...
:172 - `test/cc-first-open.bats`: drop the direct `source` of the tool in setup and in the device-link case's `bash -c` once `cc-isolated.sh` sources it, and the header sentence saying nothing wires it.
:173 - Then the owner's one host check, §5 "Live", which pays this unit's `Host-tool-tested: no`.
```
(Lines 166-171, the cc-isolated.sh, install.sh, hook, other tests and guide bullets, also do not name `cc-first-open.sh`.)

```
devcontainer-config/cc-first-open.sh:3  # NOT YET WIRED: nothing sources or runs it and install.sh does not ship it. The
devcontainer-config/cc-first-open.sh:4  # second unit (Q-435 [3]; research doc §9) makes it a host tool (decision log row 71):
devcontainer-config/cc-first-open.sh:5  # installed by PAYLOAD, hashed by the bless, checked by cc-isolated.sh before sourcing.
devcontainer-config/cc-first-open.sh:344 # fo_launch WS PID: called by the launch action before the container starts. Sets
devcontainer-config/cc-first-open.sh:347 # shellcheck disable=SC2034  # FO_CLAUDE is read by cc-isolated.sh
```

The split put an "inert" marker in two places: the tool's header and the test's header. §9's work list for the second unit reverts only the test's, and every bullet there is framed as a replay of `git diff 22e0d3bb facc8648 -- <path>`. `cc-first-open.sh` at facc8648 has no such header, so replaying the listed paths never touches it. A second unit that follows §9 literally ships a live, wired tool whose first lines say nothing sources it. That is the FP-132/FP-075 legibility problem the 2026-12-09 research doc set out to avoid, only reversed. The reverse also holds on main today: fact-check claim 13 notes that lines 344, 347 and 392 describe a caller that does not exist yet. The header qualifies them, so they are acceptable while the file is inert. That makes the header revert the one edit that has to come with the wiring. The fact-check's claim 19 found a similar gap in the test bullet: the re-source at `test/cc-first-open.bats:234-235`, which restores `fo_cmd` inside the deadline case, is not listed either. It is harmless if it stays, but the list is incomplete.

**Recommendation:** Add a bullet to §9: "`devcontainer-config/cc-first-open.sh`: replace header lines 3-5 with the wired wording (the facc8648 header plus whatever this unit's fixes changed)". Name the `:234-235` re-source as kept or dropped. This is a doc edit only. The tool needs no change in this unit.

#### 2. Between the units, the commit gate sees no edit to `cc-first-open.sh`; the split relies on hand-written trailers

**Severity:** Informational
**Location:** `hooks/live-verify-gate.sh:116`, `:124`; `docs/working/research-2026-12-04-first-open-check-build.md:163`
**Move:** 7 (coupling surface: the lockstep between hook, launcher list and payload) / 8 (extension points)
**Confidence:** High
**Legibility-target:** the owner deciding whether the split's interim state is safe to merge; a future session editing the tool on main before the second unit lands

Evidence:

```
hooks/live-verify-gate.sh:116 enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|link-claude-home\.sh|cc-isolated\.sh|install\.sh$|egress/)'
hooks/live-verify-gate.sh:124 host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'
```
```
research-2026-12-04-first-open-check-build.md:163 ... Adding the name to the hook alone fails that pin, and loosening the pin would weaken the test that keeps the two lists together. The hook that gates commits is also the installed copy (constraint H1), so a branch edit would not have asked this unit's own commits for the trailer; they carry `Host-tool-tested: no` by hand.
```

Neither pattern matches `devcontainer-config/cc-first-open.sh`. Until the second unit lands and the hook is reinstalled, any commit that changes the tool on main is not asked for `Host-tool-tested:`. That includes this review-fix loop's own fix commits, if they land after merge. Both branch commits (4d48214a, 90b2e60d) carry the trailer by hand. The deferral is still structurally sound, for three reasons. First, the bidirectional pin (`test/hooks/live-verify-gate.bats:396`) cannot be satisfied by the hook alone. Second, `host_tool_files()` cannot gain the name before PAYLOAD ships the file, because `compute_host_tools_manifest` refuses a missing host tool (`cc-isolated.sh:228-230`). Third, the file has no runtime effect while inert. The trailer ledger (`git log --grep 'Host-tool-tested: no'`) is what loses coverage, and only for edits to a file that nothing executes. The second unit's §5 host check exercises the tool's final content as a whole, so it pays for every window edit too. The cost is legibility, not safety: someone reading the debt list will not see window edits.

**Recommendation:** No change in this unit. When the second unit's host check runs, its commit or rubric should say it covers the tool's content as of that commit, including edits made on main in the window. Keep the window short: land the second unit before anything else edits the tool.

## What Looks Good

- **The split is cut along the right seam.** The lower unit holds only a leaf module (functions and defaults; its top level only assigns `FO_*` variables) and its tests. Every edge that makes it live (the `source` line, `verify_host_tools` lists, `host_tool_files`, PAYLOAD, the hook pattern, the `FO_CLAUDE` expansion on the `claude` exec) is in the upper unit. No half-wired edge lands on main.
- **Deferring the hook pattern is forced, not chosen.** The three lockstep lists are pinned to each other (`live-verify-gate.bats:396` both ways, `install-host.bats` PAYLOAD ⊆ lists, `compute_host_tools_manifest` refusing a missing tool), so the only consistent cut moves them together. Loosening the pin, the rejected alternative, would have weakened the test that keeps the lists together. The research doc's reasoning holds.
- **The existing guards fence the second unit.** `test/cc-host-tool-sources.bats` copies `cc-*.sh` (so it already sees `cc-first-open.sh`). It will fail the second unit if the launcher sources the tool without adding it to its `verify_host_tools` call and to `host_tool_files`. The trust-boundary crossing `B5` therefore cannot arrive half-built.
- **The tests source the real dependencies, not stubs.** Sourcing `cc-isolated.sh` and checking `HOST_TOOLS_ERR` (`test/cc-first-open.bats:27-28`) gives the tests the real `scan_vis` and `projects_dir`, and fails loudly (FP-039 shape avoided) when the host-tool load does not happen. It also runs the tool under the launcher's `set -euo pipefail`, the option set of the launch path. The errexit-off `--trust-config` path is pinned separately (`:271-282`). While the tool is inert, these 24 cases are the only thing holding its upward contract (`scan_vis`, `projects_dir`) to main. A rename on main fails them, which is the right guard for the window.
- **The tool does not depend on the inherited shell options for fail-closed behaviour.** Its failable pipelines check their own result (`h=... || h=""` then `[ -n "$h" ]`; `|| true` on screen prints), so sourcing it with or without `pipefail`/`errexit` changes no decision.
- **Size stays inside the module cap** (399 lines) without splitting the file. The header was reworded to fit, not grown.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | §9's second-unit list omits reverting the tool's "NOT YET WIRED" header (and the `:234-235` re-source); a literal replay ships a wired tool that says it is unwired | Minor | `research-2026-12-04-first-open-check-build.md:165-173`; `cc-first-open.sh:3-5` | High |
| 2 | Hook gates no edit to the tool until the second unit lands; trailers by hand; ledger, not safety, loses coverage | Informational | `hooks/live-verify-gate.sh:116,124`; research §9 `:163` | High |

## Overall Assessment

The split is structurally sound. The lower unit is a leaf with no inbound edges on main, and every edge that makes it live sits in the upper unit. Pinned tests force those edges to land together, so neither the hook deferral nor the test's direct sourcing creates a half-wired state. The upward dependency on `scan_vis`/`projects_dir`/`FO_CLAUDE` is unchanged from the earlier branch and was settled there (pass-2 #4; C12). This review raises nothing new against it, and while the tool is inert, the test suite is what holds that contract to main. The single most important structural concern is small and lies in the handoff, not the code: §9, the second unit's work list, does not include reverting the tool's own "NOT YET WIRED" header. A literal replay of the facc8648 diffs would leave a live tool describing itself as dead. Both findings are fixable in place with doc edits; nothing calls for restructuring.

## Goal-Alignment Note

- **Success criterion (verbatim):** a markdown report saved to /workspace/.worktrees/wt-2026-12-09-first-open-host-tool/docs/reviews/architecture-review-2026-12-09-first-open-host-tool-p1.md, structured per the architecture-review skill, with `Commit: 90b2e60d` as its first line.
- **Answered:** yes. The three focus areas are covered: the boundary with `cc-isolated.sh`/`cc-exit-scan.sh` (Dependency Map, What Looks Good), the inert landing and the hook-pattern deferral (finding 2, What Looks Good), and the test's direct sourcing (What Looks Good, finding 1's re-source note).
- **Out of scope:** behaviour of the tool's checks (fact-check and other critics); the copied `docs/reviews` records (context only); settled rows C10 and C12 and pass-2 architecture #4, which are not re-raised because there is no new evidence.
- **Escalate:** nothing blocking.
- **Decisions I made:** I treated the diff as in scope under "module structure" (new internal-only module) rather than skipping it. I did not re-raise the upward dependency, because sourcing the whole launcher in the test makes it visible but does not change the earlier acceptance. I rated finding 2 Informational, not Minor, because the file is inert and the second unit's host check covers its final content.
