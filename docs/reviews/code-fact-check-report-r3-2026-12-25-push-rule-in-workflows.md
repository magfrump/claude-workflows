Commit: 0c69bc8a

# Code Fact-Check Report

**Repository:** `/workspace/.worktrees/wt-2026-12-25-push-rule-in-workflows` (branch `docs/push-rule-in-workflows`)
**Commit:** 0c69bc8a
**Scope:** `git diff main...HEAD`, full branch (third pass, confirming); older reports in `docs/reviews/` skipped as briefed
**Checked:** 2026-12-25
**Total claims checked:** 22
**Summary:** 20 verified, 0 mostly accurate, 2 stale, 0 incorrect, 0 unverifiable

No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and none qualifies as a new one.

**Execution provenance** (`$O` = `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc3-r3`; `WT` = the worktree above):

| Id | Command | Cwd of the commands under test | Exit | Time (-08:00) | Output |
|---|---|---|---|---|---|
| E1 | `timeout 120 bash $O/run.sh` (cuts the commands out of the workflow file at HEAD) | `$O/t.mvj4` | 0 | 2026-12-25T19:15:50 | `$O/run.log` |
| E2 | `timeout 60 bash $O/before.sh` (same, from `main`'s copy) | `$O/b.RLcU` | 0 | 19:16:31 | `$O/before.log` |
| E3 | the guide's first check command, as written | `WT` | 0 | 19:15:10 | `$O/guide-cmd1.txt` |
| E4 | the guide's second check command, as written | `WT` | 0 | 19:15:22 | `$O/guide-cmd2.txt` |

No real remote was contacted. The one run of the real `gh` used a fake token and the host `github.invalid`.

---

## Claim 1: "unless it is the kind row 3, 4, 8 or 12 describes"

**Location:** `global-instructions/CLAUDE.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that row 12 is question-shaped and that this is the file's only change; does not establish how a session routes such a question.
**Legibility-target:** for-orchestrator-synthesis

Row 12 (`:26`) reads `"run the dev cycle", "what should we work on next"`. The file is 13,337 bytes (`wc -c`).

**Evidence:** `global-instructions/CLAUDE.md:7`, `global-instructions/CLAUDE.md:26`

---

## Claim 2: "unless `~/.claude/scripts/questions.sh` is installed where the project's sessions run"

**Location:** `guides/cross-project-setup.md:7`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the installer's payload list and the use of that path by the copied text; does not establish that an install was run.
**Legibility-target:** for-orchestrator-synthesis

The installer stages `scripts`: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`). The section says ``Run `~/.claude/scripts/questions.sh check` before committing an entry`` (`global-instructions/CLAUDE.md:117`). The file exists at that path in this container.

**Evidence:** `devcontainer-config/install.sh:136-146`, `global-instructions/CLAUDE.md:117`

---

## Claim 3: "push each finished branch and open a draft PR for it, with a description"

**Location:** `guides/parallel-sessions.md:85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the /away rule; does not establish that the line states the /active approval (it is silent, and the list is addressed to the person signing off).
**Legibility-target:** for-orchestrator-synthesis

The rule allows `open draft PRs (this includes pushing the feature branch you made for one` (`global-instructions/CLAUDE.md:103`, excerpt cut, rest read).

**Evidence:** `guides/parallel-sessions.md:81-89`, `global-instructions/CLAUDE.md:103`

---

## Claim 4: "(/active: ask first)" and "(/active: ask first; a force-push after a rebase: ask first in either mode)"

**Location:** `guides/pr-prep-quick-ref.md:16`, `guides/pr-prep-quick-ref.md:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both lines against the rule and against pr-prep steps 2 and 5a; does not cover the rest of the checklist.
**Legibility-target:** for-orchestrator-synthesis

/active needs approval for `creating commits, pushing, or creating or updating pull requests` (`global-instructions/CLAUDE.md:93`). In either mode, `get approval first:** force-push` (`:87`). Both lines are tied to a draft PR, so /away needs no extra words.

**Evidence:** `global-instructions/CLAUDE.md:87-103`, `workflows/pr-prep.md:137-150`, `workflows/pr-prep.md:314`

---

## Claim 5: "This guide also covers most of the other skills; the workflow routers are in workflow-selection.md"

**Location:** `guides/skill-trigger-guide.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of skills named and the presence of all nine routers in `workflow-selection.md`; does not establish the quality of each entry.
**Legibility-target:** for-orchestrator-synthesis

There are 37 skills and E3 lists 12 as unnamed, so 25 are named: the three auto-triggered ones and 22 of the other 34. The nine skills whose `SKILL.md` contains "router" are all in `workflow-selection.md`'s tree and table (paraphrased — no quote available because the evidence is nine separate rows).

**Evidence:** E3 (`$O/guide-cmd1.txt`), `guides/workflow-selection.md:13-58`, `guides/workflow-selection.md:125-134`

---

## Claim 6: code-simplifier is "an agent, not a skill" that works for "clarity, consistency and maintainability"

**Location:** `guides/skill-trigger-guide.md:126`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the plugin's own description and its location; does not establish its results.
**Legibility-target:** for-orchestrator-synthesis

Its file is under `agents/` and says: `Simplifies and refines code for clarity, consistency, and maintainability while preserving all functionality. Focuses on recently modified code unless instructed otherwise.`

**Evidence:** `/home/node/.claude/plugins/cache/claude-plugins-official/code-simplifier/1.0.0/agents/code-simplifier.md:3`

---

## Claim 7: "The first command lists the skills left out … The second should produce no output when the guide is in sync."

**Location:** `guides/skill-trigger-guide.md:189-207`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both commands' output at 0c69bc8a; does not establish that each omission was a recorded decision ("on purpose" is intent), and the first check matches a name as a substring.
**Legibility-target:** for-orchestrator-synthesis

E3 printed 12 names: eight workflow routers, plus audience-profiles, constraints-builder, dev-cycle and reader-testing. That matches "workflow routers and a few others". E4 printed nothing.

**Evidence:** E3 (`$O/guide-cmd1.txt`), E4 (`$O/guide-cmd2.txt`)

---

## Claim 8: "Opening a PR" and the "Open PR" row state the owner's rule

**Location:** `workflows/branch-strategy.md:94-97`, `workflows/branch-strategy.md:452`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both modes, the "while it stays one" limit and the force-push; does not restate the rule's words that the first push for the draft PR is included, which the paragraph implies.
**Legibility-target:** for-orchestrator-synthesis

Text: `only a draft PR, and ordinary pushes to it while it stays one, go without asking`. Rule: `later ordinary pushes to it while the PR is a draft; a force-push still needs approval, even after a rebase; ask before any other push` (`global-instructions/CLAUDE.md:103`). It is neither looser nor stricter. "If a rebase rewrote commits you had already pushed, the push is a force-push" is correct. The stale-branch link at `:436` leads to this section.

**Evidence:** `workflows/branch-strategy.md:93-109`, `global-instructions/CLAUDE.md:87-103`

---

## Claim 9: "The filter leaves out the draft PRs that earlier refreshes opened"

**Location:** `workflows/branch-strategy.md:237-242`, `workflows/branch-strategy.md:459`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `--jq` expression on seven sample heads; does not establish that only refresh branches match (a hand-named `dev-refresh-1234-ticket` is dropped too), nor `gh`'s own jq engine or its 30-item default.
**Legibility-target:** for-orchestrator-synthesis

E1: dropped `dev-refresh-2026-12-01`, `dev-refresh-2026-12-01-b` and `dev-refresh-1234-ticket`. Kept `feat/dev-refresh-x`, `dev-refresh-docs`, `dev-refresh-2fa` and `feat/a`. A title holding a backtick command and `$(…)` was printed, not run.

**Evidence:** E1 (`$O/run.log`), `workflows/branch-strategy.md:232-242`

---

## Claim 10: Step 7's `gh pr create` runs with no terminal, and "the shell would run a backtick or `$(…)` in a title"

**Location:** `workflows/branch-strategy.md:338-344`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers gh 2.23.0's title and body check, argument passing, and shell expansion inside double quotes; does not establish creation on a real GitHub host or in a checkout with several remotes.
**Legibility-target:** for-orchestrator-synthesis

E1, stdin closed:
- Stub: exit 0, title and body arrive as one argument each.
- Real gh, old form: ``must provide `--title` and `--body` (or `--fill`) when not running interactively``.
- Real gh, new form: gets past that check to `error connecting to github.invalid`.
- A title with a backtick command and `$(…)` in double quotes ran both.

**Evidence:** E1 (`$O/run.log`), `workflows/branch-strategy.md:337-346`

---

## Claim 11: Step 7's mode sentences, including "If the draft PR can't be created … ask before pushing to it again"

**Location:** `workflows/branch-strategy.md:332-350`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers derivation from the rule in both modes, including closing the PR and deleting a branch; does not cover the older shared-`dev` text beyond consistency.
**Legibility-target:** for-orchestrator-synthesis

The rule exempts later pushes only `while the PR is a draft`, then says `ask before any other push` (`global-instructions/CLAUDE.md:103`). With no draft PR, the next push is "any other push". "Tell the user" adds no approval.

**Evidence:** `workflows/branch-strategy.md:332-356`, `global-instructions/CLAUDE.md:87-103`

---

## Claim 12: The refresh steps, "Done when", sample prompt, quoting paragraph and quick-reference rows agree

**Location:** `workflows/branch-strategy.md:232-459`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the PR list, draft-PR and push wording in each place; does not cover the paste of branch names in steps 3 and 5 (settled, rubric A6).
**Legibility-target:** for-orchestrator-synthesis

- **List:** steps 1 and 3, both "Done when" items and both rows exclude earlier refreshes or say "recorded".
- **Draft PR:** `:419` covers all three outcomes of step 7: `opened as a draft PR, or the user approved the push without one or was told the PR could not be created`.
- **Quote:** the paragraph's `nothing more is pushed` matches the Abort option.

**Evidence:** `workflows/branch-strategy.md:232-262`, `workflows/branch-strategy.md:332-388`, `workflows/branch-strategy.md:412-420`, `workflows/branch-strategy.md:458-459`

---

## Claim 13: "I run `git push --force-with-lease origin dev-refresh-<YYYY-MM-DD>:dev`, pointing `dev` at the refresh; the old `dev` tip leaves the shared ref"

**Location:** `workflows/branch-strategy.md:370-372`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command from the state the steps leave, against a local bare remote; does not establish behavior on a host with branch protection.
**Legibility-target:** for-orchestrator-synthesis

E1:
- **Clean checkout, and one with an unpushed commit on local `dev`:** both exit 0, and remote `dev` equals the refresh tip.
- **A teammate moved `dev` after step 2's fetch:** rejected with `(stale info)`, and the teammate's commit stays.

**Evidence:** E1 (`$O/run.log`), `workflows/branch-strategy.md:248-252`, `workflows/branch-strategy.md:364-381`

---

## Claim 14: pr-prep's "GitHub PR" bullet, step 1b and step 5a

**Location:** `workflows/pr-prep.md:28`, `workflows/pr-prep.md:105`, `workflows/pr-prep.md:314`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the push and PR wording in both modes and step 1b's summary of the refresh; does not cover the older steps they sit in.
**Legibility-target:** for-orchestrator-synthesis

`:28` has all of the rule's limits: `in /active mode, ask first; in /away mode, only a draft PR, and ordinary pushes to it while it stays one, go without asking`. `:314` matches "even after a rebase", and its fallback, "the local checks above", exists in the same step. `:105` says `every open PR except earlier refreshes' own`, as step 1 does.

**Evidence:** `workflows/pr-prep.md:18-30`, `workflows/pr-prep.md:105`, `workflows/pr-prep.md:296-314`, `global-instructions/CLAUDE.md:87-103`

---

## Claim 15: The research doc's results table, all rows except F3

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:16-23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rows F1, F2 and F4 to F8 against the review's draft words and the current text; row F3 is Claim 16.
**Legibility-target:** for-orchestrator-synthesis

F1's command is the review's, wrapped over lines. F2's filter needs `dev-refresh-` and four digits. F4 and F7 are word for word. F5 has the added force-push sentence. F6's /active half is at `workflows/pr-prep.md:28`. F8's "12 are" matches E3.

**Evidence:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md` (F1 to F8), E3 (`$O/guide-cmd1.txt`)

---

## Claim 16: "F3, summaries that describe a push alone | Fixed | As drafted"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:18`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "As drafted" cell only; the fix itself is correct (Claim 12).
**Legibility-target:** for-author

The review drafted this for the "Done when" item: "The fresh branch was pushed as its own ref and opened as a draft PR, or the user approved the push without one; the shared `dev` was **not** force-pushed without explicit human approval".

Commit 21db8349 (rubric C5) then added a case, so the line now reads:

```
workflows/branch-strategy.md:419
- [ ] The fresh branch was pushed as its own ref and opened as a draft PR, or the user approved the push without one or was told the PR could not be created; the shared `dev` was **not** force-pushed without explicit human approval
```

The other F3 lines are still as drafted. This is the same kind of drift as rubric A7 (row F5). It misleads no session that follows the workflow. Precise version: "As drafted, plus a case in 'Done when' for a draft PR that could not be created".

**Evidence:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:18`, `docs/working/research-2026-12-25-post-hoc-review-slim-global.md` (F3), `workflows/branch-strategy.md:419`, commit 21db8349

---

## Claim 17: The research doc's framing, file count, extra-changes list and closing section

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:4-5`, `docs/working/research-2026-12-25-push-rule-in-workflows.md:25-29`, `docs/working/research-2026-12-25-push-rule-in-workflows.md:106`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers "five places", "seven files", the three outside changes and the finding count; does not establish which search or person first found each.
**Legibility-target:** for-orchestrator-synthesis

F1, F2, F3, F5 and F6 are the five about pushing. `git diff --name-only` shows seven files outside `docs/`. The three listed changes are in the diff, and the first two match the doc's first search pattern.

**Evidence:** `workflows/branch-strategy.md:436`, `guides/parallel-sessions.md:85`, `workflows/branch-strategy.md:370-372`

---

## Claim 18: "After the change none contradicts the rule", and the "Left as they are" list

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:41-46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers my own re-run of the first two searches over `skills workflows guides patterns`; does not establish that the author read every hit, or that text using none of the search words agrees. The approval stated in the `dev` reset section is for its push; its `git branch -D dev` line has no note of its own.
**Legibility-target:** for-orchestrator-synthesis

No hit contradicts the rule (paraphrased — no quote available because the claim is about absence). `skills/pr-prep/SKILL.md:15` says pushing and opening a PR `follow the Operating Modes approval rules`. The branch-strategy router says `Replacing a shared branch always needs explicit user approval`. code-review's calls are `gh pr diff` and `gh pr view`.

**Evidence:** `workflows/branch-strategy.md:119-121`, `workflows/branch-strategy.md:186-191`, `skills/code-review/SKILL.md:126`, `skills/code-review/SKILL.md:180`, `guides/cc-isolated-usage.md:229`

---

## Claim 19: The `gh pr list` default and "Failure-pattern grep: FP-008, FP-147, FP-167"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:59-68`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers gh 2.23.0's local help text and the stated pattern over `docs/failure-patterns.md`; does not cover other gh versions.
**Legibility-target:** for-orchestrator-synthesis

Help text: `-L, --limit int  Maximum number of items to fetch (default 30)`. The doc's search returns exactly those three entries.

**Evidence:** `docs/failure-patterns.md:151`, `docs/failure-patterns.md:290`, `docs/failure-patterns.md:310`

---

## Claim 20: "The two commands were cut out of the workflow file and run in a throwaway repository"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:77`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count in the lead-in only; the table's results are Claim 21.
**Legibility-target:** for-author

The table below it now covers three commands: `gh pr create` (`:81-82`), the `gh pr list` filter (`:83`) and ``"Promote now" push, from the refresh branch to a local bare remote`` (`:84`). Commit 21db8349 added the third row and left the sentence alone. It misleads no session that follows the workflow. Precise version: "The three commands were…".

**Evidence:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:77-84`, commit 21db8349

---

## Claim 21: The Checks table's before and after results

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:81-84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every "After" cell and every "Before" cell except the strict stub's exit 1, whose stub I do not have.
**Legibility-target:** for-orchestrator-synthesis

After: see Claims 9, 10 and 13. Before (E2): the old filter listed `dev-refresh-2026-12-01`. The old promote command, run from the refresh branch, printed `Everything up-to-date` in a clean checkout. With an unpushed commit on local `dev`, it published that commit. The old `gh pr create` failed as quoted (E1).

**Evidence:** E1 (`$O/run.log`), E2 (`$O/before.log`)

---

## Claim 22: The commit messages, the rubric and the last two override-log rows

**Location:** commits 8f652e9f, 06464e1f, 21db8349, 0c69bc8a; `docs/reviews/code-review-rubric-2026-12-25-push-rule-in-workflows.md`; `docs/reviews/override-log.md:1273-1274`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each factual statement not already settled in rows A3, A4 and A9, and whether each "Fixed" row matches the current text; does not cover the rubric's convergence and composition notes about earlier passes.
**Legibility-target:** for-orchestrator-synthesis

- **21db8349:** pr-prep step 1a's count, run in `WT` at about 19:15:50 (exit 0, output `06464e1f 85`, `21db8349 90`, `HEAD 90`; shown inline, not saved to a file), matches "90 … (85 at 06464e1f". The promote command predates the branch (080ee9ee), so "older text" holds.
- **0c69bc8a:** changes only row C4, as it says.
- **Rubric:** A1, A2, A5, A7, A8, A10 and C1 to C7 match the text. A6 is deferred with its override row at `:1272`. "1192 rows" is the log's 1195 dated rows less this branch's three.
- **Override rows:** both describe the two commits correctly.

**Evidence:** `workflows/pr-prep.md:88-91`, `docs/reviews/override-log.md:1272-1274`, E1 (`$O/run.log`), E2 (`$O/before.log`)

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 16** (`docs/working/research-2026-12-25-push-rule-in-workflows.md:18`): row F3 says "As drafted", but pass 2's fix for C5 added a case to the "Done when" line. Say so in the row.
- **Claim 20** (`docs/working/research-2026-12-25-push-rule-in-workflows.md:77`): "The two commands" should be three, since the "Promote now" row was added.

### Mostly Accurate
None.

### Unverifiable
None.

Both stale claims are one-phrase drifts in the branch's own research doc. No workflow, guide or global-instructions text needs a change.

## Goal-Alignment Note
- Success criterion (restated verbatim): every claim or finding is checked against the actual text or by execution, with verbatim evidence and `path:line`, in the format your skill file sets.
- Answered: yes. All ten listed items were checked, and the commands in items 2, 3, 5 and 10 were executed
- Out of scope: the owner's rule itself, the settled rows A6 and A9, and the older reports in `docs/reviews/`
- Escalate: nothing
