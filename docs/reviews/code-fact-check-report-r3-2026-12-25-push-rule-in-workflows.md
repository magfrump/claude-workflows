Commit: 06464e1f

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-25-push-rule-in-workflows (branch `docs/push-rule-in-workflows`)
**Commit:** 06464e1f
**Scope:** `git diff main...HEAD`, full branch (the other reports in `docs/reviews/` skipped, per the brief)
**Checked:** 2026-12-25
**Total claims checked:** 28
**Summary:** 25 verified, 2 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

No workflow or guide text was found wrong. The three non-Verified claims are one research-doc table cell and two statements in commit 06464e1f's message. No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

**Execution provenance (all `executed` claims).** Scripts and raw output are in `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc-r3/`. Each ran as `timeout 100 bash <script> > <log> 2>&1` and exited 0.

| Log | Script | Working directory | Time (UTC) |
|---|---|---|---|
| run1.log | run1.sh | worktree | 2026-12-26T03:05:08Z |
| run2.log | run2.sh | throwaway repo `fc-r3/repo.*`, stdin closed, fake token, host `github.invalid` | 2026-12-26T03:05:09Z |
| run3.log | run3.sh | worktree | 2026-12-26T03:05:48Z |
| run4.log | run4.sh | worktree | 2026-12-26T03:06:11Z |

"The rule" below is `global-instructions/CLAUDE.md`, "/away": "open draft PRs (this includes pushing the feature branch you made for one, and later ordinary pushes to it while the PR is a draft; a force-push still needs approval, even after a rebase; ask before any other push)". Under "/active", approval is needed before "creating commits, pushing, or creating or updating pull requests".

---

## Claim 1: "The refresh step's gh pr create now has a title and body, so it runs without a terminal, and the next refresh filters out earlier refreshes' draft PRs."

**Location:** commit 8f652e9f (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command getting past gh's non-interactive check, and the filter; does not establish that a PR is created on a real GitHub host. The message's "eight places" and "two lines" are settled override-log rows and were not re-filed.
**Legibility-target:** for-orchestrator-synthesis

See claims 21 and 22 for the runs.

**Evidence:** run1.log, run2.log, `workflows/branch-strategy.md:236-242`, `:337-342`

---

## Claim 2a: "pr-prep's push sentence now has the rule's 'while it stays one' limit, the summaries of refresh step 1 name its exception"

**Location:** commit 06464e1f (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the step heading, the "Done when" item and pr-prep step 1b; does not establish that every purpose statement names the exception. `workflows/branch-strategy.md:202` ("**all open PRs**") and `:221` ("enumerate the open PRs (step 1)") still give the general form.
**Legibility-target:** for-orchestrator-synthesis

- `workflows/pr-prep.md:28`: "only a draft PR, and ordinary pushes to it while it stays one, go without asking"
- `workflows/branch-strategy.md:232` and `:412`: "except earlier refreshes' own"
- `workflows/pr-prep.md:105`: "every open PR except earlier refreshes' own"

**Evidence:** `workflows/pr-prep.md:28`, `workflows/pr-prep.md:105`, `workflows/branch-strategy.md:232`, `workflows/branch-strategy.md:412`

---

## Claim 2b: "the filter needs a digit after dev-refresh-, so it drops only dated refresh branches"

**Location:** commit 06464e1f (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which head names the filter drops; does not establish that any repo has an undated `dev-refresh-<digit>…` branch.
**Legibility-target:** for-author

The first half is right. "Only dated" is slightly too strong, because the pattern checks one digit and not a date:

```
select(.headRefName | test("^dev-refresh-[0-9]") | not)
```
(`workflows/branch-strategy.md:238`, one line of the `--jq` argument)

On sample JSON it also dropped `dev-refresh-2` and `dev-refresh-2fa-login`. It kept `dev-refresh-docs`, `feat/dev-refresh-2026-12-01`, `feat/a` and `dev`.

The precise version is "drops only heads that start with `dev-refresh-` and a digit". The research doc (`:17`) and rubric row C4 already say it that way. The gap exists only in the commit message, and no session acts on it.

**Evidence:** `workflows/branch-strategy.md:236-239`, run1.log section [C], run4.log "edge of new filter"

---

## Claim 3: "Size: about 60 changed lines outside docs/ against main"

**Location:** commit 06464e1f (message body)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line count at 06464e1f; does not establish how the author counted.
**Legibility-target:** for-author

The repo's own count (`workflows/pr-prep.md:91`) adds both columns: "`{ n += $1 + $2 }`". For `main...HEAD` outside `docs/` it gives **85**: 51 added and 34 removed. At the previous commit it was 72. "About 60" matches neither the sum nor either column.

The conclusion a reader draws, far under the 400-line gate, still holds. The precise version is "85 changed lines". It is in a commit message, so it can be corrected in the rubric or the merge message.

**Evidence:** run1.log section [D] ("non-docs lines 85"), run3.log "numstat totals", `workflows/pr-prep.md:88-92`

---

## Claim 4: Rubric rows A1 to A5 and C1 to C4 say "Fixed", each with a description of the fix

**Location:** `docs/reviews/code-review-rubric-2026-12-25-push-rule-in-workflows.md:22-38`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each row against the text at HEAD, plus the "1192 rows" figure and the "seven Markdown files and the research doc" figure (at 8f652e9f); does not establish the "181" pre-filter hits or the composition-check judgments.
**Legibility-target:** for-orchestrator-synthesis

- A1: `workflows/pr-prep.md:28`. A2: claim 2a.
- A3, A4 and A5: research doc `:25`, `:4` and `:43`.
- C1: "so can an earlier refresh's draft PR that is still open" (`workflows/branch-strategy.md:349`).
- C2: "(leave out the draft PR if there is none)" (`:363`).
- C3: "If you rebased a branch you had already pushed, the push is a force-push" (`:96-97`).
- C4: `[0-9]` (`:238`).

**Evidence:** the lines above, run3.log "override rows" (1192)

---

## Claim 5: The last two override-log rows (A6 deferred; A3 and A4 accepted-immutable)

**Location:** `docs/reviews/override-log.md:1272-1273`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the rows say about the text, the commit and the research doc; does not re-open the decisions. The cited `workflows/branch-strategy.md:260` was right at 8f652e9f; the same command is at `:262` now.
**Legibility-target:** for-orchestrator-synthesis

`git check-ref-format --branch` accepts both `a;b` and `a$(id)b` (exit 0). The research doc names the follow-up (`:106`) and carries both corrections (`:4`, `:25`).

**Evidence:** run4.log "ref format" and "8f652e9f line 260", `docs/working/research-2026-12-25-push-rule-in-workflows.md:4`, `:25`, `:106`

---

## Claim 6: Research doc's framing and its summary of the rule ("wrong or silent in five places…", "text fixes to seven files", "Any other push needs asking first…")

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:4-10`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five-of-eight split, the file count and the rule summary; does not establish the owner's intent in Q-544 beyond the global file's text.
**Legibility-target:** for-orchestrator-synthesis

F1, F2, F3, F5 and F6 concern pushes or PRs. F4, F7 and F8 do not. `git diff --stat` lists seven files outside `docs/`. The summary matches "ask before any other push" and "In either mode, get approval first: force-push".

**Evidence:** `global-instructions/CLAUDE.md:81-103`, `docs/working/research-2026-12-25-post-hoc-review-slim-global.md` (F1 to F8), run1.log section [D]

---

## Claim 7a: Results table, every row except F5's third column, and the two "outside those findings" bullets

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:14-28`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers "Fixed" for F1 to F8 and the stated differences from the draft words; does not cover pass-1 additions the table leaves out. For example, F3's "As drafted" does not mention the later "(leave out the draft PR if there is none)" at `workflows/branch-strategy.md:363`.
**Legibility-target:** for-orchestrator-synthesis

Each draft replacement in the post-hoc report was compared with the current text. The sizes stated also hold: the global file is 13,337 bytes against 15,000, and 12 skills are left out of the guide.

**Evidence:** `workflows/branch-strategy.md:344-350`, `:372-383`, `:418`, `:435`, `:457`; `workflows/pr-prep.md:28`, `:314`; `guides/parallel-sessions.md:85`; `test/agents-gemini-sync.bats:135-136`; run1.log sections [A] and [D]

---

## Claim 7b: F5 row: "Same meaning, shorter"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:20`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "Opening a PR" sentences against the review's draft words for F5; does not question the text itself, which states the rule correctly (claim 20).
**Legibility-target:** for-author

This was true at 8f652e9f: 32 words against the draft's 34. Commit 06464e1f then added a sentence for rubric row C3:

```
(Operating Modes). In /active mode, ask before either. If you rebased a branch you had already
pushed, the push is a force-push, which needs approval in either mode.
```
(`workflows/branch-strategy.md:96-97`)

The passage is now 52 words, longer than the draft, and it covers a case the draft did not. The same commit edited the research doc but left this row.

A fitting cell would be: "Same meaning, reworded; a sentence on the force-push after a rebase was added in review (C3)".

**Evidence:** `workflows/branch-strategy.md:94-97`, `docs/working/research-2026-12-25-post-hoc-review-slim-global.md` (F5), run3.log "F5 words"

---

## Claim 8: "After the change none contradicts the rule", with the "Left as they are" list

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:30-45`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the first two listed searches re-run (the first with slight variations), plus a wider one for "open … PR", over `skills workflows guides patterns`; does not establish that "every hit line was read", nor cover text that describes a push without any of these words.
**Legibility-target:** for-orchestrator-synthesis

No hit contradicts the rule. The nearest is `workflows/pr-prep.md:440`, "opening the PR if no draft was made". `:28` governs it, since only a draft goes without asking.

The list holds:
- `workflows/branch-strategy.md:189-191` and `:120` name approval.
- `skills/pr-prep/SKILL.md:15` says "pushing, and opening a PR follow the Operating Modes approval rules".
- `skills/branch-strategy/SKILL.md:15` says "Replacing a shared branch always needs explicit user approval".
- `skills/code-review` has only `gh pr diff` and `gh pr view`.

**Evidence:** the lines above, run3.log "search 2", run4.log "gh calls in code-review", `guides/cc-isolated-usage.md:229`

---

## Claim 9: "`gh pr list` returns 30 pull requests unless told otherwise"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:60`, `:107`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers gh 2.23.0's help text; does not establish behavior against a live repo.
**Legibility-target:** for-orchestrator-synthesis

Help prints "`-L, --limit int  Maximum number of items to fetch (default 30)`".

**Evidence:** run1.log section [F]

---

## Claim 10: "Failure-pattern grep: FP-008, FP-147, FP-167", and what each is

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:58`, `:62-67`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated pattern and the three descriptions; does not establish that no other pattern is relevant.
**Legibility-target:** for-orchestrator-synthesis

The stated grep returns exactly lines 151, 290 and 310, which are those three entries.

**Evidence:** `docs/failure-patterns.md:151`, `:290`, `:310`, run3.log "failure patterns"

---

## Claim 11: The Checks table (before and after)

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:76-82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three rows, reproduced with my own stub and sample data; does not re-run the author's scripts.
**Legibility-target:** for-orchestrator-synthesis

- **Real gh 2.23.0:** the old command exits 1 with "must provide `--title` and `--body`". The new one gets past that to "error connecting to github.invalid".
- **Strict stub:** old exits 1. New exits 0, with title and body as one argument each.
- **Filter:** the old one lists `dev-refresh-2026-12-01`. The new one drops it, keeps `feat/dev-refresh-…`, and prints a title with backticks and `$(id)` unexecuted.

**Evidence:** run2.log, run1.log section [C], run4.log "old filter"

---

## Claim 12: "For the dev cycle" section

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:102-107`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rows R1 and A1 to A5 of the earlier rubric, the brief's policy, the Medium rating and the ref-name claim; does not establish that `pull/<n>/head` works on a live GitHub remote.
**Legibility-target:** for-orchestrator-synthesis

The earlier rubric's A1 to A5 read "Split: follow-up unit 1" or "2", and all are covered here. The brief says "Policy: review". The security report says "**Severity:** Medium".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:17-29`, `docs/reviews/security-review-2026-12-25-push-rule-in-workflows.md:27-30`

---

## Claim 13: "unless it is the kind row 3, 4, 8 or 12 describes"

**Location:** `global-instructions/CLAUDE.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row 12 and that nothing else in the file changed; does not re-assess rows 3, 4 and 8.
**Legibility-target:** for-orchestrator-synthesis

Row 12 (`:26`) gives "what should we work on next" as an example, which is a question.

**Evidence:** `global-instructions/CLAUDE.md:7`, `:26`, run3.log "global diff"

---

## Claim 14: "unless `~/.claude/scripts/questions.sh` is installed where the project's sessions run"

**Location:** `guides/cross-project-setup.md:7`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the path, the installer that supplies it and its use in the copied text; does not establish that every install target has it.
**Legibility-target:** for-orchestrator-synthesis

- The installer copies the directory: "`CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`" (`devcontainer-config/install.sh:146`).
- The section it refers to runs "`~/.claude/scripts/questions.sh check`" (`global-instructions/CLAUDE.md:117`).
- The file exists at that path here.

**Evidence:** `devcontainer-config/install.sh:136-146`, `global-instructions/CLAUDE.md:117`, run3.log "installer"

---

## Claim 15: "push each finished branch and open a draft PR for it, with a description"

**Location:** `guides/parallel-sessions.md:85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the /away rule; does not state the /active approval, which this guide leaves to the global file.
**Legibility-target:** for-orchestrator-synthesis

Every push it describes is for a draft PR, which is the case the rule allows.

**Evidence:** `guides/parallel-sessions.md:81-89`, `global-instructions/CLAUDE.md` "/away"

---

## Claim 16: Quick reference steps 2 and 5: "(/active: ask first)", "(/active: ask first; a force-push after a rebase: ask first in either mode)"

**Location:** `guides/pr-prep-quick-ref.md:16`, `:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both lines against the rule and against pr-prep steps 2 and 5a; does not cover a PR already marked ready, which these lines don't mention (`workflows/pr-prep.md:28` does).
**Legibility-target:** for-orchestrator-synthesis

Both lines concern a draft PR only, so they are neither looser nor stricter than the rule.

**Evidence:** `guides/pr-prep-quick-ref.md:14-17`, `:63-66`; `workflows/pr-prep.md:28`, `:137-150`, `:314`

---

## Claim 17: "This guide also covers most of the other skills; the workflow routers are in workflow-selection.md"

**Location:** `guides/skill-trigger-guide.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and where the routers are named; does not mean the guide names no router, since `divergent-design` is in both. Four absent skills (`audience-profiles`, `constraints-builder`, `dev-cycle`, `reader-testing`) are not workflow routers, and only `dev-cycle` is in workflow-selection.
**Legibility-target:** for-orchestrator-synthesis

The guide names 25 of 37 skills, so 22 of the 34 besides the three auto-triggered ones. All nine skills with a same-named workflow file appear in `guides/workflow-selection.md`.

**Evidence:** run1.log sections [A] and [B], `guides/workflow-selection.md:13-62`

---

## Claim 18: code-simplifier "sweeps a recently changed area for clarity, consistency and maintainability"; "an agent, not a skill"

**Location:** `guides/skill-trigger-guide.md:126`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the installed 1.0.0 agent file; does not establish later versions.
**Legibility-target:** for-orchestrator-synthesis

Its own file, under `agents/`, says: "Simplifies and refines code for clarity, consistency, and maintainability while preserving all functionality. Focuses on recently modified code unless instructed otherwise."

**Evidence:** `/home/node/.claude/plugins/cache/claude-plugins-official/code-simplifier/1.0.0/agents/code-simplifier.md:3`

---

## Claim 19: "The first command lists the skills left out… The second should produce no output when the guide is in sync", and the comment "workflow routers and a few others are left out"

**Location:** `guides/skill-trigger-guide.md:189`, `:207`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both commands cut from the file and run at HEAD; does not establish that each omission was "on purpose", which is intent.
**Legibility-target:** for-orchestrator-synthesis

The first printed 12 "NOT in guide:" lines: 8 routers and 4 others. The second printed nothing. Both exited 0.

**Evidence:** run1.log section [A], `fc-r3/g1.out`, `fc-r3/g2.out`

---

## Claim 20: "Opening a PR", its quick-reference row, and the stale-branch link

**Location:** `workflows/branch-strategy.md:94-97`, `:435`, `:451`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both modes and the force-push case against the rule; does not cover a rebase that changes nothing, where an ordinary push would do (`workflows/pr-prep.md:314` has the exact form, "rewrote commits you had already pushed").
**Legibility-target:** for-orchestrator-synthesis

"only a draft PR, and ordinary pushes to it while it stays one, go without asking" matches the rule's "while the PR is a draft". "In /active mode, ask before either" matches the /active list. The row says the same in short, and the anchor `#opening-a-pr` resolves to `:93`.

**Evidence:** `workflows/branch-strategy.md:93-109`, `:435`, `:451`

---

## Claim 21: "The filter leaves out the draft PRs that earlier refreshes opened (step 7): merging one would bring that whole old branch back in"

**Location:** `workflows/branch-strategy.md:241-242`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers dropping every `dev-refresh-<YYYY-MM-DD>` head that step 2 names. It does not establish that nothing else is dropped: any head starting `dev-refresh-` and a digit goes, draft or not (claim 2b).
**Legibility-target:** for-orchestrator-synthesis

On six sample PRs it dropped the dated head and `dev-refresh-2`, and kept the other four. An empty list gives no output and exit 0. The quick-reference row at `:458` points to this filter correctly. The run used `jq`, not gh's built-in engine.

**Evidence:** run1.log section [C], `workflows/branch-strategy.md:232-251`, `:458`

---

## Claim 22: Step 7's push and `gh pr create` command, and "In /away mode a session may push without asking only for a draft PR"

**Location:** `workflows/branch-strategy.md:332-342`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers argument parsing and the no-terminal check with placeholders filled; does not establish success against GitHub, or run the `git push` line.
**Legibility-target:** for-orchestrator-synthesis

With stdin closed, the stub received "title=[Integration refresh 2026-12-25: do not merge] body=[Merges #12, #15 for inspection only.]". Real gh got past the title and body check and stopped only at the network.

**Evidence:** run2.log

---

## Claim 23: "Name the PRs by number, never by title: the shell would run a backtick or `$(…)` in a title"

**Location:** `workflows/branch-strategy.md:344`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the double-quoted `--title` and `--body` strings this step uses; would not hold for single-quoted strings. Branch names in steps 3 and 5 are the settled row A6.
**Legibility-target:** for-orchestrator-synthesis

"x \`echo RAN1\` $(echo RAN2)" in double quotes printed "x RAN1 RAN2".

**Evidence:** run1.log section [E]

---

## Claim 24: "If the draft PR can't be created, the branch is on the remote without one, so tell the user, and ask before pushing to it again"

**Location:** `workflows/branch-strategy.md:344-346`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the "ask" follows from the rule and adds no approval; "tell the user" is a report, not a stop.
**Legibility-target:** for-orchestrator-synthesis

Later pushes go without asking only "while the PR is a draft". With no PR, "ask before any other push" applies. The push line runs before `gh pr create`, so the branch is already on the remote.

**Evidence:** `workflows/branch-strategy.md:337-350`, `global-instructions/CLAUDE.md` "/away"

---

## Claim 25: The refresh steps, "Done when", the sample prompt, the paragraph quoting it and the quick-reference rows agree

**Location:** `workflows/branch-strategy.md:232-387`, `:411-419`, `:457-458`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement on which PRs are taken, the draft PR and what is pushed; does not cover the general "all open PRs" purpose statements (`:197`, `:202`, `:221`), which don't name the exception.
**Legibility-target:** for-orchestrator-synthesis

- **Set:** "each PR on the recorded list" (`:257`, `:414`), "each recorded PR head" (`:457`).
- **Draft PR:** step 7 (`:333`), "opened as a draft PR, or the user approved the push without one" (`:418`), "push as new ref with a draft PR" (`:457`), and "leave out the draft PR if there is none" (`:363`).
- **Quotation:** the prompt's "nothing more is pushed" (`:374`) is quoted the same way at `:383`.
- **Closing:** "stays open until you say" (`:375`) fits "tell the user it can be closed" (`:349`).

**Evidence:** the lines above

---

## Claim 26: pr-prep's "GitHub PR" bullet, step 1b and step 5a

**Location:** `workflows/pr-prep.md:28`, `:105`, `:314`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both modes, the draft limit and the force-push case; does not say whether a session may mark its own draft ready while away, which the rule itself leaves open.
**Legibility-target:** for-orchestrator-synthesis

- `:28` matches the rule in both modes.
- `:314` says "If the rebase rewrote commits you had already pushed, that is a force-push, which needs the user's approval in either mode; until you have it, rely on the local checks above". That matches "a force-push still needs approval, even after a rebase", and the local checks are at `:300-312`. `:28` covers the /active approval for an ordinary push.
- `:105` matches step 1 of the refresh.

**Evidence:** `workflows/pr-prep.md:20-30`, `:105`, `:137-150`, `:296-341`, `:440`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 7b** (`docs/working/research-2026-12-25-push-rule-in-workflows.md:20`): "Same meaning, shorter" stopped being true when the force-push sentence was added. Reword the cell.

### Mostly Accurate
- **Claim 2b** (commit 06464e1f message): the filter drops any `dev-refresh-<digit>…` head, not only dated ones. The research doc and rubric already state it exactly.
- **Claim 3** (commit 06464e1f message): "about 60 changed lines" is 85 by pr-prep step 1a's count (51 added, 34 removed). Still far under the 400 gate.

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): every claim or finding is checked against the actual text or by execution, with verbatim evidence and `path:line`, in the format your skill file sets.
- Answered: yes, all nine listed items checked, with the commands and filter executed
- Out of scope: settled rubric row A6 and the override-log decisions; the other pass-1 reports in `docs/reviews/`; behavior against a live GitHub host
- Escalate: nothing. No text a session follows was found wrong. No tracked file was edited, and no process of mine is still running.
