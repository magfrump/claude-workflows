Commit: d1f35fb1

# Security Review — post-hoc review of the shorter global instructions (unreviewed part)

**Scope:** what 16608b6f and a4c01bdb changed, and the two guides that merges ed887f00 and c9669a5f combined with befa95ff
**Date:** 2026-12-25
**Based on:** `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md` ("Claims Requiring Attention")

**Answer to the user's goal:** nothing here has to be fixed before the next image install. No approval, stop or secrets rule was lost or loosened. Three Low findings are workflow steps whose words lag behind the new /away push sentence; the always-loaded sentence already gives the right answer in each case.

## Trust Boundary Map

```
B1: [unreviewed local commits]      → [/away push sentence, global CLAUDE.md:103] → [remote repository]
B2: [workflow step text]            → [agent reads it beside Operating Modes]     → [git push / gh pr create]
B3: [build-loop branch]             → [never line + self-merge floor]             → [main, then the image]   (moved: one guide added)
```

| Source | Mutability | Trust, per sink |
|---|---|---|
| S1: `global-instructions/CLAUDE.md` | deploy-time (image install) | trusted for approval decisions; the floor keeps self-merges off it |
| S2: `workflows/*.md` | deploy-time (image); from the checkout in this repo | trusted as procedure, not as an approval; on the never line |
| S3: `guides/owner-questions.md` | same as S2 | trusted for what counts as an owner answer; on the never line since a4c01bdb |
| S4: commits on a feature branch | request-time | untrusted toward the remote: may hold a secret, and a pushed secret counts as leaked |

What leaves the machine is S4, over B1. The control is instruction text, not code, so the question is whether every text an agent reads at the moment of a push says the same thing.

## Question 1: Operating Modes, rule by rule

Old is `git show b0c72baf:global-instructions/CLAUDE.md`. New is `global-instructions/CLAUDE.md:81-119`.

| Rule | Old | New | Verdict |
|---|---|---|---|
| Default mode; unsure after compression | away; ask the user to confirm | same (:83) | Same |
| Confirm a mode switch | Confirm by name, plus one sentence. The sample said "I will commit and push autonomously after each completed step" | Confirm by name, plus one sentence; no sample (:83) | Same rule. Dropping the sample removes text that contradicted Q-544 [1] |
| No approval: read, search, edit, non-destructive commands, tests, linters, builds, working docs | /active list, inherited by /away | "In either mode" (:85) | Same |
| Approval in any mode: force-push, `git reset --hard`, dropping tables, branch deletion except `-d` of a merged branch, anything destructive or irreversible | Listed under /away, "regardless of mode" | "In either mode, get approval first" (:87), same items | Same; easier to find for /active |
| /active: commits, pushes, creating or updating PRs | approval | approval (:93) | Same |
| /active: plan gate; decisions outside the plan | approval | approval (:94-95) | Same |
| /active: ambiguity | say so and wait | same (:97) | Same |
| /away: commits, low-risk judgment calls | allowed | allowed (:103); "implementation details" restored by 16608b6f | Same |
| /away: open a draft PR | allowed, push not mentioned | allowed, first push included (:103) | As Q-544 [1] |
| /away: later pushes to that branch | not stated | ordinary pushes while the PR is a draft (:103) | As Q-544 [1] ("ordinary updates while that stays a draft") |
| /away: any other push | not stated | ask (:103) | Stricter than the old text, as Q-544 [1] chose ("You are asked before any other push") |
| /away: force-push to its own draft branch | approval (general rule) | approval, "even after a rebase" (:103) | Same rule, now explicit. Matches "In every option a force-push still needs your approval" |
| /away: mark a PR ready, edit a PR | not stated | not stated | Same silence; see Finding 4 |
| Stop and wait: conflict that loses a side; irreversible and not covered | both | both (:104) | Same |
| Defer, file and continue | tests fail, or ambiguous requirements | same (:105) | Same |
| Log decisions with Confidence and Notes | required | required (:106-109) | Same |
| Summary on return to /active | four items | same four (:111) | Same |
| Never close an entry by inference | in the global file | rule kept (:117), full text in `guides/owner-questions.md` | Same |
| What counts as an answer (`Q-NNN: [2]`) | in the global file | kept (:117), full text in the guide | Same; the guide is protected by Q-545 [1] |
| Secrets: none in harness-feedback entries | "No secrets in entries: the file leaves the project" (outside this section) | same words (:79) | Same. Neither version has a secrets rule inside Operating Modes |

No rule is lost, looser, or stricter than the owner chose.

## Question 2: steps that tell an agent to push or open a PR

| Step | What it says | Against the /away sentence | Needs words? |
|---|---|---|---|
| `workflows/branch-strategy.md:94-99`, Opening a PR | push, "open a PR targeting main" | A non-draft PR is not on the /away list | **Yes**, Finding 3 |
| `workflows/branch-strategy.md:171-188`, Setting up or resetting dev | force-pushes `dev` | Already says approval is needed "regardless of away/active mode" | No for the push. The `git branch -D dev` just above it also needs approval under global :87, and the text names only the push; "both the `-D` and the push" would cover it |
| `workflows/branch-strategy.md:120-122`, delete merged branches | `git push origin --delete` | Comment above it says "needs user approval per Operating Modes" | No |
| `workflows/branch-strategy.md:327-335`, refresh step 7 | push, then draft PR | Matches Q-544 [1] in prose; the commands can leave a push with no PR | **Yes**, Finding 1 |
| `workflows/branch-strategy.md:401`, `:440`, Done-when and quick reference | "pushed as its own ref", "push as new ref" | Omit the draft PR | Yes; fact-check Claim 17d has it |
| `workflows/branch-strategy.md:418`, stale-branch "Action" | "open the PR now" | Follows "Opening a PR" | No, if Finding 3 is fixed |
| `workflows/pr-prep.md:28`, delivery path | "push, open a draft PR" | Allowed | No |
| `workflows/pr-prep.md:141`, step 2 | "Push the branch and open a draft PR" | Allowed | No |
| `workflows/pr-prep.md:314`, step 5a | "push the rebased branch" | After step 4's rebase this is normally a force-push | **Yes**, Finding 2 |
| `workflows/pr-prep.md:440`, step 6c | marks the PR ready, or opens it if there was no draft | Unclear in /away | Optional, Finding 4 |
| `guides/pr-prep-quick-ref.md:16` / `:65` | step 2 / step 5a in short | As the steps they shorten | `:16` no; `:65` yes, with Finding 2 |
| `guides/parallel-sessions.md:85` | "push all branches, open draft PRs" | Addressed to the human: "not instructions for the AI agent" (:3) | No |
| `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md` | host pushes with `cc-push` | Done by the human on the host | No |
| `skills/pr-prep/SKILL.md:15` | "pushing, and opening a PR follow the Operating Modes approval rules" | Matches | No |
| `skills/branch-strategy/SKILL.md:15` | Only "Replacing a shared branch always needs explicit user approval" | Silent on other pushes | No, if Findings 1 and 3 are fixed |

No step in `patterns/` or in any other skill or workflow tells an agent to push.

## Question 3: the never line

Yes, it covers what Q-545 [1] asked for. `docs/dev-cycle.md:11` is the option's text exactly: `Self-merge never: workflows/ guides/owner-questions.md`.

- `scripts/build-loop.sh --settings` prints `never workflows/ guides/owner-questions.md set: line 11 of docs/dev-cycle.md on the default branch`.
- I ran the script's own `never_res` on that list. It matches the guide, a differently cased spelling, and a path below it. It does not match `guides/skill-creation.md`.
- A rename or deletion of the guide is caught too: the gate compares with `diff-tree -r --no-renames` (`scripts/build-loop.sh:1917`), so the old path is judged.
- The gate reads the line from the default branch's commit, not the loop's branch, as constraint H1 asks.
- The other places that state answer rules are already out of a self-merge's reach: the global file (instruction file), and `skills/dev-cycle/` and `scripts/questions.sh` (gate code).
- The cycle's own in-place fixes cannot reach the guide either: `--check-fix` allows only `.md` files under `docs/`, and `README.md` (`skills/dev-cycle/SKILL.md:219-226`).

A new guide that restates or replaces these rules under another name would not be covered. Q-545 [1] did not ask for that, and a pointer to it from the global file would need review.

## Findings

#### 1. Refresh step 7 can leave a pushed branch with no draft PR

**Severity:** Low
**Location:** `workflows/branch-strategy.md:333-334`
**Boundary:** B1, B2
**Move:** 3 (check the error path)
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**

> git push -u origin dev-refresh-<YYYY-MM-DD>
> gh pr create --draft --base main --head dev-refresh-<YYYY-MM-DD>

In /away mode this push is allowed only because a draft PR goes with it. The fact-check (Claim 17a) found that the second command fails without a terminal, because it has no `--title` or `--body`. The push has already gone out by then, and the step does not say what to do. It is Low and not Medium: the push was made for a draft PR, so it was allowed when it ran; the branch holds PR heads already on the remote plus conflict resolutions; and an agent will usually add the flags and retry.

**Recommendation:** Change the second command to `gh pr create --draft --base main --head dev-refresh-<YYYY-MM-DD> --title "Integration refresh <YYYY-MM-DD>" --body "<the PRs it merges; for inspection, not for merging>"`. Add after the block: "If the draft PR can't be created, make no further push to the branch, and tell the user it is on the remote without one."

#### 2. pr-prep step 5a tells the agent to push a rebased branch without saying that this is a force-push

**Severity:** Low
**Location:** `workflows/pr-prep.md:314` (and `guides/pr-prep-quick-ref.md:65`)
**Boundary:** B1, B2
**Move:** 5 (invert the access control model)
**Confidence:** High that the text is silent; Medium that an agent would act on it
**Legibility-target:** for-author
**Evidence:**

> If you opened a draft PR in step 2, push the rebased branch to trigger CI remotely.

Step 4 (`:281`) runs `git rebase -i origin/main` on a branch that step 2 already pushed. When that rewrites commits, a plain push is refused and only a force-push works, which needs approval in every mode. An unattended session meets a refused push at a step that says to push. The global sentence covers exactly this case ("a force-push still needs approval, even after a rebase"), and the pr-prep router repeats that pushes follow Operating Modes, so this is a conflict between texts and not a hole. The line itself predates this change.

**Recommendation:** Replace it with: "If you opened a draft PR in step 2, CI needs the rebased branch on the remote. After a rebase that is a force-push, which needs the user's approval in either mode: ask, and until then rely on the local checks above." In the quick reference: "Push to trigger remote CI if draft PR exists (a force-push after a rebase: ask first)".

#### 3. "Opening a PR" in the branch strategy does not mention the draft limit

**Severity:** Low
**Location:** `workflows/branch-strategy.md:94-99`
**Boundary:** B1, B2
**Move:** 5 (invert the access control model)
**Confidence:** High that the text is silent; Medium that an agent would act on it
**Legibility-target:** for-author
**Evidence:**

> When ready for review, push the feature branch and open a PR targeting main:

In /away mode only a draft PR, and the push for it, go without asking. This section asks for a PR that is ready for review and says nothing about approval. Step 7 of the same file now does, so the silence here can read as permission. Its router skill mentions approval only for replacing a shared branch. The section predates this change; Q-544's follow-up named only step 7.

**Recommendation:** Add after the first sentence: "In /away mode open it as a draft: that is the only PR, and the only push, allowed without asking (Operating Modes). In /active mode, ask before either."

#### 4. No text says whether a session may mark its draft PR ready in /away mode

**Severity:** Informational
**Location:** `workflows/pr-prep.md:440`; `global-instructions/CLAUDE.md:103`
**Boundary:** B2
**Move:** 5 (invert the access control model)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis
**Evidence:**

> Before publishing the description (marking the draft PR ready for review, opening the PR if no draft was made, or, on the local-merge path, running the merge)

The /away list allows opening a draft PR and pushing to it "while the PR is a draft". It does not mention taking the PR out of draft, and neither did the old file. Doing so asks other people for a review and ends the permission to push. It exposes nothing new and can be undone, so this is a gap in wording only.

**Recommendation:** If step 6c is edited anyway, add: "In /away mode leave the PR a draft and tell the user it is ready." No change to the global file; what it should say is the owner's call.

## Untested bypass candidates

None for the never line. The candidates tried (other case, a path below the file, a rename) are under Question 3; the rename was traced in the code, not run.

## Endorsement Claims

- **Claim:** The never line in force on the default branch lists `guides/owner-questions.md`, and the gate's pattern matches that path.
  **Location:** `docs/dev-cycle.md:11`, `scripts/build-loop.sh:1686-1697`
  **Evidence:** executed
  **Verified:** `build-loop.sh --settings` output, and `never_res` run on eight sample paths.
  **Not verified:** a full `--check` of a real self-merge branch that edits the guide.
  **route: code-fact-check**
- **Claim:** Each approval and stop item in the old Operating Modes section has a counterpart in the new one.
  **Location:** `global-instructions/CLAUDE.md:81-119`
  **Evidence:** read-static
  **Verified:** both sections read whole and compared item by item in the table above.
  **Not verified:** how a live session behaves with the new file; it is not installed yet.
- **Claim:** The /away push sentence states the three parts of Q-544 [1]: the branch it made for a draft PR, ordinary updates while it is a draft, ask before any other push.
  **Location:** `global-instructions/CLAUDE.md:103`
  **Evidence:** read-static
  **Verified:** compared with the option's text in `docs/working/questions-archive.md` under Q-544.
  **Not verified:** whether a session treats an integration branch as "the feature branch you made"; step 7 says so, the global sentence does not.

## Primitive sweep

Primitive: `git push` and `gh pr create` in agent-facing text. The table under Question 2 lists every site found, from S2, with its guard and disposition. No code primitive is in scope.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Step 7 can leave a push with no draft PR | Low | B1, B2 | `workflows/branch-strategy.md:333-334` | High |
| 2 | Step 5a does not say its push is a force-push | Low | B1, B2 | `workflows/pr-prep.md:314` | High / Medium |
| 3 | "Opening a PR" omits the draft limit | Low | B1, B2 | `workflows/branch-strategy.md:94-99` | High / Medium |
| 4 | Marking a draft ready in /away is not addressed | Informational | B2 | `workflows/pr-prep.md:440` | Medium |

## Overall Assessment

The change tightens the push rule as the owner chose and restores review over the guide that defines an owner's answer. No findings of Medium or above within the text and code paths read; endorsement claims not marked executed are pending verification. The three Low findings are wording fixes in `workflows/`, which is on the never line, so they need the owner's review and can go in one small unit after the install. The most useful single fix is Finding 1, together with the fact-check's Claims 17a, 17c and 17d on the same step.

## Goal-Alignment Note

- Success criterion: A report saved at /workspace/.worktrees/wt-2026-12-25-post-hoc-review-slim-global/docs/reviews/security-review-2026-12-25-post-hoc-review-slim-global.md, structured per the security-reviewer skill.
- Answered: all three questions; nothing must be fixed before the next image install.
- Out of scope: the cut itself, the owner's choices in Q-543 to Q-545, and hostile authors (constraint S1). Findings 2 to 4 are about older text that the brief asked me to compare.
- Escalate: Findings 1 to 3 change `workflows/`, so they need the owner's review; whether a session may mark its draft PR ready in /away mode (Finding 4) is the owner's choice.

---

# Final pass: the report's proposed wording, at c8f8fc14

A second security run read `docs/working/research-2026-12-25-post-hoc-review-slim-global.md` against "Operating Modes" and Q-544 [1]. This is a condensed record; line numbers are those of c8f8fc14.

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | F2's step 7 text said "Close it once `dev` is promoted" with no approval step. Updating a PR needs approval in /active mode, closing one is not on the /away list, and F3 says the PR stays open until the user says | Medium | `:43` | High on the contradiction |
| 2 | F1's `--body "<the PRs it merges>"` invites PR titles into double quotes, where the shell runs a backtick or `$(…)`: a harmless test printed `#12 Fix RAN helper` | Medium | `:32` | High on the mechanism, Low on harm |
| 3 | F5 names `workflows/branch-strategy.md:434` and gives no words for it | Informational | `:62-64` | High |
| 4 | F6 names approval only for the force-push, not for an ordinary push in /active mode | Informational | `:70` | Medium |

All four are fixed in the report. The other proposals agree with the approval rules, the "Operating Modes" table holds in every row, and no approval claim in the report is false in a way that would lead a reader to act without asking.
