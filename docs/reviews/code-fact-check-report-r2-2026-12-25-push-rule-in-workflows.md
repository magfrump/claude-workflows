Commit: 06464e1f

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-25-push-rule-in-workflows (branch `docs/push-rule-in-workflows`)
**Commit:** 06464e1f
**Scope:** full branch, `git diff main...HEAD`. The other pass-1 reports in `docs/reviews/` were skipped, as briefed.
**Checked:** 2026-12-25
**Total claims checked:** 25
**Summary:** 21 verified, 3 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

The workflow and guide text has no claim needing a fix. The four non-Verified claims are in the research doc (2) and in commit 06464e1f's message (2).

**Execution provenance.** Every `executed` claim refers to one of these runs. The cwd is the worktree unless stated, and all output is in `/tmp/claude-1000/s/537453374749/scratchpad/build-push-rule/fc-r2/`.
- **[E1]** `timeout 100 bash run.sh`, exit 0, 2026-12-26T03:02:00Z, output `run.out`
- **[E2]** `timeout 100 bash gh.sh`, exit 0, 2026-12-26T03:02:01Z, output `gh.out`. It ran in a throwaway repo under that directory with stdin closed, a fake token and host `github.invalid`.
- **[E3]** `timeout 100 bash run2.sh`, exit 0, 2026-12-26T03:02:39Z, output `run2.out`
- **[E4]** The pr-prep step 1a count command, exit 0, about 2026-12-26T03:02:52Z. It printed `85`. It was run inline and not saved to a file. The per-file numbers behind it are in `run.out`, under "numstat non-docs".

No logged hallucination pattern matches a claim here. Claim 23 resembles the "test tally" entries (a count in a commit message that does not reproduce), but it is a miscount, not a fabrication.

---

## Claim 1: "F5, 'Opening a PR' silent on the limit | Fixed | Same meaning, shorter"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:20`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the comparison with the review's draft words for F5; does not say the new text is wrong (it matches the rule, see Claim 16).
**Legibility-target:** for-author

The column's header is "Where it differs from the review's draft words, and why". The review's draft for that paragraph is 34 words:

> "In /away mode, open it as a draft, and push ordinary updates to it while it stays one; any other PR or push needs asking first (Operating Modes). In /active mode, ask before either." (`docs/working/research-2026-12-25-post-hoc-review-slim-global.md`, F5)

At 8f652e9f the replacement was 32 words with the same meaning, so the row was true then. Commit 06464e1f added a sentence that the draft does not have, for rubric row C3:

> "If you rebased a branch you had already pushed, the push is a force-push, which needs approval in either mode." (`workflows/branch-strategy.md:96-97`)

The paragraph is now 52 words and says one more thing. 06464e1f changed the research doc but not this row. Precise version: "Same meaning, plus a sentence on the force-push after a rebase (pass 1, C3)".

**Evidence:** `workflows/branch-strategy.md:94-97`, `docs/working/research-2026-12-25-push-rule-in-workflows.md:14-20`, `run2.out` (06464e1f's diff)

---

## Claim 2: "Two places outside those findings turned up … (The step 2 line of `guides/pr-prep-quick-ref.md` and the 'List open PRs' row … also changed, as part of F6 and F2.)"

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:25`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the parenthesis lists the changed lines that F1 to F8 give no words for; does not question the changes themselves.
**Legibility-target:** for-author

Both named lines did change, and so did the two bulleted places. The list omits two more lines that 06464e1f changed as part of F2, for rubric row A2:

- `workflows/pr-prep.md:105`: "It enumerates every open PR except earlier refreshes' own (not your local branch list)". F2 cites this line only as one that sends sessions to the step. It proposes no change there.
- `workflows/branch-strategy.md:412`: "All open PRs, except earlier refreshes' own, were enumerated from `gh pr list`". F2 proposes words only for the later item, on merged heads.

Precise version: add "pr-prep step 1b's summary and the first 'Done when' item" to the F2 part of the parenthesis.

**Evidence:** `workflows/pr-prep.md:105`, `workflows/branch-strategy.md:412`, `run2.out`

---

## Claim 3: The rest of the results table and "Invariants" (F1 to F4, F6 to F8; "No new approval or stop")

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:16-23`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each row's result against the current text, the count of 12, the byte limit, and each added "ask" against the rule; does not cover rows F5 (Claim 1) or the list below the table (Claim 2).
**Legibility-target:** for-orchestrator-synthesis

- **F1:** the command equals the review's draft.
- **F3, F4, F7:** the draft words are in place. The "(leave out the draft PR if there is none)" lead-in is an addition for rubric row C2.
- **F4:** the file is 13,337 bytes. `test/agents-gemini-sync.bats:136` allows 15000.
- **F8:** 12 skills are listed as left out.
- **Asks:** each added "ask" restates `global-instructions/CLAUDE.md:87`, `:93` or `:103`.

**Evidence:** `workflows/branch-strategy.md:338-350`, `global-instructions/CLAUDE.md:87-103`, `run.out` [E1]

---

## Claim 4: "After the change none contradicts the rule."

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `skills/ workflows/ guides/ patterns/` with the doc's searches plus my own for "open … PR", "publish", "ready for review" and "remote"; does not establish that every silent line restates the rule, nor that the author read every hit.
**Legibility-target:** for-orchestrator-synthesis

I found no contradiction. The "Left as they are" bullets also hold:

- `skills/pr-prep/SKILL.md:15`: "Merging into `main`, pushing, and opening a PR follow the Operating Modes approval rules".
- `skills/branch-strategy/SKILL.md:15`: "Replacing a shared branch always needs explicit user approval, in any operating mode."
- The `gh` calls in `skills/code-review/SKILL.md:126,180` are `gh pr diff` and `gh pr view`.

**Evidence:** `skills/pr-prep/SKILL.md:15`, `skills/branch-strategy/SKILL.md:15`, `skills/code-review/SKILL.md:126`, `run.out` [E1], `run2.out` [E3]

---

## Claim 5: The Checks table

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:78-82`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all "After" cells and the real-gh "Before" cell, reproduced; the filter's "Before" cell was read, not run (main's filter has no `select`), and the stub's "Before" cell was not re-run.
**Legibility-target:** for-orchestrator-synthesis

- **Real gh 2.23.0, old command:** exit 1, "must provide `--title` and `--body` (or `--fill`) when not running interactively".
- **Real gh 2.23.0, new command:** "error connecting to github.invalid".
- **Stub:** title and body each arrive as one argument.
- **Filter:** drops `dev-refresh-2026-12-18`, keeps `feat/dev-refresh-x`, and prints a hostile title without running it.

**Evidence:** `gh.out` [E2]

---

## Claim 6: "Failure-pattern grep: FP-008, FP-147, FP-167", "`gh pr list` returns 30 …", and the dev-cycle follow-ups

**Location:** `docs/working/research-2026-12-25-push-rule-in-workflows.md:58-67`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pattern search, gh 2.23.0's documented default, git accepting `;` and `$(…)` in a branch name, and the Medium rating; does not establish live GitHub behavior, `pull/<n>/head` included.
**Legibility-target:** for-orchestrator-synthesis

- The quoted search returns exactly those three entries.
- Help text: "`-L, --limit int   Maximum number of items to fetch (default 30)`".
- `git check-ref-format --branch` accepts `x$(id)` and `x;touch${IFS}P`.
- The security report rates that finding "**Severity:** Medium" (`:29`).

**Evidence:** `docs/failure-patterns.md:151`, `docs/failure-patterns.md:290`, `docs/failure-patterns.md:310`, `run.out` [E1], `run2.out` [E3]

---

## Claim 7: Rubric rows A1 to A5 and C1 to C4 are fixed as described

**Location:** `docs/reviews/code-review-rubric-2026-12-25-push-rule-in-workflows.md:24-42`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each row's status against the current text; does not cover A6 (settled) or the "181 of 1192" pre-filter figure's first number, which I did not recompute.
**Legibility-target:** for-orchestrator-synthesis

- **A1:** "while it stays one" is at `workflows/pr-prep.md:28`.
- **A2:** all three summaries now name the exception (`workflows/branch-strategy.md:232`, `:412`; `workflows/pr-prep.md:105`).
- **A3 to A5:** the research doc is corrected at `:4`, `:25` and `:43`. A3's row holds. Claim 2 is about lines that the same commit added.
- **C1 to C4:** the fixes are at `workflows/branch-strategy.md:349`, `:363`, `:96-97` and `:238`.

**Evidence:** `workflows/branch-strategy.md:96-97`, `workflows/branch-strategy.md:232-242`, `workflows/branch-strategy.md:349-363`, `workflows/pr-prep.md:28`, `workflows/pr-prep.md:105`

---

## Claim 8: The last two rows of the override log

**Location:** `docs/reviews/override-log.md:1` (last two rows)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the facts the rows state; does not reopen the decisions.
**Legibility-target:** for-orchestrator-synthesis

Steps 3 and 5 still paste `<headRef>` into `git fetch` and `git merge`. The row's `:260` is the `git fetch` line at 8f652e9f, the commit pass 1 read. It is `:262` now. The second row describes 8f652e9f's message correctly.

**Evidence:** `workflows/branch-strategy.md:262-263`, `workflows/branch-strategy.md:319`, `run.out`

---

## Claim 9: "unless it is the kind row 3, 4, 8 or 12 describes"

**Location:** `global-instructions/CLAUDE.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this being the file's only change; does not cover the rest of the file.
**Legibility-target:** for-orchestrator-synthesis

The word diff is only "4 or" → "4," and "+or 12".

**Evidence:** `global-instructions/CLAUDE.md:7`, `run.out`

---

## Claim 10: "unless `~/.claude/scripts/questions.sh` is installed where the project's sessions run"

**Location:** `guides/cross-project-setup.md:7`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the installed path and its use by the copied section; does not establish an install on any other machine.
**Legibility-target:** for-orchestrator-synthesis

- The installer stages `scripts`: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`).
- The file exists at that path in this container.
- The copied section says "Run `~/.claude/scripts/questions.sh check`" (`global-instructions/CLAUDE.md:117`).

**Evidence:** `devcontainer-config/install.sh:138-146`, `global-instructions/CLAUDE.md:117`, `run.out`

---

## Claim 11: "push each finished branch and open a draft PR for it, with a description"

**Location:** `guides/parallel-sessions.md:85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the /away rule; the line does not mention that /active mode asks first.
**Legibility-target:** for-orchestrator-synthesis

Every push it describes has a draft PR, which `global-instructions/CLAUDE.md:103` allows without asking.

**Evidence:** `guides/parallel-sessions.md:81-89`, `global-instructions/CLAUDE.md:103`

---

## Claim 12: "(/active: ask first)" and "(/active: ask first; a force-push after a rebase: ask first in either mode)"

**Location:** `guides/pr-prep-quick-ref.md:16`, `guides/pr-prep-quick-ref.md:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both lines against the rule and against pr-prep steps 2 and 5a; does not cover marking a draft ready, which neither file's rule text addresses.
**Legibility-target:** for-orchestrator-synthesis

Both lines match the rule in both modes, neither looser nor stricter.

**Evidence:** `global-instructions/CLAUDE.md:87-103`, `workflows/pr-prep.md:28`, `workflows/pr-prep.md:314`

---

## Claim 13: "This guide also covers most of the other skills; the workflow routers are in workflow-selection.md"

**Location:** `guides/skill-trigger-guide.md:5`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and where the routed workflows are listed; `workflow-selection.md` lists them as workflows and never uses the word "router".
**Legibility-target:** for-orchestrator-synthesis

The guide names 25 of 37 skills. All nine routed workflows are in `guides/workflow-selection.md:125-134`. `divergent-design` is in both files.

**Evidence:** `guides/workflow-selection.md:121-134`, `guides/skill-trigger-guide.md:105`, `run.out` [E1]

---

## Claim 14: "It sweeps a recently changed area for clarity, consistency and maintainability"

**Location:** `guides/skill-trigger-guide.md:126`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the agent's self-description; does not establish what it does when run.
**Legibility-target:** for-orchestrator-synthesis

Its own file says: "Simplifies and refines code for clarity, consistency, and maintainability while preserving all functionality. Focuses on recently modified code".

**Evidence:** `/home/node/.claude/plugins/cache/claude-plugins-official/code-simplifier/1.0.0/agents/code-simplifier.md:3`

---

## Claim 15: "The first command lists the skills left out … The second should produce no output when the guide is in sync."

**Location:** `guides/skill-trigger-guide.md:186-207`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both commands as extracted from the guide and run; the second matches only plain lowercase names in backticks, so it cannot check `plugin:name` forms.
**Legibility-target:** for-orchestrator-synthesis

- The first command printed 12 names: eight workflow routers, plus `audience-profiles`, `constraints-builder`, `dev-cycle` and `reader-testing`. That fits "workflow routers and a few others".
- The second command printed nothing.

**Evidence:** `run.out` [E1]

---

## Claim 16: "only a draft PR, and ordinary pushes to it while it stays one, go without asking … In /active mode, ask before either …" and the "Open PR" row

**Location:** `workflows/branch-strategy.md:94-97`, `workflows/branch-strategy.md:451`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the rule in both modes; "the push is a force-push" assumes the rebase rewrote commits (a no-op rebase needs none), which `workflows/pr-prep.md:314` says explicitly.
**Legibility-target:** for-orchestrator-synthesis

The text matches `global-instructions/CLAUDE.md:87`, `:93` and `:103`, neither looser nor stricter.

**Evidence:** `global-instructions/CLAUDE.md:87-103`

---

## Claim 17: "The filter leaves out the draft PRs that earlier refreshes opened"

**Location:** `workflows/branch-strategy.md:236-242`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers dated refresh heads being dropped and ordinary heads kept; the filter matches a prefix and one digit, not a full date or draft state, so a head such as `dev-refresh-2-tidy` is dropped too.
**Legibility-target:** for-orchestrator-synthesis

| Head in the sample | Result |
|---|---|
| `dev-refresh-2026-12-18` | dropped |
| `dev-refresh-2-tidy` | dropped |
| `feat/a` | kept |
| `feat/dev-refresh-x` | kept |
| `feat/dev-refresh-2026-12-18` | kept |
| `dev-refresh-docs` | kept |

The residue is a contrived name, so I do not think the prose needs to change.

**Evidence:** `gh.out` [E2]

---

## Claim 18: Step 7's `gh pr create` runs without a terminal

**Location:** `workflows/branch-strategy.md:337-342`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers getting past gh 2.23.0's non-interactive check, and correct arguments; does not establish that GitHub accepts the PR.
**Legibility-target:** for-orchestrator-synthesis

With stdin closed the command passes the title and body check and fails only at the unreachable host. With a stub it exits 0.

**Evidence:** `gh.out` [E2]

---

## Claim 19: "the shell would run a backtick or `$(…)` in a title"

**Location:** `workflows/branch-strategy.md:344`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a title pasted into the command's double-quoted `--body`; does not cover branch names (rubric A6, settled).
**Legibility-target:** for-orchestrator-synthesis

Pasting such a title into a double-quoted string created both marker files.

**Evidence:** `gh.out` [E2]

---

## Claim 20: "If the draft PR can't be created … tell the user, and ask before pushing to it again"

**Location:** `workflows/branch-strategy.md:344-346`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the "ask" follows from the rule; the rule does not address this case by name, so this is a reading of it.
**Legibility-target:** for-orchestrator-synthesis

The rule allows "later ordinary pushes to it while the PR is a draft" and says "ask before any other push" (`global-instructions/CLAUDE.md:103`). With no PR, a further push is an "other push". The text does not forbid retrying `gh pr create`.

**Evidence:** `global-instructions/CLAUDE.md:103`

---

## Claim 21: The refresh steps, "Done when", sample prompt, quoting paragraph and quick-reference rows agree

**Location:** `workflows/branch-strategy.md:230-419`, `workflows/branch-strategy.md:457-458`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the parts named; the section's introduction (`:197`, `:202`) and `guides/workflow-selection.md:133` still say "all open PRs" as the purpose, without the exception, and step 1 governs.
**Legibility-target:** for-orchestrator-synthesis

- Step 3, `:414` and `:457` all use the recorded list.
- Step 7, `:418` and `:457` all include the draft PR.
- The prompt's "nothing more is pushed" (`:374`) matches its quotation at `:383`.
- `:458` points to step 1's filter.

**Evidence:** `workflows/branch-strategy.md:257`, `workflows/branch-strategy.md:363-387`, `workflows/branch-strategy.md:412-418`, `workflows/branch-strategy.md:457-458`

---

## Claim 22: pr-prep's "GitHub PR" bullet and step 5a

**Location:** `workflows/pr-prep.md:28`, `workflows/pr-prep.md:314`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the rule in both modes; does not say whether a session may mark its draft ready while the owner is away, which the rule leaves open.
**Legibility-target:** for-orchestrator-synthesis

- `:28` has both modes and the "while it stays one" limit.
- `:314` says "If the rebase rewrote commits you had already pushed, that is a force-push, which needs the user's approval in either mode". It falls back to local checks, so it adds no stop.

**Evidence:** `global-instructions/CLAUDE.md:87-103`

---

## Claim 23: "Size: about 60 changed lines outside docs/ against main"

**Location:** commit 06464e1f (message body)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at 06464e1f; does not affect the size gate, since either number is far under 400.
**Legibility-target:** for-author

pr-prep step 1a's count command prints **85** (51 added, 34 removed). The `Size:` line is meant to carry that count: "Note each count in the body of the commit that follows it (`Size: <count> code lines against <BASE>`)" (`workflows/review-fix-loop.md:83`). Neither 85 nor the 51 added lines is "about 60". Precise version: "Size: 85 code lines against main". The message can't be edited, so put the right count in the next commit's or the merge's `Size:` line.

**Evidence:** `workflows/pr-prep.md:88-96`, `workflows/review-fix-loop.md:83`, `run.out` [E1], [E4]

---

## Claim 24: "the filter needs a digit after dev-refresh-, so it drops only dated refresh branches"

**Location:** commit 06464e1f (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the word "only"; the workflow's own prose does not make this claim.
**Legibility-target:** for-author

The first half is exact: `test("^dev-refresh-[0-9]")` (`workflows/branch-strategy.md:238`). "Only dated" is slightly too strong, because `dev-refresh-2-tidy` was dropped in the run. Precise version: "drops only `dev-refresh-` heads followed by a digit". No text needs to change.

**Evidence:** `workflows/branch-strategy.md:238`, `gh.out` [E2]

---

## Claim 25: The remaining statements of both commit messages

**Location:** commits 8f652e9f and 06464e1f (message bodies)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers everything except Claims 23 and 24 and the two 8f652e9f statements already accepted as immutable (rubric A3, A4).
**Legibility-target:** for-orchestrator-synthesis

The title and body, the filter, the F2 wording change, the pr-prep limit, the summaries and the A6 deferral are all in the diffs as described.

**Evidence:** `run2.out`, `workflows/branch-strategy.md:238`, `workflows/branch-strategy.md:339-350`, `workflows/pr-prep.md:28`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 1** (`docs/working/research-2026-12-25-push-rule-in-workflows.md:20`): F5's "Same meaning, shorter" stopped being true when 06464e1f added the force-push sentence. Say "Same meaning, plus a sentence on the force-push after a rebase".

### Mostly Accurate
- **Claim 2** (`docs/working/research-2026-12-25-push-rule-in-workflows.md:25`): the list of other changed lines omits pr-prep step 1b (`workflows/pr-prep.md:105`) and the first "Done when" item (`workflows/branch-strategy.md:412`).
- **Claim 23** (commit 06464e1f): "about 60" changed lines is 85 by the project's own count command. Immutable, so put the right count in the next `Size:` line.
- **Claim 24** (commit 06464e1f): "drops only dated refresh branches" should be "only `dev-refresh-` plus a digit". Immutable and harmless.

### Unverifiable
None.

No entry is needed in `docs/reviews/hallucination-patterns.md`, since nothing was fabricated. I edited no tracked file, and none of my processes is still running.

## Goal-Alignment Note
- Success criterion (restated verbatim): every claim or finding is checked against the actual text or by execution, with verbatim evidence and `path:line`, in the format your skill file sets.
- Answered: yes, all nine items in the brief are covered
- Out of scope: the settled decisions (rubric A6 and the override-log rows), the other pass-1 reports, and live GitHub behavior
- Escalate: nothing
