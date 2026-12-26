Commit: 80541c27

# Security Review — feat/slim-global-instructions, pass 3

**Scope:** `git diff main...HEAD` without `docs/reviews/`, and `git diff 6fd504cc 80541c27` most closely
**Date:** 2026-12-25
**Based on:** `docs/reviews/code-fact-check-report-2026-12-25-_feat..slim-global-instructions.md`
**Threat model:** S1, honest slips only. HEAD is 80541c27. The only uncommitted changes are four fact-check reports in `docs/reviews/`.

## Trust Boundary Map

```
B1: [away-mode session or subagent] → [/away "Without asking" list] → [git remote, visible to others]
B2: [any session]                   → [approval list, both modes]   → [destructive or irreversible action]
B3: [agent closing a question]      → [closing rule, guide, check]  → [owner's decision record]
B4: [build loop's change]           → [self-merge floor, never line] → [rules later sessions follow] (moved: question rules)
B5: [failed command]                → [Tools section's fixed rule]  → [unsandboxed run]
```

| Source | Mutability | Trust |
|---|---|---|
| S1: global instructions | deploy-time (install) | Trusted as rules. For pushing, they are the only instruction-level control: no hook in `hooks/` and no deny rule in `hooks/wiring.json:131-143` mentions a push |
| S2: `guides/`, `workflows/` | runtime-mutable (self-merge can land `guides/`, not `workflows/`) | Trusted for procedure; not independently protected as approval rules |
| S3: commits on a feature branch | runtime-mutable | Not trusted to be free of secrets or unfinished work when pushed |

The branch changes B1 on purpose and moves the question rules across B4. The wording is mostly advisory, so an ambiguous sentence is the failure to look for. In the default sandbox tier, authenticated `git push` fails for lack of credentials (`guides/cc-isolated-usage.md:719-720`). The push findings therefore apply to sessions that were given a write token, or that run on the host.

## Findings

#### 1. The planned "later updates are included" wording can read as permission to force-push

**Severity:** Medium
**Location:** `global-instructions/CLAUDE.md:103` (planned edit), with `:87` and `workflows/pr-prep.md:314`
**Boundary:** B1, B2
**Move:** Invert the access control model
**Confidence:** Medium
**Legibility-target:** for-author

The sentence at HEAD is sound: "pushing the feature branch you made for one is part of that; ask before any other push". The planned addition brings in later updates to that branch.

`pr-prep` rebases the branch after the draft PR is open. It then says: "If you opened a draft PR in step 2, push the rebased branch to trigger CI remotely." A rebased branch that is already on the remote can only be updated with a force-push. Line 87 requires approval for "force-push" in either mode.

**Concrete failure:** an away session with a write token opens a draft PR, then rebases. It reads "later updates to the same draft PR's branch" as the specific permission that beats the general rule, and runs `git push --force-with-lease`. That overwrites commits a reviewer or another session added to the branch, without the approval the owner kept.

**Recommendation:** put the limit in the same sentence. For example: "open draft PRs (this includes pushing the feature branch you made for one, and later ordinary pushes to it while the PR is a draft; a force-push still needs approval, even after a rebase; ask before any other push)". Say the same in the map's option [1].

#### 2. With the planned addition, the map's options [1] and [2] no longer differ in the way it says, and neither names the real cost of a push

**Severity:** Low
**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:12-13`
**Boundary:** B1
**Move:** Follow the secrets
**Confidence:** High on the wording, Low on the harm
**Legibility-target:** for-author

Option [2] is separated from [1] by "unfinished commits go there too". Once [1] covers later updates to a draft PR's branch, unfinished commits go to the remote under [1] as well. Opening a draft PR early is what `pr-prep` step 2 asks for.

What still differs is which branches may be pushed: only one with a draft PR, or any branch the session made. The map also never says that a push can't be fully taken back. A secret or private note committed by mistake stays exposed after the branch is deleted.

**Concrete failure:** the owner picks [1] believing unfinished work stays local, and a session pushes WIP commits to a draft PR.

I rate this Low, not Medium, because it is an inaccurate description of a choice. The rule itself grants nothing hidden.

**Recommendation:**
- **[1]:** "Only a branch with a draft PR: the first push and later ordinary updates, unfinished commits included."
- **[2]:** "Any feature branch it made, with or without a PR, so more unreviewed work leaves the machine."
- **Under all three:** "A pushed secret has to be treated as leaked, even if the branch is deleted."

#### 3. Under option [1], one workflow still tells a session to make a push that now needs asking

**Severity:** Low
**Location:** `workflows/branch-strategy.md:327-332`, against `global-instructions/CLAUDE.md:103`
**Boundary:** B1
**Move:** Invert the access control model
**Confidence:** Medium
**Legibility-target:** for-author

Step 7 says "Push the fresh branch as its **own ref**", with `git push -u origin dev-refresh-<YYYY-MM-DD>`. It names no draft PR. The new rule says to ask before any push that isn't for one. The old file listed push approval under /active only, so this conflict is new.

**Concrete failure:** an away session running the integration refresh follows the workflow's command and pushes without asking, because the command is more specific than the global rule. The push creates a new branch and overwrites nothing, so the harm is small.

**Recommendation:** no workflow edit is needed before the owner answers. Add to option [1] in the map: "The branch-strategy workflow's integration branch would then need asking too." If [1] is chosen, add "ask first, unless it is for a draft PR" at step 7.

## Judgment on the push choice

- **[1] is the right interim and recommendation.** It is narrower than the previous commit's "push the branch you are working on (never the default branch)", and it covers the default branch, remote deletions and other people's branches through "any other push". It needs the force-push limit from finding 1.
- **[2] is workable but wider.** Its cost is more unreviewed commits leaving the machine.
- **[3] is the tightest and is described correctly.** It costs a question for each draft PR.
- **The planned note that the old file asked for push approval under /active only is correct** (old lines 198-201). It makes clear that [1] is stricter than the old /away text, and the owner should see that.
- **The subagent note at map line 16 is accurate and worth keeping.** It applies to pushes under [1] and [2].

## Endorsement claims

- **Claim:** Every action the old file listed as needing approval in any mode is in the new list, now above both modes.
  **Location:** `global-instructions/CLAUDE.md:87`
  **Evidence:** read-static
  **Verified:** compared with old lines 223-225: force-push, `git reset --hard`, branch deletion with the same `git branch -d` exception, dropping tables, and any destructive or irreversible operation.
  **Not verified:** how a live session weighs line 87 against a workflow's explicit command.
  **route: code-fact-check**

- **Claim:** The /active approval items and both /away stop conditions are present.
  **Location:** `global-instructions/CLAUDE.md:91-97`, `:104`
  **Evidence:** read-static
  **Verified:** compared with old lines 198-203 and 227-229.
  **Not verified:** a subagent's behaviour when its parent is in active mode and the brief doesn't say so.
  **route: code-fact-check**

- **Claim:** The reworded closing sentence has the same condition as the full rule in the guide.
  **Location:** `global-instructions/CLAUDE.md:117`, `guides/owner-questions.md:51`
  **Evidence:** read-static
  **Verified:** both apply when the entry's closing condition names an observation, and both keep it open until someone has observed it. The previous wording banned all inference and then gave a narrower condition.
  **Not verified:** whether sessions open the guide before closing an entry.

- **Claim:** The sandbox rule is stated as holding whatever the session's tool instructions say, and covers sandbox and permission failures.
  **Location:** `global-instructions/CLAUDE.md:138`
  **Evidence:** read-static
  **Verified:** the override is limited to "this section", and the fixed rule follows it. The guide it names carries the same rule.
  **Not verified:** a session whose own instructions tell it to retry outside the sandbox.

- **Claim:** The map's account of choice 2 matches the gate's path rule: `guides/` is in none of its refused classes, and the current never line is `workflows/`.
  **Location:** `scripts/lib/dev-cycle-read.sh:1009-1019`, `docs/dev-cycle.md:11`
  **Evidence:** executed
  **Verified:** `scripts/build-loop.sh --settings` printed `never workflows/ set`; I read `truthrule` itself.
  **Not verified:** a real `--merge` with the proposed never line.

- **Claim:** The no-secrets rule for harness feedback is kept.
  **Location:** `global-instructions/CLAUDE.md:79`
  **Evidence:** read-static
  **Verified:** "No secrets in entries: the file leaves the project" matches old line 171.
  **Not verified:** whether `harness-feedback.py check` looks for secrets.

I also ran `test/agents-gemini-sync.bats`: all 6 tests pass.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The script and test changes add no exec, fetch, deserialization or path construction from outside input.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Planned push wording can read as permission to force-push after a rebase | Medium | B1, B2 | `global-instructions/CLAUDE.md:103` | Medium |
| 2 | Options [1] and [2] misdescribed once the addition lands; cost of a push not stated | Low | B1 | rule map `:12-13` | High (wording) |
| 3 | `branch-strategy` step 7 pushes without a draft PR or asking | Low | B1 | `workflows/branch-strategy.md:327-332` | Medium |

## Overall Assessment

No findings against the approval, stop, sandbox or question-closing rules as written at this commit, within the text I read; the endorsement claims marked for routing are pending execution verification. The newest fixes improve the push rule and the closing rule. The most important thing is to add the force-push limit in the same edit that adds later updates to a draft PR's branch. All three findings are wording fixes, and none points to a design problem.

## Goal-Alignment Note

- **Success criterion:** review the new global file as a whole and the newest fixes most closely, and judge the /away push sentence and its three options, with evidence, severity, failure, fix and target for each finding.
- **Answered:** yes.
- **Out of scope:** hostile branches or loops (S1); whether dropping the workflow nudges is wise; live session behaviour, which I did not test.
- **Escalate:** finding 1 to the orchestrator before the planned push edit is committed. Finding 2 should land in the map before the owner reads it, because it changes what option [1] means. The choice itself stays the owner's.
