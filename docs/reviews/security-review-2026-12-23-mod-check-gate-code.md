Commit: a3f42d18

# Security Review — feat/mod-check-gate-code

**Scope:** `git diff main...HEAD` at a3f42d18, plus the enclosing hook, trailer scan, floor, gate callers, mod check, launcher probe and Dockerfile lines
**Date:** 2026-12-23
**Based on:** the fact-check summary in shared/block-2.md

No HALT pattern matched.

### Trust Boundary Map

```
B1: [loop's branch: changed paths]          → [GATE_CODE: floor / --approved heading / in-cycle fix] → [main]
B2: [git commit command + index]            → [live-verify hook, `enforcement` pattern]              → [commit]
B3: [hook text at tip and at cursor]        → [trailer scan's patterns() parser]                     → [missing-trailer list]
B4: [host checkout at main's tip]           → [release paste: 12 counted checks]                     → [install.sh on the host]
B5: [claude + planted mods in container]    → [cc-mod-check.sh exit status]                          → [image build / session launch]
```

```
S1: changed path names     — per commit    — UNTRUSTED toward merge and commit decisions; matched as data, never executed
S2: commit command text    — request-time  — honest-slip input only (S1 of the constraints); grepped, not evaluated
S3: hook text in git       — per commit    — read as text by the scan; sets no code path beyond a regex
S4: GATE_CODE, enforcement — code-constant — trusted once released (the running gate is the image's copy, H1)
S5: A, M, PATHS in paste   — cycle-written — A and M reach the owner's shell; the template is unchanged apart from PATHS and the count
```

The diff adds one path to the B1, B2 and B4 lists; B3 picks it up from the hook. It moves no boundary and adds no new source. B5's logic is unchanged (header comment only).

### Findings

Neither finding is introduced by this diff, and neither blocks the merge.

#### 1. The callers that make the mod check binding can still be self-merged

**Severity:** Informational (existing; other GATE_CODE paths are declared out of scope)
**Location:** `scripts/lib/dev-cycle-read.sh:1065`; callers at `devcontainer-config/Dockerfile:563` and `:570`, `devcontainer-config/cc-isolated.sh:768`
**Boundary:** B1, B5
**Move:** #5 invert the access control model; #11 enumerate bypasses
**Confidence:** High that the paths are unmatched (executed); Medium on impact
**Legibility-target:** the owner, when choosing what the gate-code list covers

**Evidence:**
```
GATE_CODE='^scripts/(build-loop|cc-mod-check|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'
```
```
RUN /opt/claude-workflows/scripts/cc-mod-check.sh
```
```
  probe_mods "$@" || return 1
```

`devcontainer-config/Dockerfile` and `devcontainer-config/cc-isolated.sh` do not match `GATE_CODE`. An honest edit that drops either call, or the managed-settings `RUN` between the two Dockerfile checks, needs no `merge-gate-` entry on this ground. The same loss made inside the script now does. Three things keep this at Informational:
- The hook asks for `Live-verified:` on both files.
- Both are in the hashed manifest, so a change reaches the host only through a new bless.
- The pre-mortem states the gap openly (line 17).

**Recommendation:** No change here. If the owner wants the property "no self-merge can disable the mod check", file it as its own item. It costs a merge entry for every launcher or Dockerfile change, which S1's proportionality has to weigh.

#### 2. A shebang-only change to the mod check needs no trailer

**Severity:** Informational (existing hook behaviour, now applying to one more file)
**Location:** `hooks/live-verify-gate.sh:184`
**Boundary:** B2
**Move:** #11 enumerate bypasses
**Confidence:** High (executed: shebang changed to `#!/bin/true`, hook exit 0)
**Legibility-target:** a maintainer of the hook

**Evidence:**
```
      '#'*) continue ;;            # comment
```

Both callers run the script by path, so line 1 picks the interpreter and is code. The hook reads it as a comment. An honest slip such as `#!/bin/sh` passes without a trailer. The merge gate still refuses a self-merge of it, because it judges paths, and the trailer scan lists comment-only changes too. Only the commit-time prompt is lost. The pre-mortem records this family.

**Recommendation:** Accept here. A later hook change could treat a changed `#!` first line as substantive for every gated script.

### Requested checks

- **Anchoring and precedence: sound.** `|` binds loosest and each top-level alternative carries its own `^`. The `$` inside `install\.sh$` stays local to that alternative. I ran the extracted patterns under `grep -E` (hook) and bash `=~` (scan), and the two engines agreed on all 11 paths tried. Neither pattern matched `cc-mod-check.sh.orig`, `cc-mod-checkXsh`, `x/scripts/cc-mod-check.sh` or `cc-mod-check.sh/x`. `Scripts/CC-Mod-Check.sh` matches the gate (lower-cased) and not the hook; on Linux that is a different file.
- **Trailer scan: reads the new pattern.** The value stays on one column-0 line inside single quotes with no inner quote, so `patterns()` still accepts it. The new comment lines are skipped. During the first range after merge, tip and cursor patterns differ. The scan judges a file gated at either end and prints its fourth note, which is expected once.
- **Release paste: count is right.** One `cd`, one tip check, nine PATHS and the installer make 12, in both the `case` and the refusal text. The paste test changes each path in turn and expects a refusal with no install.
- **GATE_CODE consumers:** the floor (`dev-cycle-read.sh:1097`), the `--approved` heading (`build-loop.sh:1955`), in-cycle fixes (`:2945`) and the image-lag close (`:3045`) all read the one variable. I found no consumer with a stale copy.
- **Paths still open:** finding 1; the documented hook gaps (commits made in another checkout, `git add F && git commit`), which the scan covers after the fact; and the period until the next release, when the image's old gate still self-merges a change to this script (the research doc says so).

### Bypass candidates tested

| Input | Guard | Outcome |
|---|---|---|
| Rename to an ungated name | hook | blocked (suite) |
| Deletion | hook | blocked, exit 2 (own probe) |
| Mode change (`chmod -x`) | hook | blocked, exit 2 (own probe) |
| Replaced by a symlink to `/bin/true` | hook | blocked, exit 2 (own probe) |
| `Host-tool-tested:` alone | hook | blocked (suite) |
| Shebang swap | hook | passes: finding 2 |
| Path in another case | gate | matched |

## Untested bypass candidates

- `git -C OTHER commit` and `git add F && git commit`: known hook gaps by its own header (Q-379); not re-run.
- A full `--merge` of a branch that deletes or renames the mod check: the gate judges path names, but I ran no such merge.

### Endorsement Claims

The hook and the merge gate are left out because untested candidates remain above.

- **Claim:** The release paste refuses, without running the installer, when `scripts/cc-mod-check.sh` at the tip differs from M.
  **Location:** `skills/dev-cycle/SKILL.md:326`
  **Evidence:** executed
  **Verified:** the paste test in `build-loop-orchestrator.bats` passed; it uses a stub installer and changes each path in turn.
  **Not verified:** the real `install.sh` on a host.
  **route: code-fact-check**
- **Claim:** The trailer scan lists a commit to `scripts/cc-mod-check.sh` that lacks `Live-verified:`.
  **Location:** `scripts/live-verify-trailer-scan.sh`, `patterns()` and the token loop
  **Evidence:** executed
  **Verified:** the hook and scan suites passed together (69 ok, 0 not ok), the new scan case included.
  **Not verified:** a run on this repository's main across the merge, where tip and cursor patterns differ.
  **route: code-fact-check**

I also ran the 17 orchestrator, check and merge cases selected by `image-lag|paste|GATE_CODE|own code|floor`; all passed. I did not run the full suites for those three files. The branch commit carries both trailers at column 0, each with value `no` and a reason.

### Primitive sweep

Primitive: running a script by path as a gate

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `devcontainer-config/Dockerfile:563` (`--control`) | S4 | non-zero exit stops the build | cleared; call itself is finding 1 |
| `devcontainer-config/Dockerfile:570` | S4 | non-zero exit stops the build | cleared; call itself is finding 1 |
| `devcontainer-config/cc-isolated.sh:749` | S4 | `rc` checked, any non-zero refuses the launch | cleared; call itself is finding 1 |
| release paste, `./devcontainer-config/install.sh` | S5 | 12 counted checks | cleared by the paste test |

The diff adds no `eval`, `sh -c` or interpolated shell text beyond the existing paste template.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Callers of the mod check can still be self-merged | Informational | B1, B5 | `scripts/lib/dev-cycle-read.sh:1065` | High / Medium |
| 2 | Shebang-only change needs no trailer | Informational | B2 | `hooks/live-verify-gate.sh:184` | High |

### Overall Assessment

The change tightens the gate and I found no regression: no findings of Low or above within the code paths read; endorsement claims pending execution verification. H1 and H2 hold for the added path: the running gate is the image's copy, and the paste and scan refuse on a mismatch. The point that matters most is finding 1: the script is now protected, but the lines that call it have only the trailer and the bless.

### Goal-Alignment Note

- **Success criterion restated:** a complete critique of `main...HEAD` in the security-reviewer structure, returned as the final message.
- **Answered:** pattern anchoring and precedence, how the scan reads the pattern, the release paste, and which gate paths stay open. No finding blocks landing.
- **Out of scope:** the mod check's own behaviour and exit codes, other GATE_CODE paths (finding 1 is context), and hostile authors (constraints S1).
- **Escalate:** nothing for this merge. Optional owner question for later: should the Dockerfile and `cc-isolated.sh` be gate code too?
