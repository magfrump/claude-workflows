# Security Review: docs/push-rule-in-workflows

**Scope:** `git diff main...HEAD` (8 files); `workflows/branch-strategy.md` lines 60-460 read in full, other changed files at the changed sections and their next uses
**Date:** 2026-12-25
**Based on:** fc-findings.md (24 claims: 19 Verified, 5 Mostly accurate); threat model S1 and H1 from `main:docs/constraints.md`
Commit: 8f652e9f

## Trust Boundary Map

```
B1: [PR author's branch name and title]  → [gh pr list output → agent fills in <headRef>] → [agent's shell]
B2: [agent in /away or /active mode]     → [approval sentences in workflows/guides]       → [shared remote: push, PR, dev]
B3: [agent-written title and body]       → [gh pr create argv]                            → [published PR]
```

| Source | Mutability | Trust per sink |
|---|---|---|
| S1: `headRefName` | request-time, outside text | UNTRUSTED for a shell; fine as display text |
| S2: PR `title` | request-time, outside text | UNTRUSTED for a shell; fine as display text |
| S3: PR `number` | assigned by GitHub | trusted for a shell (an integer) |
| S4: date and fixed title/body words | agent-filled | trusted for a shell |

Outside text enters through B1. The diff guards titles but not branch names. B2 is the approval rule. The changed sentences match it, with one shortened summary (Finding 2).

## Findings

#### 1. Step 3 puts another person's branch name unquoted into the shell, and the new warning covers only titles

**Severity:** Medium
**Location:** `workflows/branch-strategy.md:260-261`, same pattern at `:317`; new warning at `:342`
**Boundary:** B1 (S1)
**Move:** 2, 12
**Confidence:** High that the copied command runs embedded code. Low to Medium that it happens in practice: it needs a PR from someone who chose such a name, and an agent that copies it without noticing.
**Legibility-target:** for-author
**Provenance:** the command lines are older than this branch. The branch rewrote the step's lead sentence (`:255-257`) and added the warning at `:342`.

Evidence:
```
260	git fetch origin <headRef>
261	git merge origin/<headRef> --no-edit
317	git merge origin/<new-headRef> --no-edit
342	Name the PRs by number, never by title: the shell would run a backtick or `$(…)` in a title.
```

Git accepts branch names containing `;`, `$`, `(`, `)` and backticks. I tested this in a throwaway repo:
- `git check-ref-format --branch` accepted both `feat/x;touch${IFS}PWNED;#` and `feat/$(touch${IFS}PWNED2)`.
- The first name, pasted unquoted as in step 3, created `PWNED`.
- The second name, inside double quotes, still created `PWNED2`. Double quotes are therefore not a fix.

The step 1 filter prints such a name unchanged. This is outside text, so S1's exclusion of a hostile loop does not apply.

**Recommendation:** use the PR number, which the recorded list already holds. This adds no step, approval or stop. It also fetches the right commits for a PR from a fork, whose branch is not on `origin`. In a throwaway repo with a `refs/pull/7/head` ref, both commands worked.

Replace `:256-262`, from "Merge from the remote ref", with:

> Merge from the PR's own ref so you integrate exactly what's under review, not a stale local copy. Use the number, not the branch name: the shell would run a `;` or `$(…)` in a branch name.
>
> ```bash
> git fetch origin pull/<n>/head
> git merge FETCH_HEAD --no-edit
> ```

Replace `:317` with:

> `git fetch origin pull/<n>/head && git merge FETCH_HEAD --no-edit`

If the author wants to keep the code lines out of this branch, file it as a follow-up. It is not a regression.

#### 2. The GitHub-path sentence drops "while the PR is a draft"

**Severity:** Low. The same sentence sends the reader to the full rule, which is loaded in every session, so the sentence alone does not grant the push.
**Location:** `workflows/pr-prep.md:28`
**Boundary:** B2
**Move:** 5
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
```
in /away mode, only a draft PR and ordinary pushes to it go without asking.
```
The rule says: "later ordinary pushes to it while the PR is a draft; … ask before any other push".

This workflow later marks the draft ready (`:440`, "marking the draft PR ready for review"). A session that then pushes a review fix could read "ordinary pushes to it" as still covering that push. The rule requires asking at that point. `branch-strategy.md:95` already has the limit ("while it stays one").

**Recommendation:** replace with "in /away mode, only a draft PR, and ordinary pushes to it while it stays a draft, go without asking."

#### 3. The stale-branch "Action" says to rebase, then links to a section that is silent on the force-push

**Severity:** Informational. The linked command is a plain `git push -u`, which git rejects after a rebase of pushed commits. Forcing it is separately gated by the rule.
**Location:** `workflows/branch-strategy.md:432`, linking to `:93-101`
**Boundary:** B2
**Move:** 3
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
```
Rebase onto main and either merge into dev or open the PR now (as in [Opening a PR](#opening-a-pr)).
```

A branch more than 7 days old may already be pushed. The changed text at `pr-prep.md:314` covers this case; this route does not.

**Recommendation (optional):** after the link, add "; if the branch was already pushed, the push after a rebase is a force-push, which needs approval". This restates the rule and adds no approval.

## Endorsement Claims

- **Claim:** The new `gh pr create` command passes title and body as one argument each and has no slot for outside text except PR numbers.
  **Location:** `workflows/branch-strategy.md:337-339`
  **Evidence:** executed
  **Verified:** ran with placeholders filled, stdin closed and a stub `gh` that printed its argv.
  **Not verified:** a real `gh` against GitHub.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** The step 1 filter prints a title containing backticks and `$(…)` as text without running it.
  **Location:** `workflows/branch-strategy.md:235-236`
  **Evidence:** executed
  **Verified:** sample JSON through `jq -r`. The `dev-refresh-` entry was dropped, and the hostile title and branch name were printed literally.
  **Not verified:** `gh`'s built-in jq. What happens when the printed branch name is pasted is Finding 1.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** In refresh step 7, each push, PR and branch-deletion sentence I compared with Operating Modes asks for the approval the rule asks for, and I found no added one.
  **Location:** `workflows/branch-strategy.md:330-354`, `:415`
  **Evidence:** read-static
  **Verified:** compared line by line with `global-instructions/CLAUDE.md:87-103`. "Tell the user it can be closed" is a notice, not an approval request, and it does not have the session close the PR. "Ask before pushing to it again" follows from "ask before any other push", because no draft PR exists.
  **Not verified:** what a session does with a PR it was told may be closed.
  **Legibility-target:** for-orchestrator-synthesis
  **route: code-fact-check**
- **Claim:** The revised "Abort" option describes the state accurately after step 7's push: "nothing more is pushed, and the draft PR stays open until you say".
  **Location:** `workflows/branch-strategy.md:371-372`
  **Evidence:** read-static
  **Verified:** the prompt follows the push and PR creation in step 7.
  **Not verified:** the case where the user approved a push without a draft PR (the fact-check's caveat).
  **Legibility-target:** for-orchestrator-synthesis

The changed lines at `guides/pr-prep-quick-ref.md:16` and `:65`, `workflows/pr-prep.md:314` and `guides/parallel-sessions.md:85` raised no security finding on reading. The `parallel-sessions.md` change narrows the old "push all branches".

## Primitive sweep

Primitive: outside text placed in a shell command (refresh procedure and the changed command blocks)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `workflows/branch-strategy.md:260` | S1 | none | Finding 1 |
| `workflows/branch-strategy.md:261` | S1 | none | Finding 1 |
| `workflows/branch-strategy.md:317` | S1 | none | Finding 1 |
| `workflows/branch-strategy.md:338` `--title` | S4 | fixed words and a date | cleared |
| `workflows/branch-strategy.md:339` `--body` | S3 | "by number, never by title" | cleared |
| `workflows/branch-strategy.md:272-273` `<path>` | path from a merged PR | none for line 272, single quotes on line 273 | not tested; a hostile file name is the same class as Finding 1. Older text, unchanged here |
| `guides/skill-trigger-guide.md` check loop | local directory names | quoted | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Branch name unquoted in the shell; warning covers only titles | Medium | B1 | `workflows/branch-strategy.md:260-261`, `:317`, `:342` | High (mechanism) |
| 2 | "while it stays a draft" missing | Low | B2 | `workflows/pr-prep.md:28` | Medium |
| 3 | Rebase route silent on the force-push | Informational | B2 | `workflows/branch-strategy.md:432` | Medium |

## Overall Assessment

The change tightens the approval text overall. I found no changed sentence that tells a session to force-push, close a PR or delete a branch without approval, and none that adds an approval the rule lacks. Finding 2 is the one place where a summary reads looser than the rule, and a few words fix it. The most important item is Finding 1. It predates this branch, but the new warning names titles as the danger while the branch name is the value the procedure tells the agent to paste. All three are text fixes in place. There is no HALT-level issue. Beyond these findings, I found nothing in the text read; endorsement claims are pending execution verification where marked.

## Goal-Alignment Note
- Success criterion (restated verbatim): every claim or finding is checked against the actual text or by execution, with verbatim evidence and `path:line`, in the format your skill file sets.
- Answered: yes; Finding 1 by execution, Findings 2 and 3 against the text
- Out of scope: the rule's own wording; a hostile loop or branch author inside the project (constraints S1); running a merged PR's build scripts in step 6, which is older and inherent to the procedure
- Escalate: nothing. The orchestrator should decide whether Finding 1's older command lines are fixed here or filed as a follow-up.
