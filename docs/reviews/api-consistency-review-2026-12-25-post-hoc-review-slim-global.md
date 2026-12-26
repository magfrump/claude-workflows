Commit: d1f35fb1

# API Consistency Review — post-hoc review of the shorter global instructions

**Scope:** what 16608b6f and a4c01bdb changed, and `guides/README.md` and `guides/sub-agent-briefing.md` as merge ed887f00/c9669a5f combined them with befa95ff
**Date:** 2026-12-25
**Based on:** `docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md`

**Result:** nothing here must be fixed before the next image install. No pointer to the global instructions is broken, and the never line is consistent with its reader. The one part worth fixing is step 7 of `workflows/branch-strategy.md` (F1 to F3), which matters only in repos that use GitHub PRs.

## Baseline Conventions

- Other files point at the global instructions by section heading ("Operating Modes", "Debugging defaults") or by quoted rule name ("Gloss every reference"). They call the file "CLAUDE.md" or "the global instructions".
- Rules that moved are cited by guide path, with the rule name in quotes (`skills/dev-cycle/SKILL.md:134`).
- A settings line in `docs/dev-cycle.md` is one exact line whose grammar is in the header of `scripts/build-loop.sh` (`:37-44`). Entries are separated by single spaces. A trailing `/` is optional.
- A workflow step has three parts that should agree: the step, its "Done when" item and its quick-reference row.
- A `guides/README.md` line names what the guide holds and when to use it.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `guides/owner-questions.md` in `Self-merge never:` | settings value | `workflows/`; `hooks/*.sh`, `docs/x?.md` in tests | `docs/dev-cycle.md:11`; `test/scripts/build-loop-read.bats:113` | Consistent: a file path is an allowed glob |
| "The six elements of a well-formed prompt" | guide heading | "The five elements ..." (replaced) | `guides/sub-agent-briefing.md:7` | Consistent: no file links to the old heading |
| "Room to push back" | element name | "Goal preamble", "Exact paths", "Output shape" | `guides/sub-agent-briefing.md:11-16` | Consistent, and the same in the list, the example, the checklist and the README |
| `gh pr create --draft --base main --head ...` | command | none | none — searched `gh pr (create\|close\|ready)` in `skills workflows guides patterns hooks scripts README.md` | First of its kind; it does not run as written (F2) |

## Findings

#### F1. The refresh's draft PR joins the "open PRs" set that the procedure and pr-prep take as input

**Severity:** Inconsistent
**Location:** `workflows/branch-strategy.md:327-335`, against `:229-237`, `:441`, `:14`, `:18`, and `workflows/pr-prep.md:105`, `:500`
**Move:** 3 (consumer contract)
**Confidence:** High for the listing; Medium for how often it would matter
**Legibility-target:** for-author

**Evidence:**
- Step 7: "Push the fresh branch as its **own ref** and open it as a draft PR for inspection."
- Step 1: "The open PRs — not your local branch list — are the source of truth for what's in flight." and "Record the list. This is the set you are integrating."
- `workflows/pr-prep.md:105`: "It enumerates every open PR (not your local branch list)".
- `workflows/pr-prep.md:500`: "**Consolidate remaining open PRs if 2+ are still in flight.**"
- `workflows/branch-strategy.md:18`: "Only receives squash-merged PRs that have passed review."

Until a4c01bdb, an open PR always meant a unit waiting to land on `main`. Step 7 now opens one that must not land. The fact-check (Claim 17c) showed the first effect: the next refresh merges the last one and brings back work from a closed PR. There are two more. pr-prep's "2+ open" trigger counts the refresh itself. And the file's reviewer "approves PRs in batches" (`:11`) into `main`, while nothing says that this PR is for reading only.

**Recommendation:** words to change:
- `:237`, "Record the list." becomes "Record the list, leaving out any `dev-refresh-*` PR: those are earlier refreshes, not work in flight."
- After the command block in step 7, add: "This PR is for reading only. Never merge it into `main`. Close it once `dev` is promoted, or when a later refresh replaces it."

#### F2. Step 7's `gh pr create` stops after the push has gone out

**Severity:** Inconsistent
**Location:** `workflows/branch-strategy.md:333-334`
**Move:** 4 and 9 (error and safety semantics)
**Confidence:** High (run by the fact-check, Claim 17a; not re-run here)
**Legibility-target:** for-author

**Evidence:**

```
git push -u origin dev-refresh-<YYYY-MM-DD>
gh pr create --draft --base main --head dev-refresh-<YYYY-MM-DD>
```

Without a terminal, `gh` answers "must provide `--title` and `--body` (or `--fill`) when not running interactively". That leaves a pushed branch with no draft PR, the case the sentence above it says to ask about first ("so without one, ask before this push"). An agent sees the error and can add the flags, so this is not Breaking.

**Recommendation:** `gh pr create --draft --base main --head dev-refresh-<YYYY-MM-DD> --title "Integration refresh <YYYY-MM-DD>: do not merge" --body "<the PRs it merges>"`. The title also carries F1's point to the reviewer.

#### F3. Step 7's summaries and its approval prompt still describe a push with no PR

**Severity:** Minor
**Location:** `workflows/branch-strategy.md:401`, `:440`, `:356-358`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `:401`: "The fresh branch was pushed as its own ref for inspection"
- `:440`: "verify, push as new ref"
- `:356-357`: "nothing is force-pushed; `dev-refresh-<YYYY-MM-DD>` stays up for review"
- `:358`: "**Abort — something's off** → tell me what to change; nothing is pushed."

The first two are the fact-check's Claim 17d. The prompt is a further place. It asks for approval after the branch and the draft PR are already up, but mentions neither the PR nor what each option does to it. The checklist it cites asks for "What state changes" per option (`patterns/requesting-user-input.md:39`).

**Recommendation:**
- `:401`: "was pushed as its own ref and opened as a draft PR, or the user approved the push without one".
- `:440`: "push as new ref with a draft PR".
- `:356-357`: "its draft PR stays open for review".
- `:358`: "nothing more is pushed, and the draft PR stays open until you say".

#### F4. The setup guide's condition for "Running questions document" names a path that the copied text does not use

**Severity:** Minor
**Location:** `guides/cross-project-setup.md:7`, against `:44` and `global-instructions/CLAUDE.md:117`
**Move:** 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `:7`: "Leave out its "Running questions document" part unless the project also has `scripts/questions.sh`."
- `:44`, under "What to skip": "**`scripts/`** — Health checks (`health-check.sh`), which check this repo's own layout."
- The copied text: "Run `~/.claude/scripts/questions.sh check` before committing an entry."

A reader who follows the guide skips `scripts/`, so the condition reads as always false, even where the installed script would work. This is the fact-check's Claim 12, plus the conflict inside the guide.

**Recommendation:** "unless `~/.claude/scripts/questions.sh` is installed where the project's sessions run".

#### F5. The trigger guide still says it covers all skills

**Severity:** Minor
**Location:** `guides/skill-trigger-guide.md:5`, against `global-instructions/CLAUDE.md:51` ("### Skill routing")
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Global file, changed by 16608b6f: "`guides/skill-trigger-guide.md` compares most of them and lists useful plugins."
- The guide, unchanged: "This guide is a superset covering all skills including manually invoked ones."

The global file is right. The guide names 25 of the 37 skills in backticks. The missing 12 are `audience-profiles`, `branch-strategy`, `codebase-onboarding`, `constraints-builder`, `dev-cycle`, `parallel-worktrees`, `pr-prep`, `reader-testing`, `research-plan-implement`, `spike`, `task-decomposition` and `user-testing-workflow`. 16608b6f corrected one side only.

**Recommendation:** "This guide also covers most of the other skills; the workflow routers are in `guides/workflow-selection.md`."

#### F6. pr-prep tells a session to push a rebased branch and does not mention approval

**Severity:** Informational
**Location:** `workflows/pr-prep.md:314` and `guides/pr-prep-quick-ref.md:65`, against `global-instructions/CLAUDE.md:103`
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- pr-prep: "If you opened a draft PR in step 2, push the rebased branch to trigger CI remotely."
- Global file, changed by 16608b6f: "a force-push still needs approval, even after a rebase".

Step 2 pushed the branch and step 4 rebases it, so the step 5 push is normally a force-push. The old global file also required approval for one, so this is not a new conflict; the new sentence only makes it visible. `skills/pr-prep/SKILL.md:15` does say that pushing follows Operating Modes, so a session that reads both will ask.

**Recommendation:** when pr-prep is next edited: "push the rebased branch to trigger CI remotely (a force-push, so ask first)".

#### F7. Three lines ask for approval to delete merged branches, which Operating Modes exempts

**Severity:** Informational
**Location:** `workflows/branch-strategy.md:120`, `:436`, `workflows/parallel-worktrees.md:62`
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- `workflows/parallel-worktrees.md:62`: "delete merged item branches (branch deletion needs user approval per Operating Modes)"
- Global file: "deleting branches (except `git branch -d` of an already merged branch, which git refuses for an unmerged one)"

The section exists, but it says something narrower. The old file had the same exemption, so the merge under review did not cause this. Asking too often is the safe direction. In `branch-strategy.md` the remote delete beside it does need approval.

**Recommendation:** when `workflows/parallel-worktrees.md` is next edited: "delete merged item branches with `git branch -d`".

## Question 1: pointers to the global instructions

**Unresolved: none.** Every place in the six directories that names the file, a section or a rule finds text that still says it. The seven dropped headings are named in no pointer. The hits for "How workflows compose" and "Plugin-shipped skills" are the headings' new homes in guides.

These resolve, but not word for word:

| Place | Points at | Where it is now | Verdict |
|---|---|---|---|
| `workflows/pr-prep.md:212`, `workflows/parallel-worktrees.md:37` | "autonomous commit format", with `Notes:` | "/away", "Log your decisions" | Resolves; heading gone, content the same |
| `workflows/research-plan-implement.md:404` | "the global `Fresh session for implementation` rule" | "Session Hygiene": "a fresh session for implementation that starts from the plan artifact" | Resolves; now a preference |
| `workflows/research-plan-implement.md:368` | "plan review gates under /active only" | "/active", second bullet | Resolves |
| `workflows/research-plan-implement.md:22-23`, `workflows/divergent-design.md:27`, `guides/workflow-selection.md:63`, `:117` | Debugging defaults, the 3-hypothesis hatch, the handoff doc | "Debugging defaults", items 1 to 6 | Resolves |
| `workflows/parallel-worktrees.md:2`, `:7-18`, `hooks/batch-feedback-routing-reminder.sh:10`, `:54` | rows 2, 6, 7, 11; "Batch fan-out" | the same row numbers and heading | Resolves |
| `hooks/dd-routing-reminder.sh:7` (comment) | a precedence note, "DD supersedes brainstorming" | row 3: "ahead of open-ended brainstorming" | Resolves; a paraphrase in the old file too |
| `skills/dev-cycle/SKILL.md:126-127`, `scripts/build-loop.sh:2492` | "Gloss every reference" | "Running questions document" | Resolves, word for word |
| `skills/dev-cycle/SKILL.md:124`, `:134`, `:608`, `workflows/divergent-design.md:301`, `skills/code-review/references/chat-synthesis.md:79` | entry grammar, "One judgment per entry", single paste, route names | `guides/owner-questions.md` | Resolves |
| `guides/owner-questions.md:57` | "stop-and-wait bar" in "/away" | "/away", second and third bullets | Resolves |
| `skills/dev-cycle/SKILL.md:564` | the `git branch -d` exemption | "Operating Modes" | Resolves |
| `guides/skill-trigger-guide.md:5`, `:125`, `guides/skill-creation.md:43` | "Skill routing", "Tooling discovery" | the same headings | Resolves |
| `guides/cross-project-setup.md:7`, `:38`, `:64` | four sections by name | the same headings | Resolves; one condition is wrong (F4) |
| `scripts/health-check.sh:949`, `:1199-1203` | "Shared Thoughts" and five expected headings | the same headings | Resolves |
| `workflows/branch-strategy.md:120`, `:436`, `workflows/parallel-worktrees.md:62` | approval to delete merged branches | "Operating Modes" | Resolves to narrower text, as before the cut (F7) |

**Search commands**, all run in the worktree over `skills workflows guides patterns hooks scripts`:

1. `grep -rnE "global-instructions|CLAUDE\.md|[Gg]lobal (file|instructions)|global CLAUDE"`
2. `grep -rnE "Plugin-shipped|Decision-helper|How workflows compose|How to switch modes|Acknowledgment protocol|Returning to /active|Autonomous [Cc]ommit [Ff]ormat|autonomous[- ]commit|Commit Format"`
3. `grep -rnE` for the kept headings: "Operating Modes", "[Dd]ebugging defaults", "[Tt]ooling[ -]discovery", "Skill routing", "routing table", "Batch fan-out", "Context Packing", "Session Hygiene", "Review Artifacts", "Shared Thoughts", "Harness feedback", "[Rr]unning questions", "[Cc]ommit trigger", "General Principles", "Tool Preferences", "decision[- ]tree"
4. `grep -rnE "/away|/active|away mode|active mode|draft PR|gh pr create|git push|stop-and-wait|Confidence:|force-push"` (`*.md` and `*.sh`; `branch-strategy.md` was read whole instead)
5. `grep -rnE "\brow [0-9]+|rows [0-9]"`, leaving out decision-log rows (first 80 hits read)
6. `grep -rnE` for rules' own words: "Gloss every", "One judgment per entry", "Route, don't rank", "Append, don't block", "close an entry by inference", "misrout", the four `you:` routes, "owner-questions", "one task per session", "fresh session", "first match", "until clean", "escape hatch", "3 failed", "never retry", "allowlisted", "gh pr edit", "discovery pass", "harness-feedback"
7. A sweep: every bold phrase, heading and double-quoted phrase of the old file, searched as a fixed string without regard to case (up to 5 hits each)
8. `grep -rnEi "\bglobal (rule|convention|default|guidance|commit|policy|setting)|per the global|user's instructions|always-loaded|user instructions"`

Limit: a file that restates a rule in wholly different words, without naming the file, would escape these.

## Question 2: the never line

Consistent. No finding.

- **Grammar.** The header of `scripts/build-loop.sh` allows letters, digits, `. _ - / * ?`, with no leading `/` and single spaces. `guides/owner-questions.md` fits, and the line after it is blank, as required.
- **Reader.** `scripts/build-loop.sh --settings` prints `never workflows/ guides/owner-questions.md set: line 11 of docs/dev-cycle.md on the default branch` and `policy self-merge set`. `bats test/scripts/build-loop-read.bats -f "never|settings"` gave 14 of 14 ok, including the test on this repo's own file.
- **Matching.** `never_res` turns the entry into `^guides/owner-questions\.md(/|$)` and tests the lower-cased path. That refuses `guides/owner-questions.md` in any case, and leaves `guides/README.md` and `guides/owner-questions.md.bak` alone.
- **Other descriptions.** `skills/dev-cycle/SKILL.md:192-195`, `:1220`, `:1244-1246` and `workflows/codebase-onboarding.md:453` describe the line in general and do not say what this repo lists. `docs/dev-cycle.md:44-57` and decision-log row 98 name both entries. The line matches option [1] of Q-545 word for word.
- **Open briefs.** No open brief with `Policy: self-merge` lists the guide in `Paths:`.

## Question 3: `guides/README.md`

Both merged lines agree with their guides. No finding.

- `:61` lists six elements in the guide's order. The "one worked example" and the anti-pattern catalog are both there. "Five elements" is left nowhere in the live directories.
- `:45` says "when a CLAUDE.md routing entry is needed", which is what section 3 of `guides/skill-creation.md` answers.

## Question 4: step 7 of the branch-strategy workflow

- **Against the rest of the file:** F1, F2 and F3. The mode sentence itself agrees with Operating Modes.
- **Against `workflows/pr-prep.md`:** its two pointers use the anchor `#integration-branch-refresh`, which exists. "Promotes only through the approval gate" (`:105`) is still right. The open-PR count is F1.
- **Against `patterns/requesting-user-input.md:143`:** still right. It names step 7 as "the gate that approves force-pushing the shared `dev`", and that gate did not change. The new request to push without a PR is a second, recoverable one that the pattern does not mention, and it need not.

## What Looks Good

- The table's row numbers did not move, so the hooks and workflows that cite "row 2", "row 7" or "row 11" stay right.
- 16608b6f replaced two line-number references in the owner profile with quoted text, which will not drift.
- The never line, its explanation, its test and decision-log row 98 changed together.
- `guides/skill-creation.md`, `guides/cross-project-setup.md` and `guides/README.md` now agree on when a skill needs a routing entry.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| F1 | The refresh's draft PR joins the "open PRs" input set | Inconsistent | `workflows/branch-strategy.md:327` | High / Medium |
| F2 | `gh pr create` stops after the push | Inconsistent | `workflows/branch-strategy.md:334` | High |
| F3 | Summaries and approval prompt leave out the draft PR | Minor | `workflows/branch-strategy.md:401`, `:440`, `:356` | High |
| F4 | Setup guide's condition names the wrong path | Minor | `guides/cross-project-setup.md:7` | High |
| F5 | Trigger guide says it covers all skills | Minor | `guides/skill-trigger-guide.md:5` | High |
| F6 | pr-prep's push after a rebase does not mention approval | Informational | `workflows/pr-prep.md:314` | Medium |
| F7 | Approval asked for deleting merged branches | Informational | `workflows/parallel-worktrees.md:62` | High |

## Overall Assessment

The change fits the repo's conventions. The names other files depend on still work, and the settings line does what its text says. The weak spot is step 7 of the branch-strategy workflow: one step was edited, but its input set, its summaries and its approval prompt were not. All of it can be fixed in place in one small edit. In a repo with PRs, the worst case is an integration branch that quietly carries closed work until someone reads its diff. This repo has no PRs, and no install step depends on it.

## Goal-Alignment Note

- **Success criterion:** A report saved at /workspace/.worktrees/wt-2026-12-25-post-hoc-review-slim-global/docs/reviews/api-consistency-review-2026-12-25-post-hoc-review-slim-global.md, structured per the api-consistency-reviewer skill.
- **Answered:** all four questions; no unresolved pointer, no Breaking finding, nothing that must be fixed before the next image install.
- **Out of scope:** the cut itself, the owner's choices in Q-543 to Q-545, and F6 and F7 as faults of this merge (both predate it).
- **Escalate:** F1 to F3 edit `workflows/`, which is on the never line, so the fix needs the owner's review.
