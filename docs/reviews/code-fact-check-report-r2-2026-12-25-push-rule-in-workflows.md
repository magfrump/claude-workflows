Commit: 0c69bc8a

# Code Fact-Check Report

**Commit:** 0c69bc8a
**Repository:** claude-workflows, worktree `/workspace/.worktrees/wt-2026-12-25-push-rule-in-workflows` (branch `docs/push-rule-in-workflows`)
**Scope:** full branch, `git diff main...HEAD`; other reports in `docs/reviews/` skipped as instructed
**Checked:** 2026-12-25 (execution clock: 2026-12-26 03:12-03:13 UTC)
**Total claims checked:** 18
**Summary:** 16 verified, 0 mostly accurate, 2 stale, 0 incorrect, 0 unverifiable

Both stale claims are one-phrase bookkeeping errors in the research doc. No workflow or guide text was found false or in conflict with the owner's rule.

**Provenance for every `executed` claim.** Scratch is `S` = `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc3-r2`. The cwd for each command was the worktree. The scripts `cd` into fresh temp dirs under `S`, and all remotes were local bare repos.
- **E1:** `timeout 60 bash S/guide-check.sh S > S/guide.out`; 2026-12-26 03:12:16Z; guide block exit 0. Output: `S/guide.out`.
- **E2:** `timeout 100 bash S/push-check.sh S $PWD/workflows/branch-strategy.md > S/push.out`; 03:12:18Z; script exit 0. Per-command exits are in `S/push.out`.
- **E3:** `timeout 60 bash S/old-case.sh S`; 03:13:17Z; push exit 0. The output was not captured to a file; the key lines are quoted in Claim 15, and the resulting repo is in `S/oc.tpsS`.

No hallucination-log pattern matched.

---

## Claim 1: `cross-project-setup.md`: "unless `~/.claude/scripts/questions.sh` is installed where the project's sessions run"

**Location:** `guides/cross-project-setup.md:7`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the install path and its use by the copied section; does not establish that the section's other references (such as `guides/owner-questions.md`) resolve in a target project.

- The installer links the directory: `ENTRIES=(skills workflows guides patterns hooks scripts CLAUDE.md)` (`devcontainer-config/link-claude-home.sh:50`).
- The payload stages it: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh`, below the Q-025 comment at `:137-141`).
- The copied section says "Run `~/.claude/scripts/questions.sh check` before committing an entry" (`global-instructions/CLAUDE.md`, "Running questions document").

**Evidence:** `devcontainer-config/link-claude-home.sh:43-50`, `devcontainer-config/install.sh:137-141`

---

## Claim 2: Global instructions: "the kind row 3, 4, 8 or 12 describes"; `parallel-sessions.md`: "push each finished branch and open a draft PR for it"

**Location:** `global-instructions/CLAUDE.md:7`, `guides/parallel-sessions.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers row 12 holding a question-shaped trigger, and the handoff line fitting /away mode; does not establish that the handoff line, by itself, reminds a session of the /active approval.

- Row 12's trigger is `"run the dev cycle", "what should we work on next"` (`global-instructions/CLAUDE.md:26`).
- The handoff line now pairs each push with a draft PR, which `:103` allows.

**Evidence:** `global-instructions/CLAUDE.md:7,26,103`

---

## Claim 3: `pr-prep.md` and `pr-prep-quick-ref.md` state the owner's rule

**Location:** `workflows/pr-prep.md:28,105,314`; `guides/pr-prep-quick-ref.md:16,65`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers both modes, the "while it stays one" limit, force-push after a rebase, and step 1b's summary of the refresh; does not establish what the rule says about marking a draft ready, on which it is silent.

- **Rule:** "a force-push still needs approval, even after a rebase; ask before any other push" (`global-instructions/CLAUDE.md:103`); /active: "creating commits, pushing, or creating or updating pull requests" (`:93`).
- **`:28`:** "in /active mode, ask first; in /away mode, only a draft PR, and ordinary pushes to it while it stays one, go without asking".
- **`:314`:** "If the rebase rewrote commits you had already pushed, that is a force-push, which needs the user's approval in either mode".
- **Quick ref `:65`:** "/active: ask first; a force-push after a rebase: ask first in either mode".
- None of these is looser or stricter than the rule.

**Evidence:** `global-instructions/CLAUDE.md:87,93,103`

---

## Claim 4: `skill-trigger-guide.md`: coverage, router location and its two check commands

**Location:** `guides/skill-trigger-guide.md:5,189,207`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers current output and where routers are listed; does not establish that each omission was deliberate, and "workflow routers … are left out" has one exception, `divergent-design`, which the guide does name (`:32`, `:105`).

- E1: the first command lists 12 of 37 skills, so the guide names 25, which is "most". The second command prints nothing.
- Of the 12, eight are workflow routers, and all eight are in `guides/workflow-selection.md:123-134`. The other four are `audience-profiles`, `constraints-builder`, `dev-cycle` and `reader-testing`.

**Evidence:** `S/guide.out`, `guides/workflow-selection.md:123-134`

---

## Claim 5: `code-simplifier` "sweeps a recently changed area for clarity, consistency and maintainability"

**Location:** `guides/skill-trigger-guide.md:126`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the description and that it is an agent; does not establish how well it performs.

Its own file says "Simplifies and refines code for clarity, consistency, and maintainability while preserving all functionality. Focuses on recently modified code" (`…/plugins/cache/claude-plugins-official/code-simplifier/1.0.0/agents/code-simplifier.md:3`).

**Evidence:** that file, `:3`

---

## Claim 6: `branch-strategy.md` "Opening a PR", the "Open PR" row and the stale-branch link

**Location:** `workflows/branch-strategy.md:94-97,436,452`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers agreement with the rule in both modes and that the link target exists; does not establish anything about the older delete-branch steps.

- "only a draft PR, and ordinary pushes to it while it stays one, go without asking … In /active mode, ask before either. If a rebase rewrote commits you had already pushed, the push is a force-push, which needs approval in either mode" (`:95-97`). This matches `global-instructions/CLAUDE.md:87,93,103`.
- The row at `:452` says the same in short form.

**Evidence:** `workflows/branch-strategy.md:93-109,436,452`

---

## Claim 7: Refresh step 1's filter "leaves out the draft PRs that earlier refreshes opened"

**Location:** `workflows/branch-strategy.md:237-242`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers heads named as step 2 names them; the filter matches on name only, so it does not check draft state or author, and a hand-named `dev-refresh-2026-roadmap` would also be dropped (tested).

E2 ran the filter as extracted from the file on seven sample PRs:
- **Dropped:** `dev-refresh-2026-12-18` and the contrived `dev-refresh-2026-roadmap`.
- **Kept:** `feat/a`, `feat/dev-refresh-x`, `dev-refresh-docs`, `dev-refresh-2fa` and `feat/dev-refresh-2026-12-18`.
- A title containing backticks and `$(id)` was printed, not run.

**Evidence:** `S/push.out`, `workflows/branch-strategy.md:238,251`

---

## Claim 8: Step 7's `gh pr create` runs with no terminal, and "the shell would run a backtick or `$(…)` in a title"

**Location:** `workflows/branch-strategy.md:339-344`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers getting past gh 2.23.0's title and body check with stdin closed, argument splitting, and double-quote substitution; does not establish creation on a real GitHub remote.

- **New form:** "error connecting to github.invalid", so it got past the check. The stub received title and body as one argument each and exited 0.
- **Old form:** "must provide `--title` and `--body` (or `--fill`) when not running interactively".
- **Substitution:** a double-quoted string holding a backtick command and `$(…)` ran both ("x RAN1 RAN2").

**Evidence:** `S/push.out`

---

## Claim 9: "If the draft PR can't be created … ask before pushing to it again", and step 7's other rule statements

**Location:** `workflows/branch-strategy.md:332-335,344-350`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers derivation from the rule; does not establish who closes the PR, which the text leaves to the user.

- The rule frees later pushes only "while the PR is a draft" and says "ask before any other push" (`global-instructions/CLAUDE.md:103`). With no PR, the next push is an "other push".
- "Tell the user it can be closed" adds no approval.
- "Deleting a branch still needs approval" matches `:87`. The rule's exception for `git branch -d` of a merged branch is not mentioned.

**Evidence:** `global-instructions/CLAUDE.md:87,103`

---

## Claim 10: Refresh steps, "Done when", sample prompt, its explanation and the quick-reference rows agree

**Location:** `workflows/branch-strategy.md:232-242,257-259,332-388,413-420,458-459`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers mutual consistency of these passages; the section's introduction (`:202`, `:221`) still says "all open PRs" as a general description, without the exception.

- **Exception for earlier refreshes:** it appears in step 1 (`:232`), "Done when" (`:413`) and the row at `:459`. "Recorded list" is used in step 3, `:415` and `:458`.
- **"Done when" (`:419`):** it covers all three outcomes in step 7: draft PR opened, push approved without one, and PR could not be created.
- **Quoted clause:** "nothing more is pushed" (`:384`) matches the Abort option (`:375`).

**Evidence:** lines above

---

## Claim 11: "Promote now" → "`git push --force-with-lease origin dev-refresh-<YYYY-MM-DD>:dev`, pointing `dev` at the refresh; the old `dev` tip leaves the shared ref"

**Location:** `workflows/branch-strategy.md:370-372`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the state steps 2-7 leave, including an unpushed local `dev` commit, a moved remote `dev` and no remote `dev`; does not establish behaviour under server-side branch protection.

E2, command extracted from the file:
- **Normal state, and with an unpushed commit on local `dev`:** "(forced update)", exit 0. Remote `dev` equals the refresh tip in both.
- **A teammate moved remote `dev` after the fetch:** "[rejected] … (stale info)", exit 1. Their work is kept.
- **No remote `dev`:** it is created, exit 0.

**Evidence:** `S/push.out`

---

## Claim 12: Results table, F3 row: "As drafted"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:18`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the F3 row only; does not dispute that F3 is fixed.

The column records where the result "differs from the review's draft words, and why". The review's F3 draft for the "Done when" item was:

> "The fresh branch was pushed as its own ref and opened as a draft PR, or the user approved the push without one; the shared `dev` was **not** force-pushed without explicit human approval" (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md`, F3, `:401` bullet)

The file now says:

> "… or the user approved the push without one **or was told the PR could not be created**; the shared `dev` …" (`workflows/branch-strategy.md:419`, emphasis added)

Commit 21db8349 added that clause for rubric C5 and did not update this row. The prompt lead-in "(leave out the draft PR if there is none)" (`:362-363`, rubric C2) is also not in the draft. This is the same kind of drift as rubric A7, which fixed the F5 row.

A precise version: "As drafted, plus the case where the PR can't be created, and a note for a prompt without a draft PR."

**Evidence:** `workflows/branch-strategy.md:362-363,419`; post-hoc review doc, F3

---

## Claim 13: The rest of the research doc's results, "What exists", Invariants and "For the dev cycle"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:4-29,48-51,104-109`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers rows F1, F2 and F4 to F8, "seven files", the three places outside the findings, the rule summary and the follow-ups; does not establish that `pull/<n>/head` works on a real GitHub remote.

- The F1, F2 and F4 to F8 rows match both the drafts and the current text. The file is 13,337 bytes, against a test limit of 15,000 (`test/agents-gemini-sync.bats:135-136`).
- Seven non-`docs/` files changed (`git diff --stat`).
- The prior rubric does split R1 and A1 to A5 to follow-up units.
- `git check-ref-format --branch 'a;$(id)'` accepts the name.

**Evidence:** `git diff main...HEAD`; `docs/reviews/code-review-rubric-2026-12-25-post-hoc-review-slim-global.md:17,25-29`

---

## Claim 14: "After the change none contradicts the rule"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:31-46`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium (a prose search can miss unusual wording)
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers push and PR text in `skills/`, `workflows/`, `guides/` and `patterns/`; does not establish that "every hit line was read", nor cover branch deletion. For "resetting `dev`", the approval sentence (`branch-strategy.md:188-191`) names the force-push, not the local `git branch -D dev` at `:183`.

- I ran independent, wider searches (push, PR opening, `gh`, `--force`, remote) and found no contradiction (paraphrased — no quote available because the claim covers absence of matches).
- **`skills/pr-prep/SKILL.md:15`:** "Merging into `main`, pushing, and opening a PR follow the Operating Modes approval rules".
- **`skills/branch-strategy/SKILL.md:15`:** "Replacing a shared branch always needs explicit user approval".
- **`skills/code-review/SKILL.md:126,180`:** only `gh pr diff` and `gh pr view`, which read.

**Evidence:** files and lines above

---

## Claim 15: The four rows of the Checks table

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:79-84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the outcome in each row, reproduced except as noted; the "before" cells for the strict stub and the old filter were not re-run.

- Rows 1 to 3 reproduce as in Claims 7 and 8.
- **Row 4, before:** "Everything up-to-date" with `dev` unchanged (E2). With an unpushed commit on local `dev`, the push exits 0 and "remote dev tip: unreviewed" (E3).
- **Row 4, after:** as in Claim 11.

**Evidence:** `S/push.out`, `S/oc.tpsS`

---

## Claim 16: "The two commands were cut out of the workflow file and run in a throwaway repository"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:77`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count in the lead-in sentence; does not dispute any row's result (Claim 15).

The table under this sentence now covers three commands:
- `gh pr create` (`:81-82`)
- the `gh pr list` filter (`:83`)
- "'Promote now' push, from the refresh branch to a local bare remote" (`:84`)

Commit 21db8349 added the third row and left the sentence as it was. The fix is "The three commands".

**Evidence:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:77-84`; `git show 21db8349`

---

## Claim 17: "`gh pr list` returns 30 pull requests unless told otherwise"; "Failure-pattern grep: FP-008, FP-147, FP-167"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:59-68,109`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the documented default in gh 2.23.0 and the grep's result; does not establish behaviour against a live repo.

- Help text: "-L, --limit int  Maximum number of items to fetch (default 30)".
- The stated pattern over `docs/failure-patterns.md` returns exactly those three entries (`:151`, `:290`, `:310`), and the summaries fit them.

**Evidence:** `gh pr list --help`; `docs/failure-patterns.md:151,290,310`

---

## Claim 18: Commit messages, rubric rows and the last two override-log rows

**Location:** commits 8f652e9f, 06464e1f, 21db8349, 0c69bc8a; `docs/reviews/code-review-rubric-2026-12-25-push-rule-in-workflows.md:22-45`; `docs/reviews/override-log.md` (last two rows)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each row's description against the current text and the messages apart from the settled points (A3, A4, A6, A9); does not re-check the severities or sources quoted from earlier reports.

- **Sizes:** pr-prep step 1a's command gives 90 at HEAD. Leaving out `docs/` gives 85 at 06464e1f and 90 at 21db8349. These match 21db8349's message and the A9 override row.
- **Rubric fixes:** the fixes claimed in A1 to A5, A7, A8, A10 and C1 to C7 are all present. C4 and C6 match the filter as it stands.
- **0c69bc8a:** it changes only row C4, as its subject says.
- **Rubric state:** the header still reads `Commit: 06464e1f` and says one confirming pass is to run, which is correct for this moment.

**Evidence:** `git log main..HEAD`, `git show 21db8349 0c69bc8a`, `git diff --numstat`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 12** (`docs/working/research-2026-12-25-push-rule-in-workflows.md:18`): the F3 row says "As drafted", but the "Done when" item and the prompt lead-in now go beyond the draft (C5, C2). Say so in the row. [for-author]
- **Claim 16** (`docs/working/research-2026-12-25-push-rule-in-workflows.md:77`): "The two commands" should be "The three commands". [for-author]

### Mostly Accurate
None.

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): every claim or finding is checked against the actual text or by execution, with verbatim evidence and `path:line`, in the format your skill file sets.
- Answered: yes, all ten listed items were checked, and every command in question was run except the two "before" cells named in Claim 15
- Out of scope: the owner's rule itself; rows A6 and A9 and the override-log rows; other reports in `docs/reviews/`; real GitHub behaviour
- Escalate: nothing
