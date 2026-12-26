Commit: 0c69bc8a

# Code Fact-Check Report

**Commit:** 0c69bc8a
**Repository:** /workspace/.worktrees/wt-2026-12-25-push-rule-in-workflows (branch `docs/push-rule-in-workflows`)
**Scope:** full branch, `git diff main...HEAD`; the other reports in `docs/reviews/` skipped, as the brief says
**Checked:** 2026-12-25 (container clock: 2026-12-26 03:12 UTC)
**Total claims checked:** 24
**Summary:** 21 verified, 1 mostly accurate, 2 stale, 0 incorrect, 0 unverifiable

Nothing in the workflows, guides or global instructions was found wrong. The three open items are wording in this unit's own records: two in the research doc, one in a commit message. No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

**Execution provenance (all `executed` claims).**
- E1: `timeout 110 bash probe.sh`. cwd `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc3-r1/`, exit 0, 2026-12-26 03:12:41Z, stdin closed. Output: `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc3-r1/probe.out`. The script cuts the commands out of the workflow file.
- E2: the guide's two check loops, cut out of the guide as `c1.sh` and `c2.sh`. cwd the worktree, 03:12:10Z. Output: `c1.out` (12 lines) and `c2.out` (empty), same directory. I piped both through `tee`, so their own exit codes were not captured; the verdict rests on the output.
- E3: read-only one-liners (the size count, `gh --version`, `gh pr list --help`, `git check-ref-format`), run in the worktree. Results are quoted in the claims; no output file was kept.

---

## Claim 1: "unless it is the kind row 3, 4, 8 or 12 describes"

**Location:** `global-instructions/CLAUDE.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that row 12 exists and has a question as its example, that this is the file's only change, and its size; does not establish how a session behaves.
**Legibility-target:** for-orchestrator-synthesis

Row 12 (`:26`) reads `"run the dev cycle", "what should we work on next"`. The file is 13,337 bytes; the test limit is 15000 (`test/agents-gemini-sync.bats:136`).

**Evidence:** `global-instructions/CLAUDE.md:7`, `global-instructions/CLAUDE.md:26`, `test/agents-gemini-sync.bats:135-136`

---

## Claim 2: "Leave out its "Running questions document" part unless `~/.claude/scripts/questions.sh` is installed where the project's sessions run."

**Location:** `guides/cross-project-setup.md:7`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the installed path and that the copied section uses it; does not establish an install run (none was made).
**Legibility-target:** for-orchestrator-synthesis

- The installer stages the directory: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`).
- The section says ``Run `~/.claude/scripts/questions.sh check` before committing an entry`` (`global-instructions/CLAUDE.md:117`).

**Evidence:** `devcontainer-config/install.sh:136-146`, `global-instructions/CLAUDE.md:113-117`

---

## Claim 3: "push each finished branch and open a draft PR for it, with a description"

**Location:** `guides/parallel-sessions.md:85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the /away half of the rule (a push made for a draft PR); does not state the /active half, which the line leaves to the global rule.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `guides/parallel-sessions.md:81-89`, `global-instructions/CLAUDE.md:103`

---

## Claim 4: "(/active: ask first)" and "(/active: ask first; a force-push after a rebase: ask first in either mode)"

**Location:** `guides/pr-prep-quick-ref.md:16`, `guides/pr-prep-quick-ref.md:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both lines against the rule and against pr-prep steps 2 and 5a; does not restate the "only while a draft" limit, which is in pr-prep's path sentence.
**Legibility-target:** for-orchestrator-synthesis

The rule lists "creating commits, pushing, or creating or updating pull requests" under /active (`global-instructions/CLAUDE.md:93`) and "force-push" under either mode (`:87`).

**Evidence:** `global-instructions/CLAUDE.md:87-103`, `workflows/pr-prep.md:28`, `workflows/pr-prep.md:314`

---

## Claim 5: "This guide also covers most of the other skills; the workflow routers are in workflow-selection.md"

**Location:** `guides/skill-trigger-guide.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and where the left-out routers are listed; does not establish that each guide entry describes its skill correctly.
**Legibility-target:** for-orchestrator-synthesis

There are 37 skills and 12 are not named (E2), so 25 are, three of them the auto-triggered ones. All eight left-out workflow routers, and `dev-cycle`, appear in `guides/workflow-selection.md`.

**Evidence:** `guides/workflow-selection.md:57`, `guides/workflow-selection.md:125-134`, `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc3-r1/c1.out`

---

## Claim 6: "It sweeps a recently changed area for clarity, consistency and maintainability"

**Location:** `guides/skill-trigger-guide.md:126`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the installed plugin's own description (version 1.0.0); does not establish what it does when run.
**Legibility-target:** for-orchestrator-synthesis

Its file: "Simplifies and refines code for clarity, consistency, and maintainability while preserving all functionality. Focuses on recently modified code". It sits in the plugin's `agents/` directory, so "an agent, not a skill" holds too.

**Evidence:** `/home/node/.claude/plugins/cache/claude-plugins-official/code-simplifier/1.0.0/agents/code-simplifier.md:3`

---

## Claim 7: "workflow routers and a few others are left out on purpose" / "The second should produce no output when the guide is in sync."

**Location:** `guides/skill-trigger-guide.md:189`, `guides/skill-trigger-guide.md:207`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both commands' output on this commit; the first uses an unanchored `grep -q`, so a skill whose name is part of other text would count as named.
**Legibility-target:** for-orchestrator-synthesis

The first prints 12 lines: the eight workflow routers, `dev-cycle`, `audience-profiles`, `constraints-builder` and `reader-testing`. The second prints nothing.

**Evidence:** `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc3-r1/c1.out`, `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc3-r1/c2.out`

---

## Claim 8: "only a draft PR, and ordinary pushes to it while it stays one, go without asking … In /active mode, ask before either. If a rebase rewrote commits you had already pushed, the push is a force-push, which needs approval in either mode."

**Location:** `workflows/branch-strategy.md:94-97`, `workflows/branch-strategy.md:452`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both modes, and the quick-reference row, against the rule; the stale-branch "Action" item (`:436`) links here and so inherits it.
**Legibility-target:** for-orchestrator-synthesis

The rule: "open draft PRs (this includes pushing the feature branch you made for one, and later ordinary pushes to it while the PR is a draft; a force-push still needs approval, even after a rebase; ask before any other push)" (`global-instructions/CLAUDE.md:103`). The text is neither looser nor stricter.

**Evidence:** `global-instructions/CLAUDE.md:87-103`

---

## Claim 9: "The filter leaves out the draft PRs that earlier refreshes opened (step 7)"

**Location:** `workflows/branch-strategy.md:241-242`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the filter on seven sample heads through `jq`; it matches the head's name only, so any other head that starts `dev-refresh-` plus four digits and a dash is dropped too, draft or not. Not run through gh's own jq engine.
**Legibility-target:** for-orchestrator-synthesis

- Dropped: `dev-refresh-2026-12-18` and `dev-refresh-2026-12-18b`.
- Kept: `feat/a`, `feat/dev-refresh-x`, `dev-refresh-docs`, `dev-refresh-2fa` and `dev-refresh-2026`.
- A title holding backticks and `$(…)` was printed, not run.

**Evidence:** `workflows/branch-strategy.md:237-238`, `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc3-r1/probe.out`

---

## Claim 10: Step 7's `gh pr create` runs with no terminal; "the shell would run a backtick or `$(…)` in a title"

**Location:** `workflows/branch-strategy.md:339-344`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers argument handling and gh 2.23.0's title and body check; does not establish that a PR is created on a real host. The shell-expansion half rests on standard double-quote rules, not on a run.
**Legibility-target:** for-orchestrator-synthesis

- Stub: exit 0, with title and body arriving as one argument each.
- Real gh, old command: ``must provide `--title` and `--body` (or `--fill`) when not running interactively``, exit 1.
- Real gh, new command: gets past that check, then `error connecting to github.invalid`.

**Evidence:** `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc3-r1/probe.out`

---

## Claim 11: "If the draft PR can't be created, the branch is on the remote without one, so tell the user, and ask before pushing to it again."

**Location:** `workflows/branch-strategy.md:344-350` (with `:333-335`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each "ask" and approval in step 7 follows from the rule; does not establish gh's behaviour on failures other than the one run in Claim 10.
**Legibility-target:** for-orchestrator-synthesis

With no draft PR, a further push is "any other push", which the rule says to ask about (`global-instructions/CLAUDE.md:103`). "Deleting a branch still needs approval" matches `:87`; that line exempts `git branch -d` of a merged branch, which an unmerged refresh branch is not.

**Evidence:** `global-instructions/CLAUDE.md:87`, `global-instructions/CLAUDE.md:103`

---

## Claim 12: "I run `git push --force-with-lease origin dev-refresh-<YYYY-MM-DD>:dev`, pointing `dev` at the refresh; the old `dev` tip leaves the shared ref."

**Location:** `workflows/branch-strategy.md:370-372`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a normal clone in the state steps 2, 3 and 7 leave, with local `dev` level with or ahead of the remote; does not cover a single-branch clone or a protected `dev`.
**Legibility-target:** for-orchestrator-synthesis

The remote `dev` became the refresh branch's tip in both cases (`+ a089bfe...a674349 dev-refresh-2026-12-25 -> dev (forced update)`). When a teammate had pushed `dev` after the fetch, git refused with `(stale info)`.

**Evidence:** `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc3-r1/probe.out`

---

## Claim 13: The refresh steps, "Done when", the sample prompt, the paragraph quoting it and the quick-reference rows agree

**Location:** `workflows/branch-strategy.md:232-242`, `:257`, `:332-388`, `:413-420`, `:458-459`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listed passages; the section's introduction (`:197-225`) and `workflows/pr-prep.md:500` still say "all open PRs" or "the canonical open-PR set" without the exception, as general descriptions that point at the steps.
**Legibility-target:** for-orchestrator-synthesis

- The quoted "nothing more is pushed" (`:384`) matches `:375`.
- "Done when" (`:419`) covers all three outcomes of step 7.
- Row `:459` names the exclusion and points at step 1's filter.

**Evidence:** `workflows/branch-strategy.md:232-242`, `workflows/branch-strategy.md:332-388`, `workflows/branch-strategy.md:412-420`, `workflows/branch-strategy.md:458-459`

---

## Claim 14: "in /active mode, ask first; in /away mode, only a draft PR, and ordinary pushes to it while it stays one, go without asking", and step 5a's force-push sentence

**Location:** `workflows/pr-prep.md:28`, `workflows/pr-prep.md:314`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both sentences against the rule; step 5a does not repeat the /active half, which `:28` states for the whole path.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `global-instructions/CLAUDE.md:87-103`, `workflows/pr-prep.md:28`, `workflows/pr-prep.md:314`

---

## Claim 15: "It enumerates every open PR except earlier refreshes' own"

**Location:** `workflows/pr-prep.md:105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with refresh step 1; does not cover gh's default limit of 30, which the research doc records as older and out of scope.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `workflows/branch-strategy.md:232-242`

---

## Claim 16a: Results table, all rows but F3

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:14-26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rows F1, F2 and F4 to F8 against the text and the post-hoc review's draft words; does not cover F3 (Claim 16b).
**Legibility-target:** for-orchestrator-synthesis

- F1's command is identical to the review's.
- F2's "a year" matches `[0-9]{4}-`.
- F6's sentence is at `workflows/pr-prep.md:28`.
- F8's "12 are" matches E2.

The three "outside the findings" bullets are accurate as well.

**Evidence:** `docs/working/research-2026-12-25-post-hoc-review-slim-global.md` (F1 to F8), `workflows/branch-strategy.md:237-342`

---

## Claim 16b: "F3, summaries that describe a push alone | Fixed | As drafted"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md` (results table, F3 row)
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the F3 row against the text as it stands; the fix itself is present and correct.
**Legibility-target:** for-author

The review's draft for the "Done when" item was: "or the user approved the push without one; the shared `dev` was **not** force-pushed". The text now reads:

```
or the user approved the push without one or was told the PR could not be created; the shared `dev` was **not** force-pushed
```
(`workflows/branch-strategy.md:419`, cut from one long line, read in full)

Commit 21db8349 added that clause (rubric C5). Pass 1 also added "(leave out the draft PR if there is none)" at `:363` (rubric C2). The other F3 words are as drafted. This is the same kind of drift as rubric row A7, on the next row.

Precise version: "As drafted, plus a case for a draft PR that could not be created, and a note to leave the draft PR out of the prompt if there is none".

**Evidence:** `workflows/branch-strategy.md:362-363`, `workflows/branch-strategy.md:419`, `docs/working/research-2026-12-25-post-hoc-review-slim-global.md` (F3)

---

## Claim 17: "After the change none contradicts the rule", with the "left as they are" list

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md` ("The search")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the first two listed `rg` commands, re-run with their hits read, and each "left as they are" item; does not establish that the author read every hit line, or wording those patterns miss.
**Legibility-target:** for-orchestrator-synthesis

I found no contradiction. Both routers say what the doc says: "Merging into `main`, pushing, and opening a PR follow the Operating Modes approval rules" (`skills/pr-prep/SKILL.md:15`), and "Replacing a shared branch always needs explicit user approval, in any operating mode" (branch-strategy router, "When to use"). The code-review skill's calls are `gh pr diff` and `gh pr view`, which only read. The search output was read in the session and not kept as an evidence file.

**Evidence:** `skills/pr-prep/SKILL.md:15`, `skills/code-review/SKILL.md:126`, `skills/code-review/SKILL.md:180`, `workflows/branch-strategy.md:188-191`, `workflows/branch-strategy.md:454`

---

## Claim 18: "`gh pr list` returns 30 pull requests unless told otherwise", "Failure-pattern grep: FP-008, FP-147, FP-167", and "Git allows `;` and `$(…)` in a branch name"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md` (Gotchas, Prior failures, For the dev cycle)
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers gh 2.23.0's help text, the listed grep and `git check-ref-format`; does not establish the suggested `pull/<n>/head` fetch, which was not run.
**Legibility-target:** for-orchestrator-synthesis

- Help text: `-L, --limit int  Maximum number of items to fetch (default 30)`.
- The grep hits exactly lines 151, 290 and 310 of `docs/failure-patterns.md`, which are those three entries.
- `git check-ref-format 'refs/heads/a;$(id)'` exits 0.

**Evidence:** `docs/failure-patterns.md:151`, `docs/failure-patterns.md:290`, `docs/failure-patterns.md:310`

---

## Claim 19a: The Checks table's four rows

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md` ("Checks")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every "After" cell, and the "Before" cells of the real-gh and "Promote now" rows, reproduced independently; the stub and filter "Before" cells were not re-run.
**Legibility-target:** for-orchestrator-synthesis

The old "Promote now" command printed `Everything up-to-date`. With local `dev` ahead, it published that commit (`a089bfe..2107e67  dev -> dev`).

**Evidence:** `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc3-r1/probe.out`

---

## Claim 19b: "The two commands were cut out of the workflow file and run in a throwaway repository"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md` ("Checks", lead sentence)
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count only; does not question that the commands were run.
**Legibility-target:** for-author

The table now covers three commands: `gh pr create`, the `gh pr list` filter and the "Promote now" push. Commit 21db8349 added the third row and left the lead sentence as it was. Precise version: "The three commands".

**Evidence:** `docs/working/research-2026-12-25-push-rule-in-workflows.md` ("Checks"), commit 21db8349

---

## Claim 20: The rubric's rows, status line and scan count

**Location:** `docs/reviews/code-review-rubric-2026-12-25-push-rule-in-workflows.md:1-90`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers A1 to A5, A7, A8, A10 and C1 to C7 against the text as it stands, and the 1192-row total; A6 and A9 are settled. Does not establish the "181" pre-filter count or the critics' own ratings.
**Legibility-target:** for-orchestrator-synthesis

Each "Fixed" is present in the text. C4 reads correctly after 0c69bc8a: the filter keeps `dev-refresh-docs`, and C6 names the final form. `main`'s override log has 1192 dated rows.

**Evidence:** `workflows/branch-strategy.md:94-97`, `:238`, `:348-349`, `:362-363`, `:370-376`, `:419`, `workflows/pr-prep.md:28`, `workflows/pr-prep.md:105`

---

## Claim 21: The last two override-log rows

**Location:** `docs/reviews/override-log.md` (last two rows)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers their factual content; the decisions they record are settled and not reopened.
**Legibility-target:** for-orchestrator-synthesis

Step 1a's count gives 85 at 06464e1f. Commit 21db8349 does give that figure, as the row says ("the next commit gives the right count").

**Evidence:** `docs/reviews/override-log.md` (last two rows), commit 21db8349

---

## Claim 22a: "The sample prompt's "Promote now" command pushed the session's local dev … It now names the refresh branch." / "Size: 90 code lines against main (85 at 06464e1f, not "about 60")"

**Location:** commit 21db8349 (message)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the command's before and after behaviour and both counts (step 1a's command gives 90 and 85).
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc3-r1/probe.out`, `workflows/pr-prep.md:91`

---

## Claim 22b: "The other changes tighten wording and this unit's own records."

**Location:** commit 21db8349 (message)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the commit's other workflow edits; the subject line does list C5 to C7, so a reader can find them in the rubric.
**Legibility-target:** for-author

One of those other changes alters a command, not only wording: the filter went from `test("^dev-refresh-[0-9]")` to `test("^dev-refresh-[0-9]{4}-")` (`workflows/branch-strategy.md:238`), so `dev-refresh-2fa` is now kept. Another added a "Done when" case (`:419`). The message is immutable and the effect is negligible. Precise version: "The other changes narrow the refresh filter to a year, add a 'Done when' case, and tighten wording and records."

**Evidence:** `workflows/branch-strategy.md:238`, `workflows/branch-strategy.md:419`, commit 21db8349

---

## Claim 23: The remaining commit messages

**Location:** commits 8f652e9f, 06464e1f and 0c69bc8a (messages)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what is not already recorded as settled (rubric A3, A4 and A9); 0c69bc8a changes only row C4, as its subject says.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** commits 8f652e9f, 06464e1f and 0c69bc8a

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 16b** (`docs/working/research-2026-12-25-push-rule-in-workflows.md`, F3 row): "As drafted" no longer holds; passes 1 and 2 added two clauses to that text.
- **Claim 19b** (`docs/working/research-2026-12-25-push-rule-in-workflows.md`, "Checks"): "The two commands" is now three.

### Mostly Accurate
- **Claim 22b** (commit 21db8349's message): "tighten wording" leaves out the narrowed filter and the new "Done when" case. Immutable.

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): "every claim or finding is checked against the actual text or by execution, with verbatim evidence and `path:line`, in the format your skill file sets."
- Answered: yes; all ten items in the brief were checked, with the commands run in a throwaway repo
- Out of scope: the rule itself; rows A6 and A9 and the override-log decisions; the other `docs/reviews/` reports; whether a real GitHub host accepts the PR
- Escalate: nothing
