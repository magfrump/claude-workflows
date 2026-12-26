Commit: 06464e1f

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-25-push-rule-in-workflows (branch `docs/push-rule-in-workflows`)
**Commit:** 06464e1f
**Scope:** `git diff main...HEAD`, full branch, confirming pass
**Checked:** 2026-12-25 (runs stamped 2026-12-26 UTC)
**Total claims checked:** 21
**Summary:** 18 verified, 1 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable

All three non-Verified items are in the research doc or a commit message. None would make a session following the workflows do something wrong.

Execution provenance: `<S>` is `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc-r1`. Every script exited 0. No process is left running, and `git status --short` is empty after the runs.

| Run | Command | Working directory | UTC | Output |
|---|---|---|---|---|
| P | `timeout 120 bash <S>/probe.sh` | throwaway `<S>/probe.GbND` | 2026-12-26T03:01:40Z | `<S>/probe.log` |
| G | `timeout 60 bash <S>/guide.sh` | worktree | 03:01:41Z | `<S>/guide.log` |
| M | `timeout 60 bash <S>/misc.sh` | worktree | 03:02:06Z | `<S>/misc.log` |
| W | `timeout 60 bash <S>/more.sh` | worktree | 03:02:30Z | `<S>/more.log` |
| L | `timeout 280 bash <S>/last.sh` | worktree | 03:02:50Z | `<S>/last.log` |

Hallucination log read. Claim 20 resembles its "test tally in a commit message" class: a specific measured value that the repo does not bear out.

---

## Claim 1: Rubric rows A1 to A5 and C1 to C4 are fixed as described

**Location:** `docs/reviews/code-review-rubric-2026-12-25-push-rule-in-workflows.md:25-44`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each row's description against the text at HEAD; does not establish the override-scan count "181 of 1192 rows" or re-open A6.
**Legibility-target:** for-orchestrator-synthesis

- **A1:** "ordinary pushes to it while it stays one" (`workflows/pr-prep.md:28`).
- **A2:** "except earlier refreshes' own" is at `workflows/branch-strategy.md:232` and `:412`, and at `workflows/pr-prep.md:105`.
- **A3 to A5:** the research doc now says "wrong or silent in five places", names the two quick-reference lines, and gives the branch-strategy router its narrower description.
- **C1:** "so can an earlier refresh's draft PR that is still open" (`branch-strategy.md:349`).
- **C2:** "(leave out the draft PR if there is none)" (`:363`).
- **C3:** "If you rebased a branch you had already pushed" (`:96-97`).
- **C4:** `test("^dev-refresh-[0-9]")` (`:238`).

**Evidence:** `workflows/branch-strategy.md:94-97`, `workflows/branch-strategy.md:232-242`, `workflows/branch-strategy.md:348-363`, `workflows/branch-strategy.md:412`, `workflows/pr-prep.md:28`, `workflows/pr-prep.md:105`

---

## Claim 2: The last two override-log rows

**Location:** `docs/reviews/override-log.md` (last two rows)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the facts the rows state; does not re-judge the settled decisions.
**Legibility-target:** for-orchestrator-synthesis

- The cited `workflows/branch-strategy.md:260` was right at 8f652e9f: `git fetch origin <headRef>`. That line is now `:262`.
- Git does accept such a name: `git check-ref-format --branch 'x;touch$(id)'` exits 0.
- The second row matches the 8f652e9f message and the corrected research doc.

**Evidence:** `workflows/branch-strategy.md:262-263`, `<S>/misc.log`, `<S>/more.log`

---

## Claim 3: Research doc's statement of the rule, "wrong or silent in five places", and "seven files"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md` (header and "What exists")
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header and the rule summary; does not cover the results table (Claims 4 and 5).
**Legibility-target:** for-author

- The summary matches the rule: "open draft PRs (this includes pushing the feature branch you made for one, and later ordinary pushes to it while the PR is a draft; … ask before any other push)" (`global-instructions/CLAUDE.md:103`).
- The five findings named (F1, F2, F3, F5, F6) are the ones about pushing or pull requests.
- The diff touches seven files outside `docs/` (paraphrased — no quote available because this is a count from `git diff --numstat`).

**Evidence:** `global-instructions/CLAUDE.md:87-103`, `docs/working/research-2026-12-25-post-hoc-review-slim-global.md`

---

## Claim 4: Results table, rows F1 to F4 and F6 to F8

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md` ("What exists" table)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers seven of the eight rows against the post-hoc review's draft words and the text at HEAD; F5 is Claim 5.
**Legibility-target:** for-author

- **F1:** the command is the same as the review's.
- **F2:** the filter and "tell the user it can be closed" are as described.
- **F3:** all four replacements are present.
- **F4:** the only word change in the global file is "3, 4 or 8" to "3, 4, 8 or 12". The file is 13,337 bytes, and the test's limit is `check_size … 15000` (`test/agents-gemini-sync.bats:136`).
- **F6:** the /active sentence sits at `workflows/pr-prep.md:28`.
- **F7:** the words match the review's draft.
- **F8:** 12 skills are left out, as stated.

**Evidence:** `<S>/misc.log`, `<S>/guide.log`, `workflows/branch-strategy.md:337-350`, `guides/cross-project-setup.md:7`

---

## Claim 5: "F5, 'Opening a PR' silent on the limit | Fixed | Same meaning, shorter"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md` ("What exists" table, F5 row)
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the comparison of the current paragraph with the review's F5 draft words; does not dispute that F5 is fixed or that the paragraph is right (Claim 13).
**Legibility-target:** for-author

The review's draft addition was: "In /away mode, open it as a draft, and push ordinary updates to it while it stays one; any other PR or push needs asking first (Operating Modes). In /active mode, ask before either."

The first commit's version was slightly shorter than that. Commit 06464e1f then added a sentence for rubric row C3, which the draft did not have:

```
If you rebased a branch you had already
pushed, the push is a force-push, which needs approval in either mode.
```
(`workflows/branch-strategy.md:96-97`)

By word count the draft is 34, the text at 8f652e9f is 32, and the text at HEAD is 52. So it is no longer shorter, and it says more than the draft.

A precise version: "Same meaning, plus a sentence that a push after a rebase is a force-push (review row C3)."

**Evidence:** `workflows/branch-strategy.md:94-97`, `docs/working/research-2026-12-25-post-hoc-review-slim-global.md` (F5), `<S>/last.log`

---

## Claim 6: "After the change none contradicts the rule", and the "Left as they are" list

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md` ("The search")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the doc's first two searches and my own wider one over the four directories; does not establish that the author read every hit, and a push instruction worded without "push", "PR" or `gh` would escape both.
**Legibility-target:** for-author

- No hit contradicts the rule.
- `skills/pr-prep/SKILL.md:15` says "Merging into `main`, pushing, and opening a PR follow the Operating Modes approval rules".
- `skills/branch-strategy/SKILL.md:15` says "Replacing a shared branch always needs explicit user approval, in any operating mode".
- The `gh` lines in `skills/code-review/SKILL.md` are `gh pr diff` and `gh pr view`, which only read.
- `guides/cc-isolated-usage.md:229` says "push from the host with `cc-push`".

**Evidence:** `skills/pr-prep/SKILL.md:15`, `skills/branch-strategy/SKILL.md:15`, `skills/code-review/SKILL.md:126`, `skills/code-review/SKILL.md:180`, `guides/parallel-sessions.md:85`, `<S>/more.log`

---

## Claim 7: "`gh pr list` returns 30 pull requests unless told otherwise"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md` ("Gotchas"; repeated in "For the dev cycle")
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the help text of gh 2.23.0; does not establish behaviour against a live server.
**Legibility-target:** for-author

The help text reads "-L, --limit int  Maximum number of items to fetch (default 30)". The doc's `[inferred from its help text]` tag is right.

**Evidence:** `<S>/probe.log`

---

## Claim 8: "Failure-pattern grep: FP-008, FP-147, FP-167" and their descriptions

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md` ("Gotchas", "Prior failures")
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated search and the three descriptions; does not establish that other search terms would find nothing relevant.
**Legibility-target:** for-author

The stated pattern returns exactly those three entries, and each description matches. The S4 citation is also right: "Put mechanical steps in tested scripts rather than prose" (`docs/constraints.md:18`).

**Evidence:** `docs/failure-patterns.md:151`, `docs/failure-patterns.md:290`, `docs/failure-patterns.md:310`, `docs/constraints.md:18`, `<S>/misc.log`

---

## Claim 9: The Checks table

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md` ("Checks")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three rows, re-run with my own stub and with real gh 2.23.0; does not establish that a pull request is created on a real server.
**Legibility-target:** for-author

- **Real gh, before:** "must provide `--title` and `--body` (or `--fill`) when not running interactively", exit 1.
- **Real gh, after:** "error connecting to github.invalid".
- **Stub:** exit 0, with the title and the body each arriving as one argument.
- **Filter:** the old command lists `dev-refresh-2026-12-20` and the new one does not. `feat/dev-refresh-2026` is kept. A title holding backticks and `$(…)` is printed, not run.

**Evidence:** `<S>/probe.log`, `<S>/last.log`

---

## Claim 10: Row 12 added to the direct-answer sentence

**Location:** `global-instructions/CLAUDE.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that row 12 exists and is a kind that arrives as a question; does not establish how sessions act on it.
**Legibility-target:** for-author

Row 12 reads: "The user asks for a maintenance or planning pass: "run the dev cycle", "what should we work on next"" (`global-instructions/CLAUDE.md:26`). The second example is a question.

**Evidence:** `global-instructions/CLAUDE.md:7`, `global-instructions/CLAUDE.md:26`

---

## Claim 11: "unless `~/.claude/scripts/questions.sh` is installed where the project's sessions run"

**Location:** `guides/cross-project-setup.md:7`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the path, the installer's payload and the copied text's use of the script; an install was not run.
**Legibility-target:** for-author

- The installer's payload includes the directory: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`).
- `devcontainer-config/link-claude-home.sh:50` lists `scripts` too.
- The copied section says "Run `~/.claude/scripts/questions.sh check` before committing an entry" (`global-instructions/CLAUDE.md:117`).
- The file is present at that path in this session.

**Evidence:** `devcontainer-config/install.sh:146`, `devcontainer-config/link-claude-home.sh:50`, `global-instructions/CLAUDE.md:117`

---

## Claim 12: The skill guide's coverage, its two check commands and the `code-simplifier` description

**Location:** `guides/skill-trigger-guide.md:5`, `guides/skill-trigger-guide.md:126`, `guides/skill-trigger-guide.md:189-207`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both commands, router coverage and the plugin's own description; "on purpose" is intent and was not checked.
**Legibility-target:** for-author

- The guide names 25 of 37 skills, so "most" holds.
- The first command lists 12: eight workflow routers, plus `audience-profiles`, `constraints-builder`, `dev-cycle` and `reader-testing`. That fits "workflow routers and a few others".
- The second command prints nothing.
- All nine router skills appear in `guides/workflow-selection.md`. `divergent-design` is also in this guide.
- The plugin says "Simplifies and refines code for clarity, consistency, and maintainability", which are the guide's three words.

**Evidence:** `<S>/guide.log`, `<S>/check.out`, `<S>/misc.log`, `guides/workflow-selection.md:125-134`

---

## Claim 13: "Opening a PR" and the "Open PR" row state the owner's rule

**Location:** `workflows/branch-strategy.md:94-97`, `workflows/branch-strategy.md:451`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both modes against the rule. Does not establish the force-push sentence for a rebase that rewrote nothing, where an ordinary push works; `workflows/pr-prep.md:314` has the exact condition ("If the rebase rewrote commits you had already pushed").
**Legibility-target:** for-author

"only a draft PR, and ordinary pushes to it while it stays one, go without asking" and "In /active mode, ask before either" match `global-instructions/CLAUDE.md:103` and `:93`. The row says the same in short form. The stale-branch triage link at `:435` resolves to this section.

**Evidence:** `workflows/branch-strategy.md:94-97`, `workflows/branch-strategy.md:435`, `workflows/branch-strategy.md:451`, `global-instructions/CLAUDE.md:87-103`

---

## Claim 14: "The filter leaves out the draft PRs that earlier refreshes opened (step 7)"

**Location:** `workflows/branch-strategy.md:237-242`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers refresh heads named as step 2 names them, run with `jq`. Does not establish that only those are dropped: any head starting `dev-refresh-` and a digit goes (see Claim 19). gh's built-in jq was not run.
**Legibility-target:** for-author

Of seven sample heads, it dropped `dev-refresh-2026-12-20`, `dev-refresh-2026-12-20-b` and `dev-refresh-2fa`. It kept `feat/a`, `dev-refresh-docs`, `feat/dev-refresh-2026` and `feat/t`.

**Evidence:** `workflows/branch-strategy.md:237-242`, `<S>/probe.log`

---

## Claim 15: Step 7's command, "the shell would run a backtick or `$(…)` in a title", and "if the draft PR can't be created … ask before pushing to it again"

**Location:** `workflows/branch-strategy.md:332-346`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a no-terminal run up to gh's network call, shell expansion inside double quotes, and the inference from the rule; does not establish creation on a real server.
**Legibility-target:** for-author

- The command gets past gh's title and body check with stdin closed (Claim 9).
- Pasting a title holding `` `touch PWNED` `` and `$(touch PWNED2)` into a double-quoted string created both files.
- With no draft PR on the branch, another push is "any other push", which the rule says to ask about (`global-instructions/CLAUDE.md:103`). This adds no new approval.

**Evidence:** `<S>/probe.log`, `global-instructions/CLAUDE.md:103`

---

## Claim 16: The refresh steps, "Done when", the sample prompt, the paragraph quoting it and the quick-reference rows agree

**Location:** `workflows/branch-strategy.md:232-418`, `workflows/branch-strategy.md:457-458`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the numbered steps and the summaries of them. Does not cover the general purpose statements, which still say "all open PRs" without the exception (`workflows/branch-strategy.md:197` and `:202`, `guides/workflow-selection.md:133`); each sends the reader to step 1, which has it.
**Legibility-target:** for-author

- **List:** step 3 ("each PR on the recorded list"), `:414` and `:457` ("each recorded PR head") agree. `:458` points at the filter.
- **Draft PR:** step 7, `:418` ("opened as a draft PR, or the user approved the push without one") and `:457` agree.
- **Prompt:** "nothing more is pushed" is at `:374` and is quoted the same at `:383`. Its draft-PR wording is covered by `:363`.

**Evidence:** `workflows/branch-strategy.md:232-264`, `workflows/branch-strategy.md:332-387`, `workflows/branch-strategy.md:412-418`, `workflows/branch-strategy.md:457-458`

---

## Claim 17: pr-prep's "GitHub PR" bullet, steps 1b and 5a, and the two quick-reference lines

**Location:** `workflows/pr-prep.md:28`, `workflows/pr-prep.md:105`, `workflows/pr-prep.md:314`, `guides/pr-prep-quick-ref.md:16`, `guides/pr-prep-quick-ref.md:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both modes against the rule. Step 5a itself gives only the force-push condition; the /active condition reaches it through `:28`.
**Legibility-target:** for-author

- `workflows/pr-prep.md:28` has both modes and the "while it stays one" limit.
- `:314` says "that is a force-push, which needs the user's approval in either mode", which matches `global-instructions/CLAUDE.md:87` and `:103`.
- The quick reference says "/active: ask first; a force-push after a rebase: ask first in either mode".
- `:105` names step 1's exception.

**Evidence:** `workflows/pr-prep.md:28`, `workflows/pr-prep.md:105`, `workflows/pr-prep.md:314`, `guides/pr-prep-quick-ref.md:16`, `guides/pr-prep-quick-ref.md:65`

---

## Claim 18: Commit 06464e1f: "pr-prep's push sentence now has the rule's 'while it stays one' limit, the summaries of refresh step 1 name its exception", and A6 deferred

**Location:** commit 06464e1f (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these statements only; the filter and size statements are Claims 19 and 20.
**Legibility-target:** for-author

The commit's diff makes both changes (locations in Claim 1). A6 has its override-log row and is named in the research doc's "For the dev cycle".

**Evidence:** `workflows/pr-prep.md:28`, `workflows/pr-prep.md:105`, `workflows/branch-strategy.md:412`, `docs/reviews/override-log.md`

---

## Claim 19: Commit 06464e1f: "the filter needs a digit after dev-refresh-, so it drops only dated refresh branches"

**Location:** commit 06464e1f (message body); `workflows/branch-strategy.md:238`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "only dated" conclusion; the "needs a digit" half is right, and the workflow's own prose makes no such "only" claim.
**Legibility-target:** for-author

The pattern is `test("^dev-refresh-[0-9]")` (`workflows/branch-strategy.md:238`). It asks for one digit, not a date, so the sample head `dev-refresh-2fa` was dropped too. Such a name is unlikely.

The precise version: "drops only branches named `dev-refresh-` and a digit, which includes every dated refresh branch". The research doc already words it that way ("a head named `dev-refresh-` and a digit"). The message can't be changed, and no text in the tree needs a fix.

**Evidence:** `workflows/branch-strategy.md:238`, `<S>/probe.log`

---

## Claim 20: Commit 06464e1f: "Size: about 60 changed lines outside docs/ against main"

**Location:** commit 06464e1f (message body)
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figure against pr-prep step 1a's own count; does not affect the size gate, which passes either way.
**Legibility-target:** for-orchestrator-synthesis

Step 1a's command (`git diff --numstat "$BASE"...HEAD` leaving out `docs/`, `runs/` and the eval output, summing added and removed lines) prints **85** at HEAD: 51 added and 34 removed. The first commit alone was 72, so "about 60" was not true before this commit either. Added lines alone are 51.

The consequence is small: the cap is 400 lines. The message can't be changed. If the merge message or a later record repeats a size, it should say 85.

**Evidence:** `workflows/pr-prep.md` (step 1a), `<S>/last.log`, `<S>/misc.log`

---

## Claim 21: Commit 8f652e9f: the `gh pr create` and refresh-filter statements, and the note on F2

**Location:** commit 8f652e9f (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these statements only; the "eight places" and "two lines beyond" statements are settled as Accepted-immutable in the override log and are not filed again.
**Legibility-target:** for-author

The command runs without a terminal, and the filter leaves out earlier refreshes' PRs (Claims 9, 14 and 15). "Tell the user it can be closed" is the current wording at `workflows/branch-strategy.md:349`. The rule has no approval for closing a PR in /away mode, so asking would have added one.

**Evidence:** `workflows/branch-strategy.md:237-242`, `workflows/branch-strategy.md:337-350`, `<S>/probe.log`

---

## Claims Requiring Attention

### Incorrect
- **Claim 20** (commit 06464e1f): the size is 85 changed lines by step 1a's count, not "about 60". Immutable, and far under the cap. Use 85 in the merge message.

### Stale
- **Claim 5** (`docs/working/research-2026-12-25-push-rule-in-workflows.md`, F5 row): "Same meaning, shorter" stopped being true when the force-push sentence was added. Reword the row.

### Mostly Accurate
- **Claim 19** (commit 06464e1f): the filter tests for a digit, not a date. Immutable; the text in the tree is already precise.

### Unverifiable
- None.

**For the orchestrator:**
- I did not edit `docs/reviews/hallucination-patterns.md`, since tracked files are off limits here. Claim 20 is a miscounted figure, not an invented symbol, so I would not add it.
- `test/agents-gemini-sync.bats` and `test/skills/workflow-routers.bats` pass at HEAD, 13 of 13 (`<S>/last.log`).

## Goal-Alignment Note
- Success criterion (restated verbatim): every claim or finding is checked against the actual text or by execution, with verbatim evidence and `path:line`, in the format your skill file sets.
- Answered: yes, all nine items in the brief are covered
- Out of scope: creating a PR on a real server, gh's built-in jq, running the installer, the rubric's override-scan count, and the other reports in `docs/reviews/`
- Escalate: nothing; the one edit worth making is the F5 row in the research doc
