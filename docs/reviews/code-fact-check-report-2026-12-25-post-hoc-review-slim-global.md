Commit: d1f35fb1

# Code Fact-Check Report

**Commit:** d1f35fb1
**Repository:** claude-workflows (worktree wt-2026-12-25-post-hoc-review-slim-global)
**Scope:** partial, post-hoc: what 16608b6f and a4c01bdb changed, and what merge ed887f00/c9669a5f combined with befa95ff (`guides/README.md`, `guides/sub-agent-briefing.md`)
**Checked:** 2026-12-25
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 25
**Summary:** 16 verified, 4 mostly accurate, 2 stale, 1 incorrect, 2 unverifiable

The hallucination log (`docs/reviews/hallucination-patterns.md`) was read first; no claim below matches a logged pattern. Executed claims ran with the sandbox clock at 2026-12-26 UTC. Their raw output is in the pass's scratch directory, `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-post-hoc-review-slim-global/fc/` (called FC below), because this pass may write only this file to the repository; the lines that decide each verdict are quoted here.

---

## Claim 1: "Final messages aren't kept (`skills/dev-cycle/SKILL.md`, "final messages are not kept")"

**Location:** `docs/audiences/owner.md:240`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the quoted phrase exists, on one line, exactly once, and says what the profile says; does not establish that no other mechanism stores a final message.

`skills/dev-cycle/SKILL.md:1280`: `entries, so it counts only what reached main and says so (final messages are not kept, and a` (excerpt ends :1280; the bullet continues to :1281, read).

**Evidence:** `skills/dev-cycle/SKILL.md:1278-1281`

---

## Claim 2: "a "yes" taken as an option (`skills/dev-cycle/SKILL.md`, "names its ID and an option")"

**Location:** `docs/audiences/owner.md:264-265`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the phrase is unique and its sentence carries the "yes" rule; does not establish how the script enforces it.

`skills/dev-cycle/SKILL.md:1488-1490`: `counts only when the user's own message names its ID and an option (...)` and `never inferred from "yes" or from which entry is` (excerpt ends :1490; the step continues, read to :1494).

**Evidence:** `skills/dev-cycle/SKILL.md:1487-1494`

---

## Claim 3: Decision-log row 98 as ed887f00 left it

**Location:** `docs/decisions/log.md:121`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the sizes, the byte test, the text on Q-543 to Q-545, and the "live pointers" sentence for the headings that were removed; does not establish "most subagents" (Claim 6) or what other agents load.

- Sizes: the old file is 39,237 bytes and the new one 13,333 (paraphrased — no quote available because these are `wc -c` counts).
- The byte test exists: `check_size "$REPO_ROOT/global-instructions/CLAUDE.md" 15000` (`test/agents-gemini-sync.bats:136`; the `@test` "stay at or under 15000 bytes").
- "in /away mode a session pushes without asking only for a draft pull request (Q-544 [1])" matches the archived option `[1] only for a draft pull request`, answered `Q-544: [1]`.
- "a build loop needs review to change `guides/owner-questions.md`" matches the live never line (Claim 4).
- Removed headings have no live pointer to the global file. The one remaining mention, `docs/audiences/owner.md:18` (`"Returning to /active"`), is in that profile's list of evidence read when it was written, not a pointer to follow.

**Evidence:** `docs/decisions/log.md:121`, `docs/working/questions-archive.md:19518-19543`, `docs/audiences/owner.md:10-18`

---

## Claim 4: "Self-merge never: workflows/ guides/owner-questions.md"

**Location:** `docs/dev-cycle.md:11`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the line parses on the default branch and that its globs match the guide's path; does not establish an end-to-end refused `--merge`, or cover the other guides that received moved rules.

Command `timeout 100 bash scripts/build-loop.sh --settings`, cwd the worktree root, exit 0, 2026-12-26T01:57:05Z, printed:

```
policy self-merge set: line 7 of docs/dev-cycle.md on the default branch
never workflows/ guides/owner-questions.md set: line 11 of docs/dev-cycle.md on the default branch
```

The gate then compares each changed path: `[[ ! "$3" =~ ${NEVER_RES[$i]} ]] || { DENY="matched by ${NEVER[$i]} in the Self-merge never: line of docs/dev-cycle.md"; return 0; }` (`scripts/build-loop.sh:1712`, in `srules()`, read to its end). It does so before it reads the brief's `Paths:` list. Running the script's own `never_res` (`timeout 20 bash FC/never.sh <worktree>`, exit 0, 2026-12-26T01:58:48Z) gave `guides/owner-questions.md yes`, `guides/readme.md no`, `workflows/x.md yes`.

**Evidence:** `scripts/build-loop.sh:1682-1722`, FC/settings.txt, FC/never.txt

---

## Claim 5: "Here it holds `workflows/` ... and `guides/owner-questions.md` ... the other `guides/`"

**Location:** `docs/dev-cycle.md:44-57`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the changed sentences (what the line holds, the owner's reason, the other guides staying open); does not establish the unchanged cost list around them.

The file's text matches the parsed line (Claim 4). The reason given, "it says what counts as your answer and when an entry may be closed", matches the guide: "a bare `[2]` is a complete instruction" (`guides/owner-questions.md:44`) and "Never close an entry by inference when its own closure criterion names an observation" (`guides/owner-questions.md:51`). "The other `guides/`" can self-merge: `GATE_CODE` lists only `scripts/`, `skills/dev-cycle/` and two `devcontainer-config/` files (`scripts/lib/dev-cycle-read.sh:1065`), and befa95ff was itself a self-merge of two guides. No other live doc still says that the line holds only `workflows/` (paraphrased — no quote available because the claim is an absence of grep results).

**Evidence:** `docs/dev-cycle.md:44-66`, `guides/owner-questions.md:42-51`, `scripts/lib/dev-cycle-read.sh:1064-1108`

---

## Claim 6: "It loads into every session and most subagents"

**Location:** `global-instructions/CLAUDE.md:3` (repeated in `docs/decisions/log.md:121` and `test/agents-gemini-sync.bats:123`)
**Type:** Architectural
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only that the three places agree and that this subagent had the global file in its context; does not establish which subagent types skip it.

Which subagents load the file is decided by Claude Code, not by this repo (paraphrased — no quote available because no repo file records it). Checking needs a run of each agent type. The wording is weaker, so safer, than the "every subagent" it replaced.

**Evidence:** `global-instructions/CLAUDE.md:3`, `test/agents-gemini-sync.bats:123`

---

## Claim 7: "Answer a question directly, unless it is the kind row 3, 4 or 8 describes"

**Location:** `global-instructions/CLAUDE.md:7`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether rows 3, 4 and 8 are the only rows whose stated trigger is a question; does not establish how often a session would act on the sentence instead of on the row or the skill's own description.

Rows 3, 4 and 8 are described correctly. Row 12 is left out, and one of its two quoted examples is a question: `The user asks for a maintenance or planning pass: "run the dev cycle", "what should we work on next"` (`global-instructions/CLAUDE.md:26`). Read literally, line 7 answers that question directly and row 12 sends it to the `dev-cycle` skill. The skill's description repeats the phrase as a trigger (`skills/dev-cycle/SKILL.md:4`), which limits the harm. Leaving out row 1 is deliberate (rubric row C20). No other row's trigger is phrased as a question.

Precise version: "unless it is the kind row 3, 4, 8 or 12 describes".

**Evidence:** `global-instructions/CLAUDE.md:7-26`, `skills/dev-cycle/SKILL.md:4`

---

## Claim 8: "`guides/skill-trigger-guide.md` compares most of them and lists useful plugins"

**Location:** `global-instructions/CLAUDE.md:51`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count and the plugin list; does not establish the guide's own unchanged statement about its coverage.

The guide names 25 of the 37 directories in `skills/`. It omits eight workflow routers, `audience-profiles`, `constraints-builder`, `dev-cycle` and `reader-testing` (paraphrased — no quote available because this is a grep count over the directory listing: 12 names missing). The guide's own line 5, outside this diff, still says "a superset covering all skills".

**Evidence:** `guides/skill-trigger-guide.md:5`, `guides/skill-trigger-guide.md:119-128`

---

## Claim 9: "open draft PRs (this includes pushing the feature branch you made for one, and later ordinary pushes to it while the PR is a draft; a force-push still needs approval, even after a rebase; ask before any other push)"

**Location:** `global-instructions/CLAUDE.md:103`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with Q-544 [1] and with every other sentence of Operating Modes; does not establish that each workflow's push steps follow it.

The owner's option reads: "It may push the feature branch it made for a draft pull request, and ordinary updates while that stays a draft | You are asked before any other push", and the entry adds "In every option a force-push still needs your approval." The sentence says the same.

The rest of the section (`:81-119`, read whole) does not conflict:

- `:87` lists "force-push" under approval "In either mode".
- `:85` allows "non-destructive commands" in either mode. A push could be read into that, but `:103` is specific about pushes and `:93` lists "pushing" for /active, so the general phrase does not override them.
- `:93` and `:103` apply in different modes.

Outside the diff: the unchanged "Opening a PR" step (`workflows/branch-strategy.md:93-106`) pushes and opens a PR that it does not call a draft, so in /away mode it needs approval that the step does not mention.

**Evidence:** `global-instructions/CLAUDE.md:81-119`, `docs/working/questions-archive.md:19543`

---

## Claim 10: "when a CLAUDE.md routing entry is needed"

**Location:** `guides/README.md:45`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that the guide says when an entry is needed; does not establish the rest of the index line.

`guides/skill-creation.md`, section 3 "Routing entry": "Add a row to CLAUDE.md's skill routing table only when the skill must run on a kind of diff without being asked".

**Evidence:** `guides/skill-creation.md` (section 3)

---

## Claim 11: "Six elements of a well-formed sub-agent prompt (goal preamble, exact paths, specific questions, output shape, output destination, room to push back)"

**Location:** `guides/README.md:61`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count, names and order against the guide, and that the merge kept both sides' index lines; does not establish the advice itself.

The guide's heading is `## The six elements of a well-formed prompt` and its numbered list has those six in that order. The merge kept this branch's `owner-questions.md` and `skill-creation.md` lines too (paraphrased — no quote available because this was read from the diff of befa95ff against HEAD).

**Evidence:** `guides/sub-agent-briefing.md:7-18`, `guides/README.md:35-61`

---

## Claim 12: "Leave out its "Running questions document" part unless the project also has `scripts/questions.sh`"

**Location:** `guides/cross-project-setup.md:7`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether the named condition is the one the copied text depends on; does not establish that the rest of the copied section works in another project.

The dependency on the script is real, but the path is not the one the text runs. The copied section says "Run `~/.claude/scripts/questions.sh check` before committing an entry" (`global-instructions/CLAUDE.md:117`), and the installer puts the script there for every project: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)` (`devcontainer-config/install.sh:146`). So a project with a copy at `scripts/questions.sh` and no installed payload fails, and one with the payload and no copy works although it is told to leave the part out. The same guide says at `:44` not to copy `scripts/`.

Precise version: "unless `~/.claude/scripts/questions.sh` is installed where the project's sessions run".

**Evidence:** `global-instructions/CLAUDE.md:113-119`, `devcontainer-config/install.sh:134-146`, `guides/cross-project-setup.md:44`

---

## Claim 13: "add a routing entry to your `CLAUDE.md` skill table (see `guides/skill-creation.md`, section 3). Most skills trigger from their own descriptions and need none."

**Location:** `guides/cross-project-setup.md:19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the section number and the agreement of the two rules; does not establish trigger rates.

Section 3 exists, is titled "Routing entry", and says "A skill normally triggers from its `description`, so most need no entry." The global table holds three skills of 37.

**Evidence:** `guides/skill-creation.md` (section 3), `global-instructions/CLAUDE.md:53-57`

---

## Claim 14a: "`code-simplifier:code-simplifier` — an agent, not a skill: start it with the Agent tool."

**Location:** `guides/skill-trigger-guide.md:126`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the installed plugin, version 1.0.0; does not establish later versions.

The installed plugin holds `agents/code-simplifier.md` and no `SKILL.md` (paraphrased — no quote available because the claim is about directory layout). This session's Agent tool lists `code-simplifier:code-simplifier` as an agent type, and its skill list does not have it.

**Evidence:** `~/.claude/plugins/cache/claude-plugins-official/code-simplifier/1.0.0/agents/code-simplifier.md:1-5`

---

## Claim 14b: "It sweeps a recently changed area for reuse, quality and efficiency."

**Location:** `guides/skill-trigger-guide.md:126`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the agent's stated goals; does not establish what a run changes in practice.

"Recently changed" and "quality" are right. Efficiency is not among its goals, and reuse is only near "Eliminating redundant code". The agent's file says "Simplifies and refines code for clarity, consistency, and maintainability while preserving all functionality" (`agents/code-simplifier.md:3`; file read to :52). The words are carried over from the older line.

Precise version: "It refines recently changed code for clarity, consistency and maintainability, and edits it."

**Evidence:** `~/.claude/plugins/cache/claude-plugins-official/code-simplifier/1.0.0/agents/code-simplifier.md:3-52`

---

## Claim 15: "The six elements" and "If any of the first six are missing"

**Location:** `guides/sub-agent-briefing.md:7` and `:109` (the "Quick checklist" section)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the counts in the heading, list, checklist and closing line; does not establish the predicted effect on output.

The list has six numbered items. The checklist has the same six followed by `**Do-not list** (optional)`, so "the first six" is right. No live text still says five (paraphrased — no quote available because the claim is an absence; the one hit is the closed brief that asked for the change).

**Evidence:** `guides/sub-agent-briefing.md:7-20`, `guides/sub-agent-briefing.md:95-110`

---

## Claim 16: The never-line test expects what the script prints

**Location:** `test/scripts/build-loop-read.bats:79-80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that test and the other `--settings` tests in the file; does not establish the rest of the suite.

The test expects `"never workflows/ guides/owner-questions.md set: line "*" of docs/dev-cycle.md on the default branch"`, which is the line quoted in Claim 4. Command `timeout 110 bats test/scripts/build-loop-read.bats -f 'setting|this repo|real'`, cwd the worktree root, exit 0, 2026-12-26T01:57:06Z: 13 of 13 passed, among them `ok 4 --settings on this repo's own docs/dev-cycle.md`.

**Evidence:** `test/scripts/build-loop-read.bats:71-82`, FC/bats.txt

---

## Claim 17a: "Push the fresh branch as its own ref and open it as a draft PR" with the two commands given

**Location:** `workflows/branch-strategy.md:327-335`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the commands as written, run with no terminal; does not establish a successful PR creation (no network), or the exact message of a newer `gh`.

`gh pr create --draft --base main --head dev-refresh-<YYYY-MM-DD>` opens nothing when an agent runs it. Command `GH_TOKEN=x timeout 20 gh pr create --draft --base main --head dev-refresh-2026-12-25 </dev/null`, cwd FC/r (a throwaway repo with a fake remote), gh 2.23.0, exit 1, 2026-12-26T01:56:52Z:

```
must provide `--title` and `--body` (or `--fill`) when not running interactively
```

The refusal comes before any network call. With `--title t --body b`, and with `--fill`, the same command got as far as the server (`HTTP 401: Bad credentials`, the fake token).

The order makes this matter. The push runs first and succeeds, then the PR fails. The branch is then on the remote with no draft PR, which is the push the step's own prose says to ask about first ("without one, ask before this push"). Push before create is still the right order, since `--head` skips pushing; the missing flags are the fault. The branch name matches step 2 (`git checkout -b dev-refresh-<YYYY-MM-DD> main`, `:246`) and `--base main` matches where it was cut from.

Fix: `gh pr create --draft --base main --head dev-refresh-<YYYY-MM-DD> --title "Integration refresh <YYYY-MM-DD>: do not merge" --body "<the PRs it merges>"`.

**Evidence:** `workflows/branch-strategy.md:239-250`, `workflows/branch-strategy.md:327-341`, FC/out1.txt, FC/out2.txt, FC/out3.txt

---

## Claim 17b: "In /away mode a session may push without asking only for a draft PR (Operating Modes), so without one, ask before this push; in /active mode, ask before either"

**Location:** `workflows/branch-strategy.md:328-330`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with both modes' rules; does not establish that the commands below it meet the condition (Claim 17a).

/away: "ask before any other push" (`global-instructions/CLAUDE.md:103`). /active: approval before "creating commits, pushing, or creating or updating pull requests" (`global-instructions/CLAUDE.md:93`).

**Evidence:** `global-instructions/CLAUDE.md:91-103`

---

## Claim 17c: "The open PRs — not your local branch list — are the source of truth for what's in flight ... This is the set you are integrating."

**Location:** `workflows/branch-strategy.md:229-237`
**Type:** Staleness / Invariant
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the second and later runs of the procedure while an earlier refresh's draft PR is still open; does not establish a live `gh pr list` (no network): that it returns drafts is read from its help text.

This was true until step 7 began to open a PR. `gh pr list --state open` (`:233`) filters by state only. Drafts are left out only by the separate flag `-d, --draft  Filter by draft state`, which step 1 does not use. So the next run lists the last `dev-refresh-<date>` draft as in-flight work, and step 3 merges each listed head. No step closes the draft or skips it.

That breaks step 4's rule, "using the prior integration branch as reference *only*" (`:264`), and its warning about "a conflicting PR closed" (`:279`). A local reproduction, `timeout 20 bash FC/demo.sh FC`, exit 0, 2026-12-26T01:58:48Z, merged two PR branches into a first refresh, treated one PR as closed, then built a second refresh from the remaining open set. The closed PR's file came back with no conflict:

```
merged feat/a
merged dev-refresh-1
a
closed-pr-file
f
```

Fix: in step 1, "leave out any earlier `dev-refresh-*` draft"; in step 7, "never merge this PR; close it when the next refresh replaces it".

**Evidence:** `workflows/branch-strategy.md:229-281`, `workflows/branch-strategy.md:327-341`, FC/demo.txt

---

## Claim 17d: "The fresh branch was pushed as its own ref for inspection" (Done when) and "verify, push as new ref" (quick reference)

**Location:** `workflows/branch-strategy.md:401` and `:440`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers these two summaries of step 7; does not establish any fault in the other Done-when items.

Both still describe the step before a4c01bdb. Neither names the draft PR or the approval that a push without one needs, so a push with neither passes the checklist. Step 7 now says "Push the fresh branch as its **own ref** and open it as a draft PR for inspection". The branch's API review had cited this Done-when line along with the step (its finding F5), and the fix changed only the step.

Fix, `:401`: "was pushed as its own ref and opened as a draft PR (or the push was approved)". Fix, `:440`: "push as new ref with a draft PR".

**Evidence:** `workflows/branch-strategy.md:327-335`, `workflows/branch-strategy.md:394-402`, `workflows/branch-strategy.md:440`

---

## Claim 18a: "The branch-strategy workflow opens the integration branch as a draft PR, or asks before the push."

**Location:** commit a4c01bdb, message body
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the message against step 7's prose; does not establish that the command works (Claim 17a).

The prose instructs exactly this (`workflows/branch-strategy.md:327-330`, quoted in 17a and 17b). The command given for the first half does not open a PR without a terminal. The commit is on main, so only the workflow needs changing.

**Evidence:** `workflows/branch-strategy.md:327-335`

---

## Claim 18b: "The never line now names guides/owner-questions.md, so a build loop's change to it needs review."

**Location:** commit a4c01bdb, message body
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the parsed line and the path match; does not establish a full refused merge.

Same commands, output and code as Claim 4. A refused path "falls through to review" (`docs/dev-cycle.md:26`).

**Evidence:** `scripts/build-loop.sh:1711-1713`, FC/settings.txt, FC/never.txt

---

## Claim 19a: 16608b6f's description of its edits and its correction of 80541c27

**Location:** commit 16608b6f, message body
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each edit the message names and the quoted old sentence; does not establish the test-run note (Claim 19b).

The diff shows rows 3, 4 and 8 named, updates to a draft's branch covered, the force-push limit added and "low-risk implementation details" back. 80541c27 did say "which is all the old file implied", and the old file did hold the sample "I will commit and push autonomously after each completed step", so the correction is right.

**Evidence:** `global-instructions/CLAUDE.md:7`, `global-instructions/CLAUDE.md:103`, `docs/working/rule-map-2026-12-25-slim-global-instructions.md:11-26`

---

## Claim 19b: "the affected test suites were rerun on them"

**Location:** commit 16608b6f, message body
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only that no record of that run was found; does not suggest that it did not happen.

A past run by another session cannot be checked from the repo (paraphrased — no quote available because the message names no log). The merge message's later statement, that the health check passed on a4c01bdb, "the same tree", is right about the tree: a4c01bdb and c9669a5f both have tree 73af5bf1.

**Evidence:** commits 16608b6f, a4c01bdb, c9669a5f

---

## Claims Requiring Attention

### Incorrect
- **Claim 17a** (`workflows/branch-strategy.md:334`): `gh pr create` without `--title` and `--body` exits 1 when there is no terminal, after the push has already gone out. Add both flags.

### Stale
- **Claim 17c** (`workflows/branch-strategy.md:229-237`): the next run lists the earlier refresh's draft PR as in-flight work and merges it. Leave out `dev-refresh-*` in step 1; say in step 7 that the PR is never merged, and is closed when replaced.
- **Claim 17d** (`workflows/branch-strategy.md:401`, `:440`): the Done-when item and the quick-reference row do not mention the draft PR or the approval.

### Mostly Accurate
- **Claim 7** (`global-instructions/CLAUDE.md:7`): row 12's example "what should we work on next" is also a question. Say "row 3, 4, 8 or 12".
- **Claim 12** (`guides/cross-project-setup.md:7`): the copied text runs `~/.claude/scripts/questions.sh`, not the project's `scripts/questions.sh`.
- **Claim 14b** (`guides/skill-trigger-guide.md:126`): the agent's stated goals are clarity, consistency and maintainability, not reuse and efficiency.
- **Claim 18a** (commit a4c01bdb): right about the prose; the command does not yet do it. No action beyond 17a.

### Unverifiable
- **Claim 6** (`global-instructions/CLAUDE.md:3`): needs a run of each subagent type to see which load the file.
- **Claim 19b** (commit 16608b6f): needs the log of that session's test run.

## Goal-Alignment Note

- Success criterion: A report saved at /workspace/.worktrees/wt-2026-12-25-post-hoc-review-slim-global/docs/reviews/code-fact-check-report-2026-12-25-post-hoc-review-slim-global.md, in the skill's format, with a verdict, evidence and Scope line per claim.
- Answered: all eight points of the brief, as 25 claims. The /away push sentence matches Q-544 [1] with no conflict in Operating Modes; the faults are in step 7 of the branch-strategy workflow, plus three small wording points.
- Out of scope: the cut itself, the owner's choices in Q-543 to Q-545, and unchanged text noted in passing (`workflows/branch-strategy.md:93-106` opens a non-draft PR without mentioning approval; `guides/skill-trigger-guide.md:5` says it covers all skills).
- Escalate: Claims 17a, 17c and 17d are in `workflows/`, which is on the never line, so a fix needs the owner's review. They bear on integration-branch refreshes in repos that use GitHub PRs, not on this repo.
- Decisions I made: raw outputs stay in the scratch directory and are quoted here, because the pass allows one repository file; no hallucination-log entry, since Claim 17a is a missing flag and not an invented one.
