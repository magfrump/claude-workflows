Commit: 71f3b57f

# Security Review — chore/retire-auto-approve-hook

**Scope:** `git diff main...HEAD` (full branch)
**Date:** 2026-12-24
**Based on:** docs/reviews/code-fact-check-report-2026-12-24-retire-auto-approve-hook.md (30 claims)

**Result:** nothing in the diff loosens a check. The pre-mortem misses two bypass families, neither of which this branch opens: the documented way back (finding 1), and an old entry that survives together with its old file (finding 2). Three findings, all Informational.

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
                                                  (the container installs latest)
```

The branch removes one route from S1 to "runs with no prompt" (B1) and one downloaded binary (B4). B2 keeps its other members. The assumption to test is that B3 really drops the old entry, and that whatever it does not drop is harmless.

## Findings

#### 1. Pre-mortem gap: the documented way back restores an approver with no re-probe

**Severity:** Informational
**Location:** `docs/decisions/log.md:120`
**Boundary:** B1, through S4
**Move:** #11 (enumerate bypasses), #5 (invert the access control model)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:** "Bring the hook back (`git revert`, then a release) if someone works outside Claude Code's `auto` mode in a project that allows `cd` and `git`"

An allow-only hook loosens something exactly when it approves what Claude Code would now ask about. This one copied Claude Code's own trust and rule-matching decisions, as measured on 2.1.354. It had already drifted once: the 2.1.347 re-test found two over-approvals, closed by 54f4eb4c. A revert months from now restores that copy against a newer Claude Code. The warning to re-run the tests on a version change was in the deleted hook's header ("re-run Q-082's test when a Claude Code release changes how a PreToolUse permissionDecision combines with permission rules"). A revert also restores the `hooks/wiring.json` comment that this branch corrects. It is rated Informational because nothing runs until a later, reviewed release; no mechanism is reachable from this diff.

**Recommendation:** Add to row 97: "and re-run its corpus and trust probes on the Claude Code version then installed". Add the family to the pre-mortem table.

#### 2. Pre-mortem gap: the old entry can survive with its old file still there, and then it still approves

**Severity:** Informational
**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:62`
**Boundary:** B3
**Move:** #11 (enumerate bypasses)
**Confidence:** High for the merge results, Medium that any real host is in this state
**Legibility-target:** for-author

**Evidence:** "| 3. The entry stays behind, pointing at a missing file | `bash MISSING` exits 127. […] Happens only where the user put their own hook into our group, or with `CC_SKIP_HOOK_WIRING=1`, or after a hand merge. The guide says so |"

Row 3 considers only a missing file. The merge matches groups by the literal text `<config dir>/hooks/`, so an entry under a former config dir, or one spelled `$HOME/...`, is treated as the user's own and kept (executed: V2 and V3 below). If the script is still at that path, the hook keeps approving, unmaintained, while row 97 says "No hook approves a command any more". This is today's behaviour continuing, not a new permission. Two things limit it. `install.sh` replaces the whole `hooks/` directory, so the current config dir keeps no copy. In a container built from the new image, a leftover copy finds no `shfmt` and gives no answer (executed). What remains is a bare host with `shfmt` installed and a second or moved config dir, or a bare host where `install.sh` has not been rerun.

**Recommendation:** Extend row 3 with this case, and have the guide say that an entry with another spelling or an old config dir must be deleted by hand. No code change is warranted (S1).

#### 3. The guide loses its only mention that an `Edit` deny does not stop every shell write

**Severity:** Informational
**Location:** `guides/bare-host-hook-wiring.md:212-223`
**Boundary:** B2
**Move:** #5 (invert the access control model)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** the removed lines read "The WRITE TARGETS section of the hook's header has the exact rule and the writes that an `Edit` deny may still not stop." The header they pointed to is deleted too.

The gap belongs to Claude Code, not to the hook. On 2.1.354 an allow-listed `install` or `ln -sf` ran onto an `Edit`-denied path whatever the hook answered. The guard refuses `install` on the shipped deny paths but has no answer for `ln -sf` (its `TODO(A8)`). The branch does not change that. It does remove the statement from the "Known accepted gaps" list an operator reads, leaving it in `docs/roadmap.md` ("Give the trusted-writes guard an answer for `ln -sf`") and dated research. S1 accepts a relaxation that states its residual risk, so the statement is worth keeping. The nearby word "alone" in the credentials bullet is fact-check claim 16 and is not counted again here.

**Recommendation:** Add one clause to the guide's bullet on the guard's write detection: with an allow rule for `ln`, `ln -sf` also gets past an `Edit(...)` deny.

## Pre-mortem check, row by row

| Row | Holds? | Basis |
|---|---|---|
| 1. A deny lived in the hook | Yes | The whole `main()` read: its one decision output is `"permissionDecision":"allow"`, with no input rewrite or added context, and every exit in it is 0 |
| 2. The commit gate shared the group | Yes | Executed: gate and guard wired once after the merge (V0) |
| 3. The entry stays behind | Incomplete | Finding 2; also fact-check claim 13 (a merge that cannot run, V4) |
| 4. The credentials rule went with it | Yes | Executed: the rule is present once in every merge that ran; fact-check claim 24 covers its effect |
| 5. More prompts push someone wider | Yes, stated as residual | In `auto` mode the effect runs the other way: a hook "allow" was recorded in place of the classifier's verdict, so removing it restores a review |
| 6. The Dockerfile edit | Yes, by reading | One whole layer cut; the image was not built, and the commit's `Live-verified: no` says so |
| 7. A later hook that says `allow` | Yes | Not new |
| Missing: the way back | — | Finding 1 |
| Missing: entry and file both survive | — | Finding 2 |

Merge variants, run with this branch's `hooks/lib/wiring-merge.jq` and `hooks/wiring.json` on scratch files:

| Variant | Old entry after | Guard | Gate |
|---|---|---|---|
| V0: the group as last merged | 0 | 1 | 1 |
| V1: a user's hook inside our group | 1 | 1 | 1 |
| V2: entry under a former config dir | 1 | 1 | 2 (old and new) |
| V3: entry spelled `$HOME/...` | 1 | 1 | 1 |
| V4: `permissions.deny` is not an array | merge fails, settings unchanged | — | — |

A missing hook file exits 127 with empty output, not 2, so it neither approves nor blocks.

## Untested bypass candidates

- A Claude Code release that treats a hook's exit 127 as blocking or approving. Not tested: it depends on future versions. Exit 127 as non-blocking rests on the fact-check and the guide.
- `auto` mode with and without the hook. Not tested: it needs a live model call.
- The 15 corpus calls that `rerun.out.txt` lists as "skipped". Not traced here; row 1 rests on reading the hook, not on the corpus alone.

## Endorsement Claims

- **Claim:** After the merge, settings holding the old two-hook Bash group contain no auto-approve entry, and the guard, the commit gate and the `Bash(*.credentials.json*)` deny are each present once.
  **Location:** `hooks/wiring.json:72-86`, `hooks/lib/wiring-merge.jq`
  **Evidence:** executed
  **Verified:** variant V0, and all 18 cases of `test/link-claude-home-wiring.bats` pass.
  **Not verified:** a container started from an image built from this commit.
  **route: code-fact-check**
- **Claim:** A leftover copy of the old hook emits no approval when `shfmt` is absent.
  **Location:** `hooks/auto-approve-allowed-commands.sh` at main (deleted here)
  **Evidence:** executed
  **Verified:** `ls | grep foo` with both rules allowed: `allow` with `shfmt` on the PATH, empty output and exit 0 without it.
  **Not verified:** other command shapes without `shfmt`.
  **route: code-fact-check**
- **Claim:** `main()` of the deleted hook has one decision output, `allow`.
  **Location:** `hooks/auto-approve-allowed-commands.sh:414-510` at main (deleted here)
  **Evidence:** read-static
  **Verified:** `main()` and its helper `is_command_allowed` read whole, plus a search of the file for decision, input-rewrite, context and exit statements.
  **Not verified:** the body of the helper `load_rules`, read in part.
  **route: code-fact-check**

## Primitive sweep

Primitive: process exec through the wired `PreToolUse` hooks that match Bash

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `hooks/wiring.json:74` (write guard) | S3 | payload root-owned, or reviewed copy | cleared: unchanged |
| `hooks/wiring.json:83` (commit gate) | S3 | same | cleared: wired once after the merge |
| auto-approve entry (removed) | S3, or S2 where it survives | location match in the merge | Finding 2 |

Primitive: binary download in `devcontainer-config/Dockerfile`, diff scope

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `shfmt` layer (removed) | release asset | pinned SHA-256 | cleared: the download and its check left together |
| elan layer, comment at `:421` | release asset | pinned SHA-256 | cleared: the diff changes its comment, not its commands |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | The documented way back restores an approver with no re-probe | Informational | B1 | `docs/decisions/log.md:120` | High |
| 2 | Old entry and old file can both survive and still approve | Informational | B3 | `docs/working/research-2026-12-24-retire-auto-approve-hook.md:62` | High / Medium |
| 3 | Guide loses its mention that an `Edit` deny misses some shell writes | Informational | B2 | `guides/bare-host-hook-wiring.md:212-223` | Medium |

## Overall Assessment

The change narrows the system: it removes a component whose one decision was to approve, and a downloaded binary that sat on the permission path. The guard, the commit gate and the deny rules stay wired after the merge, and H1 is unaffected, because the remaining gates still come from the image or a reviewed copy. No findings above Informational within the code paths read and run; the endorsement claims are pending execution verification by the fact-check, and the image build is untested. All three findings are fixable in place with a sentence each. The most important is the first: the note on how to bring the hook back should require re-probing it.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to docs/reviews/security-review-2026-12-24-retire-auto-approve-hook.md, structured per the security-reviewer skill.
- **Answered:** what the removal could loosen (nothing found), and whether the pre-mortem misses a bypass family (two, neither opened by this branch).
- **Out of scope:** the image build, `auto` mode, the write guard's own gaps, and deliberately hostile same-uid edits to the settings or the hooks link (constraints S1).
- **Escalate:** nothing blocks the merge on security grounds. The image build and `cc-isolated --probe-only` are still owed after the release.
