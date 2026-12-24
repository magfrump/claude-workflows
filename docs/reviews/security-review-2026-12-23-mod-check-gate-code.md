Commit: f351b14c

# Security Review — feat/mod-check-gate-code (pass 2, final confirming)

**Scope:** `git diff main...HEAD` at f351b14c, worktree `/workspace/.worktrees/wt-2026-12-23-mod-check-gate-code`
**Date:** 2026-12-23
**Based on:** the merged three-replicate fact-check summary and pass-1 settled items in `block-2.md`
**Threat model:** H1, H2, S1 from `docs/constraints.md` on main. The diff does not change that file.

No HALT pattern matched.

### Trust Boundary Map

```
B1: [loop's branch, changed paths]    → [floor() / --approved, GATE_CODE]           → [main]
B2: [loop's commit, index + message]  → [live-verify-gate.sh, enforcement pattern]  → [commit with trailer]
B3: [main's gate code + installer]    → [release paste: 12 counted checks]          → [host install, then image]
B4: [cc-mod-check.sh exit status]     → [Dockerfile RUN / probe_mods]               → [image built, session started]
B5: [commits on main]                 → [live-verify-trailer-scan.sh, tip + cursor] → [missing-trailer list]
```

| Source | Mutability | Trust per sink class |
|---|---|---|
| S1: changed path names in a branch | request-time | UNTRUSTED for the landing decision. Compared lower-cased and used as data, never executed |
| S2: commit command and message | request-time | UNTRUSTED as proof of a live test. The gate asks for the trailer and does not judge its value, by design |
| S3: `GATE_CODE` and the `enforcement` pattern | code-constant, in the installed copy | Trusted for gating once released (H1). The branch's copy does not judge its own merge |
| S4: A, M and PATHS in the release paste | written each cycle | Trusted for the install only after all 12 checks pass |

The diff moves no boundary. It adds one path to the guards at B1, B2, B3 and B5. B4 was already in place, and only comments and a printed heading changed there.

### Findings

No findings.

Known residuals I re-checked; none has new evidence, so none is re-filed:
- The Dockerfile and launcher lines that call the check are not gate code (settled, deferred).
- A shebang-only change reads as a comment to the hook (settled, Won't-Fix). My probe reproduced it: exit 0. The merge gate still catches it, because it reads paths.
- The old image's gate judges merges until the next release. The research doc states this.

**Bypass candidates (move 11), run against the real hook in a scratch repo:**

| Candidate | Hook exit | Result |
|---|---|---|
| Exit status changed, staged | 2 | blocked |
| Same change unstaged, `git commit -am` | 2 | blocked |
| Only `Host-tool-tested:` given | 2 | blocked |
| Deleted | 2 | blocked |
| Replaced by a directory | 2 | blocked |
| Replaced by a symlink | 2 | blocked |
| Mode change only | 2 | blocked |
| Renamed to an ungated name | 2 | blocked |
| Live line commented out | 2 | blocked |
| Comment-only edit | 0 | intended |
| `Scripts/CC-Mod-Check.sh` | 0 | a different file on Linux that nothing runs; the merge gate matches it |
| Shebang only | 0 | settled |

`GATE_CODE` against lower-cased paths:
- Matches `scripts/cc-mod-check.sh` and `Scripts/CC-Mod-Check.SH`.
- Does not match `scripts/cc-mod-check.sh.orig`, `scripts/cc-mod-check.sh/y`, `xscripts/cc-mod-check.sh` or `test/scripts/cc-mod-check.bats`.
- The `/y` case is not a hole by my reading: the file's own deletion is a changed path, and that path matches.

## Untested bypass candidates

- **Commit from another checkout (`git -C DIR commit`), or `git add F && git commit` in one command.** Not re-run. The hook's header documents both as gaps, the owner accepted them (Q-379), and the diff does not change them. The trailer scan is the after-the-fact cover.

Because of this entry, the hook gets no overall endorsement below.

### Endorsement Claims

- **Claim:** The merge gate treats a change to `scripts/cc-mod-check.sh` as gate code: the self-merge floor refuses it, and `--approved` needs a `merge-gate-` heading.
  **Location:** `scripts/lib/dev-cycle-read.sh:1065`, `scripts/build-loop.sh:1955`
  **Evidence:** executed
  **Verified:** Ran the floor cases in `build-loop-check.bats` and the `merge-gate-STEM-SHA12` case in `build-loop-merge.bats`; the 10 selected tests pass. Read the uses at `build-loop.sh:1955`, `2945` and `3045`; each compares a lower-cased path.
  **Not verified:** the copy installed in the running image, which lacks the path until a release.
  Routing: not routed; pinned by the tests named above.

- **Claim:** The release paste installs when all 12 checks agree, and refuses when any one listed path differs from M.
  **Location:** `skills/dev-cycle/SKILL.md:332`
  **Evidence:** executed
  **Verified:** `build-loop-orchestrator.bats`, 76 of 76 pass. This includes the paste run with a stub installer and the pin of PATHS to `GATE_CODE`.
  **Not verified:** a paste filled in by a live cycle and run on the owner's host with the real installer.
  Routing: not routed; pinned by the tests named above.

- **Claim:** The trailer scan reads the widened pattern and lists a commit to the script that lacks `Live-verified:`.
  **Location:** `scripts/live-verify-trailer-scan.sh:117-146`
  **Evidence:** executed
  **Verified:** `live-verify-trailer-scan.bats`, 22 of 22 pass, including the new case.
  **Not verified:** a scan of the real main from the watch Q-387 cursor after this merge.
  Routing: not routed; pinned by the tests named above.

`test/hooks/live-verify-gate.bats` also passes, 47 of 47.

### Primitive sweep

Primitive: process exec whose outcome this diff gates or re-describes

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `skills/dev-cycle/SKILL.md:332` (paste runs `./devcontainer-config/install.sh`) | S4 | `case "$n" in 12)` | cleared: count matches 1 + 1 + 9 + 1, and the test runs it |
| `devcontainer-config/Dockerfile:563`, `:570` | S3 (gated script) | non-zero exit stops the build | cleared: lines unchanged |
| `devcontainer-config/cc-isolated.sh:749` | S3 (gated script) | any non-zero exit refuses the launch | cleared: unchanged, fails closed |

The diff adds no exec, eval, fetch or deserialization site.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| — | None | — | — | — | — |

### Overall Assessment

The change tightens the posture. It adds one anchored path to two existing guards, keeps the acting copies in step through tests, and weakens no existing pattern alternative. No findings within the code paths read; every endorsement claim was executed, with its unverified hop named. The most important follow-up is operational: protection at B1 and B3 starts only once a release installs this gate code. No architectural problem.

Probe state: my processes have ended. I wrote nothing in the worktree. It already held uncommitted fact-check reports under `docs/reviews/` (one modified, three untracked) when I started. Logs are in `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-mod-check-gate-code/p2/sec.XXPWXu`.

### Goal-Alignment Note

- **Success criterion restated:** a complete critique of `main...HEAD` in the security-reviewer structure, returned as the final message.
- **Answered:** yes. No findings, so nothing from the security pass blocks landing.
- **Out of scope:** what the check does and its exit codes, other `GATE_CODE` paths, hostile authors (S1), and the settled pass-1 items.
- **Escalate:** nothing new. Already recorded: this merge needs the owner's `merge-gate-` entry, then a release and a `cc-isolated --probe-only` run.
