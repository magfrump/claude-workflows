Commit: 8f652e9f

# Code Fact-Check Report

**Commit:** 8f652e9f
**Replication:** k=1 (loop pass, decision 031)
**Repository:** claude-workflows, worktree `/workspace/.worktrees/wt-2026-12-25-push-rule-in-workflows`
**Scope:** full branch, `git diff main...HEAD` (8 files, 1 commit), plus the text and code those files refer to
**Checked:** 2026-12-25
**Total claims checked:** 24
**Summary:** 19 verified, 5 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

The hallucination log was read; no claim matches a logged pattern, and nothing here belongs in it.

**Execution provenance.** Each executed claim cites one of these runs.
- **E1:** `bash /tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc-p1/run.sh`, started from `/workspace/.worktrees`, exit 0, 2026-12-26T02:54:11Z. Output: `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc-p1/run.log`. It cuts the commands out of the committed files and runs them in a throwaway repo with stdin closed. It uses a stub `gh`, then gh 2.23.0 with a fake token against the unresolvable host `github.invalid`.
- **E2:** inline read-only greps and `gh pr list --help`, run from the worktree, exit 0, 2026-12-26T02:54:58Z. Output: `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc-p1/evidence.log`.

The rule everything is checked against is `global-instructions/CLAUDE.md:103`: "open draft PRs (this includes pushing the feature branch you made for one, and later ordinary pushes to it while the PR is a draft; a force-push still needs approval, even after a rebase; ask before any other push)". `:93` adds, for /active, approval before "creating commits, pushing, or creating or updating pull requests".

---

## Claim 1: "found eight places (F1 to F8) where the text around the rule is wrong or silent"

**Location:** commit 8f652e9f message; same claim at `docs/working/research-2026-12-25-push-rule-in-workflows.md:4`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what F1 to F8 are about in the cited review; does not establish that the review found every such place.
**Legibility-target:** for-author

The review does list eight findings, but only five (F1, F2, F3, F5, F6) concern pushing or pull requests. Its headings for the other three are:
- "F4. Low: the direct-answer rule leaves out row 12"
- "F7. Low: the setup guide names the wrong script path"
- "F8. Low: two descriptions in the skill guide are loose (older)"

The research doc also gives a consequence for all eight: "so a session that follows the step breaks the rule or leaves a branch pushed with no pull request". That cannot follow from F4, F7 or F8. Precise version: five places about the push rule, and three unrelated wording fixes from the same review. The brief uses the same loose wording, so it was inherited.

**Evidence:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md` (F1 to F8 headings), `docs/working/research-2026-12-25-push-rule-in-workflows.md:4`

---

## Claim 2: "The refresh step's gh pr create now has a title and body, so it runs without a terminal, and the next refresh filters out earlier refreshes' draft PRs"

**Location:** commit 8f652e9f message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers passing the non-interactive title/body check and the filter's output on sample data; does not establish that GitHub creates the PR.
**Legibility-target:** for-orchestrator-synthesis

E1, real gh: the old command exits 1 with "must provide `--title` and `--body` (or `--fill`) when not running interactively". The new one gets past that to "error connecting to github.invalid". The filter drops `dev-refresh-2026-12-01`.

**Evidence:** `workflows/branch-strategy.md:235-236`, `workflows/branch-strategy.md:337-339`, E1 `run.log`

---

## Claim 3: "Two lines beyond F1 to F8 changed (stale-branch triage, parallel-sessions)"

**Location:** commit 8f652e9f message; same claim at `docs/working/research-2026-12-25-push-rule-in-workflows.md:25`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which changed lines the review's F1 to F8 name; does not judge whether the extra edits were needed.
**Legibility-target:** for-author

Both named lines did change. Two more changed lines are also outside what F1 to F8 name:
- `guides/pr-prep-quick-ref.md:16`: "Push branch and open draft PR to start CI and give async visibility (/active: ask first)". F6 names only line 65 of that file.
- `workflows/branch-strategy.md:455`, the "List open PRs to integrate" row: "leaving out `dev-refresh-*` heads (refresh step 1 has the filter)". F2 names old lines 237, 252, 397 and 440, not this row.

Both follow naturally from F6 and F2, so the count holds only if they are treated as part of those fixes. Neither record says so.

**Evidence:** `guides/pr-prep-quick-ref.md:16`, `workflows/branch-strategy.md:455`, `docs/working/research-2026-12-25-post-hoc-review-slim-global.md` (F2, F6)

---

## Claim 4: Research doc's summary of the rule ("Any other push needs asking first. A force-push needs approval in either mode…")

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:10`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both modes' push and PR clauses; does not address actions the rule never names, such as marking a draft ready or closing a PR.
**Legibility-target:** for-orchestrator-synthesis

It matches `global-instructions/CLAUDE.md:87`, `:93` and `:103`, including the "while it stays a draft" limit.

**Evidence:** `global-instructions/CLAUDE.md:87-103`

---

## Claim 5: Results table (F1 to F8 "Fixed") and "text fixes to seven files"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:5`, `:16-23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each row against the diff and the review's draft words; does not establish the opinion that asking to close the PR would add an approval. The rule never mentions closing, and /active does gate "updating pull requests".
**Legibility-target:** for-orchestrator-synthesis

- Seven files changed besides the research doc.
- F1's command, F3, F4 and F7 match the draft words.
- F2 is now a filter. F6's /active half is at `workflows/pr-prep.md:28`.
- The global file is 13,337 bytes; `test/agents-gemini-sync.bats:136` allows 15000.
- "since 12 are" matches the check's 12 output lines (E1).

**Evidence:** `git diff main...HEAD`, `test/agents-gemini-sync.bats:136`, E1 `run.log`

---

## Claim 6: "After the change none contradicts the rule"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:40`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers all three listed searches, rerun over `skills/ workflows/ guides/ patterns/`; does not establish the process claim that every hit line was read by the author, nor that every passage repeats the limit.
**Legibility-target:** for-orchestrator-synthesis

I found no text that tells a session to do something the rule forbids. Two places are silent rather than contradictory:
- `guides/parallel-sessions.md:85`, "push each finished branch and open a draft PR for it", has no /active note.
- `workflows/branch-strategy.md:150`, "Once a PR is merged, delete the feature branch locally and remotely", has no approval note. The commands for it do, at `:122` and `:450`.

The statements about `cc-push` and about the read-only `gh` calls in `skills/code-review/SKILL.md:126` and `:180` also hold.

**Evidence:** `guides/parallel-sessions.md:85`, `workflows/branch-strategy.md:122`, `:150`, `:450`, E2 `evidence.log`

---

## Claim 7: "`skills/pr-prep/SKILL.md` and `skills/branch-strategy/SKILL.md`: both already point at the approval rules"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:43`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the full text of both router files; does not affect whether either contradicts the rule (neither does).
**Legibility-target:** for-author

True of pr-prep, `skills/pr-prep/SKILL.md:15`: "Merging into `main`, pushing, and opening a PR follow the Operating Modes approval rules in the global instructions."

The branch-strategy router states only one approval, `skills/branch-strategy/SKILL.md:15`: "Replacing a shared branch always needs explicit user approval, in any operating mode." It says nothing about ordinary pushes or PRs and does not point at the Operating Modes section. Precise version: the pr-prep router points at the rules; the branch-strategy router states the shared-branch approval and hands off to the workflow.

**Evidence:** `skills/pr-prep/SKILL.md:15`, `skills/branch-strategy/SKILL.md:15`

---

## Claim 8: "`gh pr list` returns 30 pull requests unless told otherwise"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:60`, `:106`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the documented default in gh 2.23.0; does not establish other versions or live behavior.
**Legibility-target:** for-orchestrator-synthesis

E2: "-L, --limit int         Maximum number of items to fetch (default 30)". Step 1 passes no `--limit`, so the doc's caveat about larger repos is right.

**Evidence:** `workflows/branch-strategy.md:235-236`, E2 `evidence.log`

---

## Claim 9: "Failure-pattern grep: FP-008, FP-147, FP-167" and their descriptions

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md` (Gotchas, Prior failures)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated pattern's hits; does not establish that no differently worded entry is relevant.
**Legibility-target:** for-automated-gate

E2 returns exactly those three entries, at lines 151, 290 and 310, and their symptom fields match the doc's descriptions.

**Evidence:** `docs/failure-patterns.md:151`, `:290`, `:310`, E2 `evidence.log`

---

## Claim 10: Checks table (before/after results for `gh pr create` and the filter)

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md` (Checks table, ending `:82`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all rows by independent rerun, except the "before, strict stub: exit 1" cell, which describes the author's own stub (not available to me); real gh gives the same exit 1.
**Legibility-target:** for-orchestrator-synthesis

E1 reproduces the real-gh messages. The stub receives `[Integration refresh 2026-12-25: do not merge]` and `[Merges #12, #13 for inspection only.]` as one argument each. The filter keeps `feat/dev-refresh-x`, and a title with backticks and `$(…)` is printed without running.

**Evidence:** E1 `run.log`

---

## Claim 11: "unless it is the kind row 3, 4, 8 or 12 describes"

**Location:** `global-instructions/CLAUDE.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that row 12 exists and can be phrased as a question, and that this is the file's only change; does not establish how sessions behave.
**Legibility-target:** for-orchestrator-synthesis

Row 12 (`:26`) gives the example "what should we work on next".

**Evidence:** `global-instructions/CLAUDE.md:7`, `:26`

---

## Claim 12: "unless `~/.claude/scripts/questions.sh` is installed where the project's sessions run"

**Location:** `guides/cross-project-setup.md:7`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the installed path and its use in the copied text; does not cover that text's other dependency, `guides/owner-questions.md`, which the guide's "copy `guides/`" line handles.
**Legibility-target:** for-orchestrator-synthesis

The installer stages it: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`. The file is present in this session's install. The section uses that path: "Run `~/.claude/scripts/questions.sh check` before committing an entry."

**Evidence:** `devcontainer-config/install.sh:146`, `global-instructions/CLAUDE.md:117`

---

## Claim 13: pr-prep quick reference, steps 2 and 5

**Location:** `guides/pr-prep-quick-ref.md:16`, `:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the rule and with pr-prep steps 2 and 5a; the checklist does not itself state the /away limit for non-draft PRs.
**Legibility-target:** for-orchestrator-synthesis

"/active: ask first; a force-push after a rebase: ask first in either mode" matches the rule and `workflows/pr-prep.md:314`. Step 2 is limited to a draft PR.

**Evidence:** `guides/pr-prep-quick-ref.md:16`, `:65`, `workflows/pr-prep.md:141`, `:314`

---

## Claim 14: "This guide also covers most of the other skills; the workflow routers are in workflow-selection.md"

**Location:** `guides/skill-trigger-guide.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the location of the routers; `divergent-design`, also a router, is named in both guides.
**Legibility-target:** for-orchestrator-synthesis

There are 37 skills and 12 are not named here, so 22 of the 34 beyond the three auto-triggered ones are covered. All nine files marked "(router)" (E2) appear in the Workflow Reference table.

**Evidence:** `guides/workflow-selection.md:123-134`, E1 `run.log`, E2 `evidence.log`

---

## Claim 15: code-simplifier "sweeps a recently changed area for clarity, consistency and maintainability"

**Location:** `guides/skill-trigger-guide.md:126`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the agent's self-description in installed version 1.0.0; does not establish its results.
**Legibility-target:** for-orchestrator-synthesis

Its own file says: "Simplifies and refines code for clarity, consistency, and maintainability while preserving all functionality. Focuses on recently modified code unless instructed otherwise." It sits in the plugin's `agents/` directory, so "an agent, not a skill" also holds.

**Evidence:** `/home/node/.claude/plugins/cache/claude-plugins-official/code-simplifier/1.0.0/agents/code-simplifier.md:3`

---

## Claim 16: "The first command lists the skills left out… The second should produce no output when the guide is in sync"

**Location:** `guides/skill-trigger-guide.md:189`, `:207`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both commands' output at this commit; does not establish that the omissions are "on purpose" (I found no record of that), and the first command matches substrings, so a new skill whose name occurs inside other text would not be listed.
**Legibility-target:** for-orchestrator-synthesis

E1: the first prints 12 names, 8 routers plus `audience-profiles`, `constraints-builder`, `dev-cycle` and `reader-testing`. That fits "workflow routers and a few others". The second prints nothing.

**Evidence:** `guides/skill-trigger-guide.md:188-207`, E1 `run.log`

---

## Claim 17: "only a draft PR, and ordinary pushes to it while it stays one, go without asking… In /active mode, ask before either"

**Location:** `workflows/branch-strategy.md:94-96`, `:448`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both modes in the section and its quick-reference row; force-push is covered only by the word "ordinary".
**Legibility-target:** for-orchestrator-synthesis

It is neither looser nor stricter than `global-instructions/CLAUDE.md:93` and `:103`. The row is shorter but consistent. The new link from stale-branch triage (`:432`) resolves to this section.

**Evidence:** `workflows/branch-strategy.md:93-108`, `:432`, `:448`

---

## Claim 18: "The filter leaves out the draft PRs that earlier refreshes opened (step 7)"

**Location:** `workflows/branch-strategy.md:239-240`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that those PRs are left out; does NOT establish that only those are: the filter tests the branch-name prefix alone, not draft status or date.
**Legibility-target:** for-orchestrator-synthesis

E1: `dev-refresh-2026-12-01` is dropped; `feat/dev-refresh-x` and `dev-refreshing` are kept. An ordinary non-draft PR from a branch named `dev-refresh-docs` is also dropped, silently. The workflow's `feat/` convention makes that unlikely, and the quick-reference row states the prefix exactly ("leaving out `dev-refresh-*` heads").

**Evidence:** `workflows/branch-strategy.md:236`, `:455`, E1 `run.log`

---

## Claim 19: "All open PRs were enumerated from `gh pr list`"

**Location:** `workflows/branch-strategy.md:409`; also `:231` and `workflows/pr-prep.md:105`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers summaries of step 1 against its new command; the 30-PR default (Claim 8) is a separate, older gap.
**Legibility-target:** for-author

Step 1's command now leaves some open PRs out on purpose, but three summaries still say all:
- `workflows/branch-strategy.md:231`: "**1. Enumerate all open PRs.**"
- `workflows/branch-strategy.md:409`: "All open PRs were enumerated from `gh pr list` (not from the local branch list)"
- `workflows/pr-prep.md:105`: "It enumerates every open PR (not your local branch list)" (excerpt; the paragraph was read in full)

The precise version is "all open PRs except earlier `dev-refresh-*` ones". The harm is small, since `:239` explains the exception next to the command, and step 3 and `:411` now say "each PR on the recorded list". A session checking `:409` literally against a repo with an old refresh PR would find it unmet.

**Evidence:** `workflows/branch-strategy.md:231-240`, `:409-411`, `workflows/pr-prep.md:105`, E1 `run.log`

---

## Claim 20: Step 7 command, and "the shell would run a backtick or `$(…)` in a title"

**Location:** `workflows/branch-strategy.md:337-342`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command with its placeholders filled in, and text placed inside its double quotes; does not establish a successful create on GitHub.
**Legibility-target:** for-orchestrator-synthesis

The command needs no terminal (Claim 2). In E1, a double-quoted string holding `` `touch BT` `` and `$(touch DP)` created both files, so the warning is true for the quoting the step uses.

**Evidence:** `workflows/branch-strategy.md:335-344`, E1 `run.log`

---

## Claim 21: "If the draft PR can't be created… tell the user, and ask before pushing to it again"

**Location:** `workflows/branch-strategy.md:342-344`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether asking follows from the rule; retrying `gh pr create` is neither forbidden nor mentioned.
**Legibility-target:** for-orchestrator-synthesis

The rule allows later pushes only "while the PR is a draft" and says "ask before any other push". With no PR, a further push is one of those others, so no new approval is added.

**Evidence:** `global-instructions/CLAUDE.md:103`, `workflows/branch-strategy.md:330-344`

---

## Claim 22: Step 7, the sample prompt, the paragraph quoting it, "Done when" and the refresh rows agree

**Location:** `workflows/branch-strategy.md:330-384`, `:411`, `:415`, `:454-455`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the draft-PR and recorded-list wording across these passages; the "all open PRs" wording is Claim 19, and the sample prompt assumes a draft PR exists, so it needs adapting when the user approved a push without one (`:415` allows that).
**Legibility-target:** for-orchestrator-synthesis

The prompt's "nothing more is pushed" (`:371`) is quoted with the same words at `:380`. `:415` reads "opened as a draft PR, or the user approved the push without one", matching `:332-333`. `:454` ends "push as new ref with a draft PR". No test, skill or guide still quotes the old words.

**Evidence:** `workflows/branch-strategy.md:330-384`, `:411-415`, `:454-455`

---

## Claim 23: "in /away mode, only a draft PR and ordinary pushes to it go without asking"

**Location:** `workflows/pr-prep.md:28`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers this sentence against the rule; the /active half ("ask first") is exact, and whether a session may mark its own draft ready is not addressed by the rule.
**Legibility-target:** for-author

The rule has a time limit that this sentence omits: "later ordinary pushes to it **while the PR is a draft**" (`global-instructions/CLAUDE.md:103`, emphasis mine). The parallel sentence in `workflows/branch-strategy.md:95` keeps it: "ordinary pushes to it while it stays one".

It matters more here because this workflow later ends the draft state. `workflows/pr-prep.md:440` says "marking the draft PR ready for review" (excerpt; paragraph read). A push made after that needs asking in /away mode, and "ordinary pushes to it" can be read as still allowing it. The sentence does defer to the Operating Modes, which state the limit, so a session that checks them is not misled. Precise version: "ordinary pushes to it while it stays a draft".

**Evidence:** `workflows/pr-prep.md:28`, `:440`, `global-instructions/CLAUDE.md:103`, `workflows/branch-strategy.md:95`

---

## Claim 24: "If the rebase rewrote commits you had already pushed, that is a force-push, which needs the user's approval in either mode; until you have it, rely on the local checks above"

**Location:** `workflows/pr-prep.md:314`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 5a and the step 4 rebase before it; the /active approval for an ordinary push is stated only at `:28`.
**Legibility-target:** for-orchestrator-synthesis

It matches "a force-push still needs approval, even after a rebase". The "local checks above" exist: step 5a's block of local test commands comes directly before this line.

**Evidence:** `workflows/pr-prep.md:298-314`, `global-instructions/CLAUDE.md:87`, `:103`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 23** (`workflows/pr-prep.md:28`): add "while it stays a draft"; without it the sentence can be read as looser than the rule once step 6c marks the PR ready.
- **Claim 19** (`workflows/branch-strategy.md:409`, `:231`, `workflows/pr-prep.md:105`): summaries say all open PRs, but step 1 now leaves out `dev-refresh-*` ones.
- **Claim 3** (commit message, `docs/working/research-2026-12-25-push-rule-in-workflows.md:25`): two further changed lines, `guides/pr-prep-quick-ref.md:16` and `workflows/branch-strategy.md:455`, are not named by F1 to F8 either.
- **Claim 1** (commit message, `docs/working/research-2026-12-25-push-rule-in-workflows.md:4`): only five of the eight findings concern the push rule; F4, F7 and F8 do not.
- **Claim 7** (`docs/working/research-2026-12-25-push-rule-in-workflows.md:43`): the branch-strategy router states only the shared-branch approval, not the general approval rules.

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): every claim or finding is checked against the actual text or by execution, with verbatim evidence and `path:line`, in the format your skill file sets.
- Answered: yes, with the author's reading process ("Every hit line was read") and the "on purpose" omissions named as not established
- Out of scope: the rule itself; a real PR creation on GitHub; the older 30-PR default, which the research doc already records
- Escalate: nothing. Claim 23 is the one mismatch in session-facing text that bears on the rule itself. The brief's status line is still "open"; its criterion 9 assigns that change to the merge.
