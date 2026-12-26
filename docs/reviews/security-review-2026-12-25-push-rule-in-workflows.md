Commit: 0c69bc8a

# Security Review: docs/push-rule-in-workflows (confirming pass)

**Scope:** `git diff main...HEAD` at 0c69bc8a
**Date:** 2026-12-25
**Based on:** fc-findings.md (three fact-check replicates, merged)

Result: one Informational finding, nothing at Low or above, no HALT block. No changed sentence loosens the owner's push rule or adds an approval to it. `docs/constraints.md` is unchanged on this branch.

## Trust Boundary Map

```
B1: [outside PR title / head name]   → [gh pr list --jq filter]                → [text the session reads and records]
B2: [recorded PR list]               → [agent fills in the step 7 command]     → [shell: gh pr create --title/--body]
B3: [recorded PR head name]          → [agent fills in steps 3 and 5]          → [shell: git fetch / git merge]  (older text, row A6)
B4: [session's local commits]        → [Operating Modes: ask, or draft PR only] → [remote branch / draft PR]
B5: [refresh branch + user approval] → [Promote now, --force-with-lease]       → [shared remote dev]
```

```
S1: PR title              request-time     UNTRUSTED for shell; printed as data by the filter
S2: PR head name          request-time     UNTRUSTED for shell; the filter only tests it
S3: PR number, date       request-time     trusted for shell (digits; the date is supplied by the caller)
S4: local origin/dev ref  runtime-mutable  trusted for a lease only as fresh as the last fetch
S5: user's approval       request-time     trusted for the action and refs the prompt names
```

Outside text enters through titles and head names. The new step 7 command takes only numbers and a date, so B2 carries no outside text if followed. B3 is the settled row A6 and is not filed again.

## Findings

#### 1. The promote command's lease can move past the `dev` tip the user was shown

**Severity:** Informational
**Location:** `workflows/branch-strategy.md:371-380`
**Boundary:** B5
**Move:** 4 (time of check to time of use)
**Confidence:** High on the git behaviour (executed). Low that a session hits it, because no step tells it to fetch between the prompt and the push.
**Legibility-target:** for-author

**Evidence:**
> `git push --force-with-lease origin dev-refresh-<YYYY-MM-DD>:dev`, pointing `dev` at the refresh; the

> (`git rev-parse origin/dev`) first if you want a recovery point.

A bare `--force-with-lease` compares remote `dev` with the local `origin/dev`, not with the tip that stood when the user approved. In a throwaway repo, a teammate pushed to `dev` after the prompt:

| Push | Result |
|---|---|
| Bare lease, no fetch since the prompt | rejected, "stale info" |
| Bare lease, after `git fetch origin` | `+ 8471575...6ad8dc9 … (forced update)`; the teammate's commit left `dev` |
| `--force-with-lease=dev:<sha seen at the prompt>`, after the same fetch | rejected, "stale info" |

The likely slip is a session that sees "stale info", fetches and retries under the old approval.

This is not rated higher for two reasons:
- The prompt already says promotion discards what is on `dev`, so the approval arguably covers it.
- The bare lease is older than this branch, which corrected only the source ref.

It should not block the merge.

**Recommendation (optional):** pin the lease. This adds no approval or step for the user. Replace the command with:

`git push --force-with-lease=dev:<sha> origin dev-refresh-<YYYY-MM-DD>:dev`

and replace the closing sentence with: "The current tip is `<sha>` (from `git rev-parse origin/dev`); keep it if you want a recovery point." If the author prefers no more edits on this pass, a line under "For the dev cycle" in the research doc is enough.

## Approval check: each changed sentence against "Operating Modes"

| Location | Looser? | Stricter? | Basis |
|---|---|---|---|
| `workflows/branch-strategy.md:94-97` "Opening a PR" | no | no | Covers draft only, ordinary pushes while it is a draft, /active asks, and force-push in either mode |
| `workflows/branch-strategy.md:344-346` asks before pushing again when no draft PR exists | no | no | The rule's "ask before any other push" |
| `workflows/branch-strategy.md:348-350` closing the draft PR | no | no | "tell the user it can be closed" neither closes it nor asks |
| `workflows/branch-strategy.md:375` Abort option | no | no | "nothing more is pushed" is accurate, since the refresh branch is already up |
| `workflows/branch-strategy.md:419` "Done when" | no | no | `dev` still needs explicit approval |
| Stale-branch "Action" and the quick-reference rows | no | no | They link to, or shorten, the text above |
| `workflows/pr-prep.md:28`, `:314` | no | no | `:28` sets the mode rule for every step on that path; `:314` adds the force-push case |
| `guides/pr-prep-quick-ref.md` steps 2 and 5 | no | no | Same as above |
| `guides/parallel-sessions.md:85` | no | no | Narrower than the old "push all branches". It does not restate the /active approval, but the rule still loads |

## Endorsement Claims

The execution results in fc-findings.md are not routed again.

- **Claim:** The step 7 `gh pr create` template has no slot for a PR title or head name from another PR.
  **Location:** `workflows/branch-strategy.md:338-346`
  **Evidence:** read-static
  **Verified:** its placeholders are the date and PR numbers, and the next paragraph says to use numbers, not titles.
  **Not verified:** what a session writes if it expands the body beyond the template.
  **Legibility-target:** for-orchestrator-synthesis
- **Claim:** The changed check loop in the skill guide passes skill names to `grep` and `echo` as quoted values.
  **Location:** `guides/skill-trigger-guide.md`, first check command
  **Evidence:** read-static
  **Verified:** `"$name"` and `"$(dirname "$skill")"` are quoted; the change touched only a comment and the printed label.
  **Not verified:** a skill directory whose name starts with `-`.
  **Legibility-target:** for-orchestrator-synthesis

## Untested bypass candidates

The step 1 filter is a selection aid, not a security guard. These heads were read against the pattern, not run:
- `dev-refresh-1234-ticket` is dropped (already a fact-check caveat).
- An outside PR whose head is named `dev-refresh-2026-x` is left out of the integration without a message. The effect is an omitted PR, not extra access.
- `Dev-Refresh-2026-01-01` is kept, because the match is case-sensitive. The documented command never creates that name.

## Primitive sweep

Primitive: shell commands an agent fills in and runs (changed lines, plus siblings in the same procedure)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `workflows/branch-strategy.md:237-238` `gh pr list --jq` | S1, S2 | single-quoted filter; values are output only | cleared |
| `workflows/branch-strategy.md:262-263`, `:319` fetch and merge | S2 | none | settled, row A6 |
| `workflows/branch-strategy.md:338` push of the refresh branch | S3 | Operating Modes | cleared |
| `workflows/branch-strategy.md:339-341` `gh pr create` | S3 | double quotes; numbers only | cleared |
| `workflows/branch-strategy.md:371` promote push | S3, S4, S5 | explicit approval and lease | Finding 1 |
| `guides/skill-trigger-guide.md` first check command | local directory names | quoted | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | The promote command's lease can move past the `dev` tip the user was shown | Informational | B5 | `workflows/branch-strategy.md:371-380` | High (behaviour), Low (likelihood) |

## Overall Assessment

The change tightens the text around pushes and matches the owner's rule in both modes. The new commands carry no outside text into a shell. The "Promote now" command now pushes the branch the user is approving. Finding 1 is optional hardening of an older weakness. No blocking findings within the text read and commands run; the two endorsement claims rest on reading.

## Goal-Alignment Note
- Success criterion (restated verbatim): every claim or finding is checked against the actual text or by execution, with verbatim evidence and `path:line`, in the format your skill file sets.
- Answered: yes, one Informational finding, executed in a throwaway repo
- Out of scope: branch names in refresh steps 3 and 5 (row A6, settled); commit 06464e1f's message (row A9)
- Escalate: nothing
