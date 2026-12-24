Commit: 5e026a41

# Security Review — chore/retire-auto-approve-hook

**Scope:** `git diff main...HEAD` (full branch, final confirming pass)
**Date:** 2026-12-24
**Based on:** docs/reviews/code-fact-check-report-2026-12-24-retire-auto-approve-hook.md (k=3, 38 claims)

**Result:** nothing in the diff loosens a check. Pass 1's three findings are fixed in 5e026a41. One new finding, Informational: the new wiring test fails falsely when its temp path contains `auto-approve`.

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
S5: test temp path (TMPDIR)   — runtime-mutable — trusted for exec; not trusted to be free of any given text
```

The branch removes one route from S1 to "runs with no prompt" (B1) and one downloaded binary (B4). B2 keeps its other members, whose files the diff does not touch. The assumption to test is that B3 drops the old entry and keeps the rest.

## Findings

#### 1. The retirement test searches for `auto-approve` in a file that also holds the temp path

**Severity:** Informational
**Location:** `test/link-claude-home-wiring.bats:233-235`
**Boundary:** B3
**Move:** #3 (check the error path)
**Confidence:** High (executed)
**Legibility-target:** for-author

**Evidence:**
```
  run grep -c 'auto-approve' "$DEST/settings.json"
  [ "$status" -eq 1 ]
  [ "$output" -eq 0 ]
```

`$DEST` sits under the temp dir, and the merge writes it into every hook command and several deny rules. When `TMPDIR` contains `auto-approve`, as a scratch directory named after this branch does, the search matches those paths and case 10 fails although the entry is gone. Observed: 17 of 18 cases pass with such a `TMPDIR`, 18 of 18 with a neutral one. This fails closed: it cannot hide a surviving entry, so it is a false alarm and not a security hole.

**Recommendation:** Search for the file name, `auto-approve-allowed-commands`, instead. Optional; it does not need another pass on security grounds.

## Pass 1's findings

| Pass 1 | State at 5e026a41 |
|---|---|
| 1. The way back restores an approver with no re-probe | Fixed: log row 97 says "first re-run its tests and trust probes on the Claude Code version then installed"; pre-mortem row 9 |
| 2. Old entry and old file can both survive and still approve | Fixed: guide's last bullet and pre-mortem row 8 name the cases and say to delete the entry by hand |
| 3. The guide lost its mention that an `Edit` deny misses some shell writes | Fixed: `guides/bare-host-hook-wiring.md:217-218`. Executed: the guard gives no answer to `ln -sf` onto the settings file, and denies `cp` and `install` onto it |

## What was run

Merge variants, with this branch's `hooks/lib/wiring-merge.jq` and `hooks/wiring.json` on scratch files. The starting settings were produced by merging main's `hooks/wiring.json`.

| Variant | Old entry | Guard | Gate | Credentials deny |
|---|---|---|---|---|
| V0: as main's wiring merged them | 0 | 1 | 1 | 1 |
| V1: a user's hook added to our group | 1 | 1 | 2 | 1 |
| V3: old entry spelled `$HOME/...` | 1 | 1 | 2 | 1 |
| V4: `permissions.deny` is not an array | merge fails (jq exit 5) | — | — | — |

- V0's result equals a merge into empty settings, and its permissions block is identical before and after.
- In V1 and V3 the commit gate is wired twice. That runs the same check twice and removes nothing. The guide says these entries can stay.
- A missing hook file exits 127 with empty output: no approval, and not the blocking exit 2.

Fact-check claim 10b (Incorrect: which folder changes ask) errs toward more prompts than the text says, so it has no security effect. Claims 13a and 13b describe a surviving entry as more permissive than it is, which is the safe direction.

## Untested bypass candidates

- A Claude Code release that treats a hook's exit 127 as blocking or approving. Not tested: it depends on future versions.
- `auto` mode with and without the hook. Not tested: it needs a live model call.
- The 15 corpus calls that `rerun.out.txt` lists as skipped. Not traced: the "nothing starts running" conclusion rests on the hook's single output, not on the corpus alone.

## Endorsement Claims

- **Claim:** Merging this branch's wiring into settings that main's wiring produced removes the auto-approve entry and leaves the guard, the commit gate and the `Bash(*.credentials.json*)` deny present once each.
  **Location:** `hooks/wiring.json:69-89`, `hooks/lib/wiring-merge.jq`
  **Evidence:** executed
  **Verified:** variant V0, and all 18 cases of `test/link-claude-home-wiring.bats` with a neutral temp path.
  **Not verified:** a container started from an image built from this commit.
  **route: code-fact-check**
- **Claim:** The diff changes no line of the write guard, the commit gate, the merge program, `scripts/`, `install.sh`, `link-claude-home.sh` or `docs/constraints.md`.
  **Location:** branch diff
  **Evidence:** executed
  **Verified:** `git diff --stat main...HEAD` on those paths is empty.
  **Not verified:** how those files behave on the Claude Code release the next image build installs.
  **route: code-fact-check**
- **Claim:** The deleted hook's one decision output was `allow`.
  **Location:** `hooks/auto-approve-allowed-commands.sh:504` at main (deleted here)
  **Evidence:** read-static
  **Verified:** a search of the whole file for decision, input-rewrite, context and message fields finds one emitted decision, at `:504`; pass 1 read `main()` whole.
  **Not verified:** the body of the helper `load_rules`, read in part in pass 1.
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
| `shfmt` layer (removed) | release asset, deploy-time | pinned SHA-256 | cleared: the download and its check left together |
| elan layer, comment at `:421-423` | release asset, deploy-time | pinned SHA-256 | cleared: the diff changes its comment, not its commands |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | The retirement test fails falsely when the temp path contains `auto-approve` | Informational | B3 | `test/link-claude-home-wiring.bats:233-235` | High |

## Overall Assessment

The change narrows the system: it removes a component whose one decision was to approve, and a downloaded binary that sat on the permission path. H1 is unaffected, because the remaining gates still come from the image or a reviewed copy. The residual risks (a stranded entry, `ln -sf` past an `Edit` deny, the credentials rule's glob gap) are stated in the guide, which S1 accepts. No security findings within the code paths read and run; endorsement claims are pending execution verification, and the image build is untested. The one finding is a false alarm in a test, fixable with a longer search string.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to docs/reviews/security-review-2026-12-24-retire-auto-approve-hook.md, structured per the security-reviewer skill.
- **Answered:** whether the removal loosens a check (nothing found), and whether pass 1's three findings are fixed (yes).
- **Out of scope:** the image build, `auto` mode, the write guard's own gaps, and deliberately hostile same-uid edits (constraints S1).
- **Escalate:** nothing blocks the merge on security grounds. A test gate run with a `TMPDIR` that contains `auto-approve` will show case 10 failing; rerun it with a neutral path before reading that as a defect.
