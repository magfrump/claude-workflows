Commit: 5e089c4a

# Security Review — chore/retire-auto-approve-hook

**Scope:** `git diff main...HEAD` (full branch, third and last pass)
**Date:** 2026-12-24
**Based on:** docs/reviews/code-fact-check-report-2026-12-24-retire-auto-approve-hook.md (k=3)

**Result:** no findings. Nothing in the diff was found to loosen a check, and pass 2's one finding is fixed.

## Trust Boundary Map

```
B1 (removed): [shell command the model wrote] → [auto-approve hook: allow or silence]            → [runs with no prompt]
B2:           [shell command the model wrote] → [guard, commit gate, deny rules, Claude Code]    → [runs, asks or is denied]
B3:           [settings.json already in the volume or home] → [wiring-merge.jq, matched by path] → [hooks and deny rules in force]
B4 (removed): [mvdan/sh GitHub release]       → [pinned SHA-256]                                 → [/usr/local/bin/shfmt, root-owned]
```

```
S1: tool_input.command        — request-time    — UNTRUSTED for exec (may carry text from outside)
S2: existing settings.json    — runtime-mutable — UNTRUSTED as a source of hook commands (node can edit it);
                                                  trusted for the user's own preferences
S3: hooks/wiring.json         — deploy-time     — trusted for exec (root-owned payload, or reviewed by install.sh)
S4: Claude Code's version     — deploy-time     — UNTRUSTED for "decides as it did when last probed"
                                                  (the image build installs that day's release)
S5: elan release asset        — deploy-time     — UNTRUSTED for exec until its pinned SHA-256 is checked
```

The branch removes one route from S1 to "runs with no prompt" (B1) and one downloaded binary (B4). B2 keeps its other members, whose files the diff does not touch. The assumption tested here is that B3 drops the old entry and keeps the rest.

## Findings

No findings.

## Pass 2's finding

| Pass 2 | State at 5e089c4a |
|---|---|
| 1. The retirement test fails falsely when the temp path contains `auto-approve` | Fixed: the test now searches for `auto-approve-allowed-commands`. Executed: 18 of 18 cases pass with a `TMPDIR` whose path contains `auto-approve` |

## What was run

Merge variants with this branch's `hooks/lib/wiring-merge.jq` and `hooks/wiring.json`, on scratch files. The starting settings came from merging main's `hooks/wiring.json`. Counts are wired entries.

| Variant | Old entry | Guard | Commit gate | Credentials deny |
|---|---|---|---|---|
| Before the merge | 1 | 1 | 1 | 1 |
| V0: as main's wiring merged them | 0 | 1 | 1 | 1 |
| V1: a user's hook added to our group | 1 | 1 | 2 | 1 |
| V3: old entry spelled `$HOME/...` | 1 | 1 | 2 | 1 |
| V4: `permissions.deny` is not an array | merge fails (jq exit 5) | — | — | — |

- V0's result equals a merge into empty settings. The `permissions` block of `hooks/wiring.json` is identical on main and here.
- In V1 and V3 the commit gate runs twice, which removes nothing. The guide names both cases as ones where the old entry stays.
- A missing hook file exits 127 with no output: no approval, and not the blocking exit 2.
- A leftover copy of the old hook, given a command its allow rule covers, answers `allow` where `shfmt` is present. With `shfmt` off the path it gives no answer and exits 0, as pre-mortem row 8 says. (`perl` was also off the path in that run.)
- The hook's `exit 2` for missing dependencies belongs to its separate `parse_commands` command-line mode, not to the hook path.
- The write guard gives no answer to `ln -sf` onto a protected settings file and denies `cp` onto it, as `guides/bare-host-hook-wiring.md:217-218` says.

Fact-check claim 7b (Mostly accurate: `cd sub && ls` asks only while a `Read(...)` deny rule is in force) has no effect on the security conclusion: `hooks/wiring.json` ships such rules, and without them the command runs on the user's own allow rules, not on a lost check. The fact-check's escalation, no wiring test for a group that mixes our hook with a user's, concerns the unchanged merge program; V1 shows its present behaviour is to keep the whole group.

## Untested bypass candidates

- A Claude Code release that treats a hook's exit 127 as blocking or approving. Not tested: it depends on future versions.
- `auto` mode with and without the hook. Not tested: it needs a live model call.
- The corpus calls that `rerun.out.txt` lists as skipped. Not traced: the "nothing starts running" conclusion rests on the hook's single output, not on the corpus alone.

## Endorsement Claims

- **Claim:** Merging this branch's wiring into settings that main's wiring produced removes the auto-approve entry and leaves the guard, the commit gate and the `Bash(*.credentials.json*)` deny present once each.
  **Location:** `hooks/wiring.json:69-89`, `hooks/lib/wiring-merge.jq`
  **Evidence:** executed
  **Verified:** variant V0, and all 18 cases of `test/link-claude-home-wiring.bats`.
  **Not verified:** a container started from an image built from this commit.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** The diff changes no line of the write guard, the commit gate, `hooks/lib/`, `scripts/`, `install.sh`, `link-claude-home.sh` or `docs/constraints.md`.
  **Location:** branch diff
  **Evidence:** executed
  **Verified:** `git diff --stat main...HEAD` on those paths is empty.
  **Not verified:** how those files behave on the Claude Code release the next image build installs.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** The deleted hook's one decision output was `allow`.
  **Location:** `hooks/auto-approve-allowed-commands.sh:504` at main (deleted here)
  **Evidence:** read-static
  **Verified:** a search of the whole file for decision, input-rewrite and context fields finds one emitted decision, at `:504`; the end of `main()` around it was read.
  **Not verified:** the body of the helper `load_rules`, not read in this pass.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**

## Primitive sweep

Primitive: process exec through the wired `PreToolUse` hooks that match Bash

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `hooks/wiring.json:76` (write guard) | S3 | root-owned payload, or reviewed copy | cleared: unchanged |
| `hooks/wiring.json:85` (commit gate) | S3 | same | cleared: wired once after the merge |
| auto-approve entry (removed) | S3, or S2 where it survives | location match in the merge | cleared: residual stated in the guide |

Primitive: binary download in `devcontainer-config/Dockerfile`, diff scope

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `shfmt` layer (removed) | release asset, deploy-time | pinned SHA-256 | cleared: the download and its check left together; nothing in `devcontainer-config/`, `scripts/` or `test/` still names it |
| elan layer, comment at `:421-423` | S5 | pinned SHA-256 | cleared: the diff changes its comment, not its commands |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| — | No findings | — | — | — | — |

## Overall Assessment

The change narrows the system: it removes a component whose one decision was to approve, and a downloaded binary that sat on the permission path. H1 is unaffected, because the remaining gates still come from the image or a reviewed copy. The residual risks (a stranded entry, `ln -sf` past an `Edit` deny, the credentials rule's glob gap) are stated in the guide, which S1 accepts. No findings within the code paths read; endorsement claims pending execution verification. The image build is untested.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to docs/reviews/security-review-2026-12-24-retire-auto-approve-hook.md, structured per the security-reviewer skill.
- **Answered:** whether the removal loosens a check (nothing found), and whether pass 2's finding is fixed (yes).
- **Out of scope:** the image build, `auto` mode, the write guard's own gaps, and deliberately hostile same-uid edits (constraints S1).
- **Escalate:** nothing blocks the merge on security grounds.
