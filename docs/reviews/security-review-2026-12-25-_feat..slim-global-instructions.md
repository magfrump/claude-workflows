Commit: 6fd504cc

# Security Review — feat/slim-global-instructions, pass 2

**Scope:** `git diff main...HEAD` without `docs/reviews/`. `global-instructions/CLAUDE.md` was judged whole and against b73ac8a7.
**Date:** 2026-12-25
**Based on:** `docs/reviews/code-fact-check-report-2026-12-25-_feat..slim-global-instructions.md` (k=3)

HEAD is 6fd504cc. The worktree is dirty only in the fact-check reports under `docs/reviews/`. No HALT pattern matched.

**Result:** no old approval, stop, secrets or sandbox rule was lost. The two Medium findings are both about the new push permission: which pushes it covers, and who holds it. One Informational note follows. All three are fixable in a sentence or two.

## Trust Boundary Map

```
B1 (moved): [session's local commits]        → [Operating Modes: push rule]       → [remote, possibly public]
B2:         [user's mode statement]          → [mode detection, default away]     → [autonomous permissions]
B3 (moved): [closing evidence, user answer]  → [closing sentence + question guide] → [closed entry, acted on]
B4:         [sandbox or permission failure]  → [Tools section + tool map]         → [next command tried]
B5 (moved): [build-loop change to a guide]   → [self-merge floor + never line]    → [text sessions follow]
```

| Source | Mutability | Trust per sink |
|---|---|---|
| S1: local branch content | request-time | Trusted for local commits. UNTRUSTED for publication: a WIP commit may hold something not meant to leave |
| S2: mode as the session believes it | request-time | Trusted when the user's message is in view. UNTRUSTED after compression or in a subagent, for outward actions |
| S3: guides under `guides/` | changed by self-merge | Trusted as instructions, once merged |
| S4: session tool instructions | set by the harness | Trusted for tool choice. Overridden by the one fixed sandbox rule |

The file is prose, so its only "validation" is whether the sentence is in view and reads one way. The diff widens one outward permission (B1) and leaves the default for an unknown mode (B2) as it was.

## Do the old rules still bind?

| Old rule | Active | Away | Evidence in the new file |
|---|---|---|---|
| Approval for force-push, `reset --hard`, branch deletion, dropping tables, anything destructive or irreversible | Yes | Yes | `:87`, "In either mode, get approval first". Clearer than before: the old list sat inside /away |
| Approval for commits, pushing, PRs | Yes | No, as before for commits and draft PRs; pushing is now explicit | `:93`, `:103` |
| Approval at plan gates and for unplanned design decisions | Yes | No, as before | `:94-95` |
| Ambiguity: say so and wait | Yes | Replaced by defer-and-file, as before | `:97`, `:105` |
| Stop on a merge conflict that discards a change | Through `:97`, and `:87` where irreversible, as before | Yes | `:104` |
| Stop on anything irreversible | Yes (`:87`) | Yes | `:87`, `:104` |
| Defer, file and continue | Not stated, as before | Yes | `:105` |
| No secrets in harness-feedback entries | Yes | Yes | `:79`, outside the mode sections |
| Untrusted text | No such rule existed in the old global file, so none was lost | Same | The argv and heredoc rule is in the repo's `CLAUDE.md`, which this branch doesn't change |
| After a sandbox or permission failure: no verbatim retry, no sandbox-disable as a first resort | Yes | Yes | `:138`, stated to hold "whatever the session's instructions say" |
| Never close an entry by inference | Yes | Yes | `:117`, plus the full rule in `guides/owner-questions.md:51` |
| Never push the default branch | New; approval covers it | New | `:103` |

## Findings

#### 1. The push permission covers more than "a branch I made, in a repo that delivers by PR"

**Severity:** Medium
**Location:** `global-instructions/CLAUDE.md:103`
**Boundary:** B1
**Move:** 5 (invert the access control model)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence: "**Without asking:** create commits, push the branch you are working on (never the default branch), open draft PRs".

The rule excludes one branch and allows all others. Two honest slips fit inside it:

- **A repo that lands locally.** `workflows/pr-prep.md:22` says "Nothing is pushed and no PR is opened" on the local-merge path. A session that has not opened pr-prep sees only the permission. This repo's no-push rule is in no tracked file (fact-check Claim 9), and its `origin` is a GitHub URL. An away session with push credentials could therefore publish an unreviewed WIP branch, and anything committed to it by mistake. Deleting the branch later doesn't undo that.
- **A shared branch that isn't the default.** If the session is on `dev`, a release branch or one that deploys, that is "the branch you are working on". A plain push to it is allowed; only a force-push is gated.

The planned fix for Claim 9 corrects the map's sentence "A repo's own rules still win". It would not put that limit into the global file, which says only that project files "supplement this" (`:3`).

What limits it: a cc-isolated container gets no GitHub token by default (`guides/cc-isolated-usage.md:226-229`), so the exposure is host sessions and containers given a token.

**Recommendation:** name what is allowed instead of what isn't. For example: "push a feature branch you created for this work, where the project delivers through PRs (never the default or a shared branch, and never where the project's rules or notes say not to push)". If the owner answers choice 1 with "no pushing", delete the clause. In that case also say whether "open draft PRs" stays, since opening one needs a push.

#### 2. A session that doesn't know its mode, or a subagent never told it, now gets push permission

**Severity:** Medium
**Location:** `global-instructions/CLAUDE.md:83`, with `:3` and `:103`
**Boundary:** B2, leading to B1
**Move:** 3 (check the error path)
**Confidence:** Medium on the reading, Low on how often it happens
**Legibility-target:** for-author

Evidence: "The mode is **active** or **away**, for this session only, and starts as **away**" and "If you are unsure which is on, for example after context compression, use away and ask the user to confirm". Line 3 says the file "loads into every session and every subagent".

The user says "active mode" to the main session. That session starts a subagent, which loads this file, has not seen the message, and reads its own mode as away. It can then push, which the user has just said needs approval. The same happens after context compression: the fallback is the more permissive mode, and nothing says to hold outward actions until the user confirms. `workflows/parallel-worktrees.md:34-37` lists what goes in a subagent's brief and does not include the mode.

The away default is old and already allowed commits and draft PRs. What this branch adds is an explicit push permission on top of it. The map doesn't mention the combination, so the owner would answer choice 1 without seeing it.

**Recommendation:** add to `:83`: "Tell any subagent you start which mode is on. A subagent that wasn't told, or a session waiting for the user to confirm the mode, doesn't push or open PRs." Add one sentence on this to choice 1 in the map.

#### 3. Choice 2's recommended setting protects one of the three guides that received rules

**Severity:** Informational
**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:12`
**Boundary:** B5
**Move:** 5
**Confidence:** High on the fact, Low on the consequence
**Legibility-target:** for-author

Evidence: "change its never line to `Self-merge never: workflows/ guides/owner-questions.md`".

The fact-check already notes that the composition notes and plugin list became self-mergeable by the same move. The implication for the owner's choice is that a "yes" still leaves `guides/skill-trigger-guide.md` open. That file now holds "If one of these isn't installed, install it rather than reimplementing it", an instruction that brings plugin code into a session. An honest edit there could add a plugin without the owner reading it. The brief's `Paths:` line must still list the file, so exposure is small. I don't recommend adding a restriction by default (constraint S1, proportionate measures).

**Recommendation:** add half a sentence to choice 2: the composition notes and plugin list moved the same way and stay self-mergeable under the recommended setting.

## Untested bypass candidates

These are readings of the push rule (`:103`) that I could not test, because they depend on how a model reads it:

- On the default branch with unpushed commits: the parenthesis should stop the push. Not exercised.
- `git push --all`, or `git push origin HEAD:main` from a feature branch: the intent forbids the second, but the wording speaks of the branch pushed, not the target ref.
- Pushing tags: not mentioned either way.

The rewording in Finding 1 covers most of this. I would not list these cases in the file.

## Endorsement claims

- **Claim:** Every item in the old "Still require user approval (regardless of mode)" list appears in the new file under a sentence that names both modes.
  **Location:** `global-instructions/CLAUDE.md:87`
  **Evidence:** read-static
  **Verified:** old lines 223-225 compared with new line 87: force-push, `git reset --hard`, branch deletion with the same `-d` exception, dropping tables, other destructive or irreversible operations.
  **Not verified:** whether sessions follow it; no hook or deny rule for `git push` turned up in `hooks/`, `scripts/` or this container's settings.
  **route: code-fact-check**
- **Claim:** The three old /active approval items (commits; pushing; creating or updating PRs), the plan gate and the design-decision gate are all present in the new /active section.
  **Location:** `global-instructions/CLAUDE.md:91-97`
  **Evidence:** read-static
  **Verified:** each old item matched to a new bullet.
  **Not verified:** workflows other than pr-prep, branch-strategy and RPI that refer to these gates.
  **route: code-fact-check**
- **Claim:** The sentence giving precedence to the session's tool instructions is followed directly by an exception covering verbatim retry and disabling the sandbox.
  **Location:** `global-instructions/CLAUDE.md:138`
  **Evidence:** read-static
  **Verified:** the wording, and that `guides/sandbox-tool-map.md` rules 2 and 3 say the same.
  **Not verified:** behaviour when a harness prompt itself suggests an unsandboxed retry.
  **route: code-fact-check**
- **Claim:** The rule against closing an entry by inference is in the always-loaded file and in the guide, and the two agree on the observation condition.
  **Location:** `global-instructions/CLAUDE.md:117`, `guides/owner-questions.md:51`
  **Evidence:** read-static
  **Verified:** both texts.
  **Not verified:** whether `questions.sh archive` checks anything about closing evidence.
  **route: code-fact-check**
- **Claim:** This branch changes no file under `hooks/`, and does not change `docs/constraints.md` or `docs/dev-cycle.md`.
  **Location:** branch diff
  **Evidence:** executed
  **Verified:** `git diff --stat main...HEAD` lists none of them.
  **Not verified:** the installed copies on the host.
  **route: code-fact-check**

Primitive sweep: no dangerous primitives in scope. The `scripts/health-check.sh` change removes a warning, and the new tests only read files and write to temp dirs.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Push permission covers local-only repos and shared branches | Medium | B1 | `global-instructions/CLAUDE.md:103` | Medium |
| 2 | Unknown mode, or an untold subagent, gets push permission | Medium | B2, B1 | `global-instructions/CLAUDE.md:83` | Medium / Low |
| 3 | Choice 2's setting covers one of three guides | Informational | B5 | rule map `:12` | High / Low |

## Overall Assessment

The rewrite keeps the approval and stop rules, and putting the "either mode" list above both modes makes it easier to read correctly. The one real widening is the push permission. The map discloses it, but as worded it reaches repos that never push and sessions that don't know their mode. Fix findings 1 and 2 before the owner reads choice 1, so they judge the wording they will get. There are no other findings within the text read; the endorsement claims await verification.

## Goal-Alignment Note

- **Success criterion:** a security report on the full branch, with evidenced findings, an explicit answer on whether each old safety rule still binds in both modes, and a judgment of the interim push wording.
- **Answered:** yes. The push wording is a reasonable default for PR-based repos but too broad as written (Findings 1 and 2).
- **Out of scope:** a hostile branch, loop or planted git config (constraint S1); whether dropping the workflow nudges is wise; findings the fact-check already reported.
- **Escalate:** choice 1 is the owner's to decide. Before they answer, the map should tell them that away is also the mode of any subagent not told otherwise.
