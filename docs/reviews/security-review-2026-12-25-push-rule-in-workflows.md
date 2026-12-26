Commit: 06464e1f

# Security Review: docs/push-rule-in-workflows (confirming pass)

**Scope:** `git diff main...HEAD`, the workflow, guide and global-instruction text, with the enclosing sections read in full
**Date:** 2026-12-25
**Based on:** `fc-findings.md` (three replicates merged); threat model S1 and H1 from `git show main:docs/constraints.md`

**User goal:** land text fixes so that the workflows and guides say what the owner's push rule says, with commands that work in an agent's shell.

**Result:** one Medium finding, in older text, and one Informational note. No changed sentence loosens the push rule or adds an approval it doesn't have.

## Trust Boundary Map

```
B1: [PR title / head branch from GitHub] → [jq filter, agent reads the list]     → [agent's shell: fetch, merge, gh pr create]
B2: [session's local refs]               → [Operating Modes: draft PR or ask]    → [remote feature / dev-refresh branch]
B3: [session's local refs]               → [approval prompt, user picks Promote] → [shared `dev` on the remote]
```

| Label | Source | Mutability | Trust by sink |
|---|---|---|---|
| S1 | PR title | request-time, outside text | UNTRUSTED for shell; the new step 7 text keeps it out of the command |
| S2 | PR head branch name | request-time, outside text | UNTRUSTED for shell; settled as rubric row A6 |
| S3 | PR number | assigned by GitHub | trusted for shell (digits) |
| S4 | Local `dev` ref | runtime-mutable by any session | UNTRUSTED as the content of an approved force-push, because it may not be what the user approved |
| S5 | `<YYYY-MM-DD>` | supplied by the session | trusted for shell |

The diff adds one shell command, `gh pr create` with a title and body. It fills that command only from S3 and S5. The remaining risk is at B3, where the approved action and the documented command differ.

## Findings

#### 1. The "Promote now" command does not push the branch the user approved

**Severity:** Medium
**Location:** `workflows/branch-strategy.md:370-371`. This line is the same on main (line 354 there). The branch edits the prompt around it and adds line 348, which acts on its result.
**Boundary:** B3
**Move:** 4 (check versus use) and 5
**Confidence:** High on the behaviour (executed). Medium that a session copies the command without moving local `dev` first.
**Legibility-target:** for-orchestrator-synthesis

**Evidence (verbatim):**
```
>   - **Promote now (force-push `dev`)** → I run `git push --force-with-lease origin dev` pointing
>     `dev` at the refresh; the old `dev` tip leaves the shared ref.
```
`git push … origin dev` pushes the session's **local `dev`**, not `dev-refresh-<YYYY-MM-DD>`. No refresh step moves local `dev`: step 2 creates `dev-refresh-…`, and nothing later renames it. The lightweight reset at `:182-185` does rename (`git branch -m dev-new dev`) before the same command, so the command works there and not here.

I ran it in a throwaway repo, from the refresh branch:
- **Local `dev` equal to `origin/dev`:** it prints `Everything up-to-date`, and remote `dev` is unchanged.
- **Local `dev` holding an unpushed commit:** remote `dev` was force-updated to that commit (`remote dev now: local only, unreviewed`). The user had approved publishing the refresh.

This needs no hostile party. Merging features into local `dev` is this workflow's daily step (`:80-84`), so unpushed commits there are normal.

New line 348 then builds on the result: "Once the refresh is promoted to `dev`, tell the user it can be closed". After the no-op case, a session could say that when nothing was promoted.

**Recommendation:** name the source branch and pin the lease to the tip the user was shown. This adds no approval or step. Replacement for lines 370-371:

```
>   - **Promote now (force-push `dev`)** → I run
>     `git push --force-with-lease=dev:<current origin/dev sha> origin dev-refresh-<YYYY-MM-DD>:dev`,
>     which points `dev` at the refresh; the old `dev` tip leaves the shared ref.
```
I ran this form too, and it moved remote `dev` to the refresh tip. The line predates the branch and is not one of F1 to F8, so deferring it with an override-log row is also reasonable. Of the two, I'd fix it here: it is one line, inside a prompt this branch already edits.

#### 2. The refresh filter drops a head by name without saying so

**Severity:** Informational
**Location:** `workflows/branch-strategy.md:236-243`
**Boundary:** B1
**Move:** 11
**Confidence:** High
**Legibility-target:** for-author

**Evidence (verbatim):** `select(.headRefName | test("^dev-refresh-[0-9]") | not)`

The fact-check already notes that a head such as `dev-refresh-2fa` is dropped. The security effect is small, because the filter fails toward leaving a PR out of a test branch and never toward merging or publishing one. Someone choosing such a name on purpose is out of scope (constraints S1).

**Recommendation:** no change needed. If the line is edited anyway, use `test("^dev-refresh-[0-9]{4}-[0-9]{2}-[0-9]{2}")`.

## Untested bypass candidates

For the filter, as a guard against re-merging an old refresh. I read these against the pattern and did not run them:
- A refresh branch given another name, such as `dev-refresh2-…` or `integration-…`, is not filtered. Step 2 fixes the name, so this needs a departure from the procedure.
- A feature branch cut from an old refresh branch carries its commits under a different name. No name filter can catch that.
- A capitalised `Dev-Refresh-…` is not filtered.

## Push-rule check

I compared each changed sentence with `global-instructions/CLAUDE.md:87, 93, 103`.

| Location | Against the rule |
|---|---|
| `branch-strategy.md:94-97` | Matches in both modes, including the force-push after a rebase |
| `branch-strategy.md:332-346` (step 7) | Matches. "Ask before pushing to it again" follows from "ask before any other push", because no draft PR exists |
| `branch-strategy.md:348-350` | Matches. It tells the user the PR can be closed and does not let the session close it; branch deletion stays gated |
| `branch-strategy.md:372-376` | Matches. "Nothing more is pushed" is true now that the branch is already up |
| `branch-strategy.md` "Done when", quick-reference rows, stale-branch **Action** | Match; **Action** now links to the rule |
| `pr-prep.md:28` and `:314` | Match. `:314` doesn't repeat "ask first" for /active, but `:28` covers every push on that path |
| `pr-prep-quick-ref.md:16`, `:65` | Match in both modes |
| `parallel-sessions.md:85` | Narrower than before ("each finished branch" with a draft PR, not "all branches"). It doesn't repeat the /active approval, and it doesn't waive it |

`branch-strategy.md:437` ("Close the PR (if open), delete the branch (with user approval…") can be read as gating only the deletion. It is older text, untouched here, so I did not file it.

## Endorsement Claims

- **Claim:** the new `gh pr create` example takes no outside text; its placeholders are dates and PR numbers.
  **Location:** `workflows/branch-strategy.md:337-346`
  **Evidence:** read-static
  **Verified:** I read the command and the "by number, never by title" sentence after it. The fact-check already ran the command without a terminal and showed that a double-quoted title would execute.
  **Not verified:** what a session writes if it expands the body beyond the template.
- **Claim:** the changed sentences I read contain no instruction to push, force-push, close or delete without an approval that `global-instructions/CLAUDE.md:87-103` requires.
  **Location:** the rows in the table above
  **Evidence:** read-static
  **Verified:** each row compared with the rule text on this branch.
  **Not verified:** `workflows/review-fix-loop.md`, which `pr-prep.md` step 3 runs; I did not read it for push wording.

## Primitive sweep

Primitive: shell or remote-write commands in the refresh procedure and its prompt

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:236` `gh pr list … --jq` | S1, S2 (output only) | jq prints text, runs nothing | cleared (executed by the fact-check) |
| Step 3 `git fetch` / `git merge` | S2 | none | settled, rubric row A6 |
| Step 5 `git merge origin/<new-headRef>` | S2 | none | settled, rubric row A6 |
| Step 4 `git show`, `grep` | repo paths | `grep` pattern single-quoted; `git show` argument unquoted | cleared: older text, and paths come from the session's own conflict list |
| `:338` `git push -u origin dev-refresh-…` | S5 | Operating Modes | cleared |
| `:339` `gh pr create` | S3, S5 | numbers only | cleared |
| `:370` `git push --force-with-lease origin dev` | S4 | user approval, but of different content | Finding 1 |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | "Promote now" pushes local `dev`, not the approved refresh | Medium | B3 | `workflows/branch-strategy.md:370-371` | High / Medium |
| 2 | Filter drops a head by name without saying so | Informational | B1 | `workflows/branch-strategy.md:236-243` | High |

## Overall Assessment

The changes tighten the text to the owner's rule, and the new command keeps outside text out of the shell. The most important item is Finding 1: the approval prompt promises one push and names a command that does another. It predates the branch and has a one-line fix that adds no approval. Beyond the two findings, there are no findings within the text read; endorsement claims are read-static, scoped as stated.

## Goal-Alignment Note
- Success criterion (restated verbatim): every claim or finding is checked against the actual text or by execution, with verbatim evidence and `path:line`, in the format your skill file sets.
- Answered: yes, for the security focus
- Out of scope: rubric row A6 (settled); deliberately hostile authors (constraints S1); the factual accuracy of the research doc, rubric and commit messages (fact-check)
- Escalate: nothing. The orchestrator decides whether to fix Finding 1 here or defer it as older text.
