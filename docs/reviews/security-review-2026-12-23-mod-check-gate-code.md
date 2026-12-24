Commit: 68b55621

# Security Review — feat/mod-check-gate-code (pass 3 of 3)

**Scope:** `git diff main...HEAD` at 68b55621, in /workspace/.worktrees/wt-2026-12-23-mod-check-gate-code
**Date:** 2026-12-23
**Based on:** the merged fact-check summary in shared3/block-2.md (no Incorrect, no Stale)

### Trust Boundary Map

```
B1 (moved): [branch's changed paths]     → [GATE_CODE: floor, --approved heading, cycle-diff] → [main]
B2 (moved): [paths staged in a commit]   → [live-verify-gate.sh `enforcement`]                → [commit without a trailer]
B3 (moved): [host checkout HEAD vs M]    → [release paste, 12 counted checks]                 → [install.sh on the host]
B4:         [cc-mod-check.sh exit status] → [Dockerfile RUN / probe_mods]                     → [image built / session started]
```

```
S1: changed path names (branch, index)  — request-time  — UNTRUSTED for landing; matched as data, not executed
S2: commit command text and trailer     — request-time  — UNTRUSTED as proof; the hook only requires that it is there
S3: GATE_CODE, `enforcement`, PATHS     — deploy-time   — trusted for the gate decision when read from the installed copy (H1)
S4: cc-mod-check.sh exit status         — deploy-time   — trusted for build and launch; its source is now behind B1 to B3
```

The diff widens three existing guards by one path and changes no executable logic in B4 (the script's edit is header text). It assumes the running gate is the installed copy. Until the next release that copy does not know the new path, which the research doc states.

### Findings

No findings.

Guard bypass candidates (move 11):

| Guard | Candidate | Result |
|---|---|---|
| Hook | logic edit, no trailer | blocked (exit 2) |
| Hook | logic edit with only `Host-tool-tested:` | blocked |
| Hook | unstaged edit with `commit -am` | blocked |
| Hook | mode change; delete; rename; replaced by a symlink | all four blocked |
| Hook | `// x` line posing as a comment | blocked |
| Hook | comment-only edit | passes, as designed |
| Hook | `Scripts/CC-Mod-Check.sh` | passes. A different file on Linux that nothing runs; the pre-mortem states it |
| Hook | `scripts/cc-mod-check.sh.orig` | passes, as intended (anchored) |
| GATE_CODE | mixed-case path, lower-cased as the callers do | matches |
| GATE_CODE | `.orig`, `cc-mod-checkXsh`, `test/scripts/cc-mod-check.bats` | no match, as intended |
| GATE_CODE | `scripts/cc-mod-check.sh/x` (file replaced by a directory) | the new path does not match, but the script's own deletion is also a changed path, and that matches (deletion half read, not run) |
| Release paste | each PATHS entry changed in turn; checkout off main's tip | refused, by the branch's stub-installer test (passed here) |

Settled items (shebang-only change, callers not in GATE_CODE, hand-kept copies) have no new evidence and are not re-filed.

## Untested bypass candidates

None new. The hook's documented gaps (`git -C DIR commit`, staging in the same command, a trailer name anywhere in the command text) are unchanged and accepted under Q-379. I did not re-probe them individually.

### Endorsement Claims

The fact-check already covers these areas, so nothing is routed.

- **Claim:** A staged non-comment change to `scripts/cc-mod-check.sh` is refused by the hook unless the message carries `Live-verified:`.
  **Location:** `hooks/live-verify-gate.sh:119`
  **Evidence:** executed
  **Verified:** the hook run in a scratch repo on the real script, cases above. `test/hooks/live-verify-gate.bats` and `test/scripts/live-verify-trailer-scan.bats` also pass (69 ok, exit 0).
  **Not verified:** commits made from another checkout or worktree (the Q-379 gap), and the shebang-only case (settled).
- **Claim:** The self-merge floor and the `--approved` heading rule treat `scripts/cc-mod-check.sh` as gate code.
  **Location:** `scripts/lib/dev-cycle-read.sh:1065`, `scripts/build-loop.sh:1955`
  **Evidence:** executed
  **Verified:** the pattern sourced and matched directly, plus a filtered run of the orchestrator, merge and check suites (17 ok, exit 0). I also read the uses at `build-loop.sh:2945` and `:3045`; both refuse on a match.
  **Not verified:** the gate in the currently installed image, which predates this path.
- **Claim:** The release paste needs 12 passing checks, and the skill's PATHS and heading copies agree with GATE_CODE.
  **Location:** `skills/dev-cycle/SKILL.md:306`, `:326`, `:932`
  **Evidence:** executed
  **Verified:** the pin tests and the stub-installer test pass.
  **Not verified:** a real `install.sh` run on a host.
- **Claim:** The launcher's `probe_mods` returns failure for a non-zero status from the script.
  **Location:** `devcontainer-config/cc-isolated.sh:745`
  **Evidence:** read-static
  **Verified:** the whole function: only status 0 returns 0.
  **Not verified:** how a real `devcontainer exec` passes the status back (watch Q-511).

### Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff adds or changes no exec, eval, fetch or path-construction call site outside tests; the paste's installer call changes only its count.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| – | none | – | – | – | – |

### Overall Assessment

The change tightens three existing gates by one path and loosens none. Under H1 the script now lands only through an owner-answered entry once the release is installed. Under H2 the bypass shapes I ran were refused, apart from the accepted ones marked above. Under S1 the cost is one more path, and other self-merges are unaffected. There are no findings within the code paths read, and I see no security reason to hold the merge. What matters most afterwards is installing the release, because until then the old gate would still self-merge a change to this script.

### Goal-Alignment Note

- **Success criterion restated:** a complete security critique of `main...HEAD` in the security-reviewer structure, as the last confirming pass.
- **Answered:** yes, with no findings at any severity. The guards were exercised by probe and by the branch's own tests.
- **Out of scope:** what the mod check does and its exit codes, other GATE_CODE paths, hostile authors (S1), and the settled items.
- **Escalate:** nothing blocks. The owner's release and the live check (Q-511) are still owed, as the branch already records. The worktree had four uncommitted modified `docs/reviews/code-fact-check-report*` files before I started; I wrote nothing there.
