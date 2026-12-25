Commit: 6fd504cc

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-slim-global (claude-workflows)
**Scope:** `git diff main...HEAD`, without `docs/reviews/`; the old global file at b73ac8a7
**Checked:** 2026-12-25
**Commit:** 6fd504cc
**Replication:** k=3
**Total claims checked:** 31
**Summary:** 14 verified, 9 mostly accurate, 3 stale, 1 incorrect, 4 unverifiable

Merged from three independent replicates, most severe verdict wins. No approval, stop or debugging rule was lost.

---

## Claim 1a: The old file implied making "a small edit without a workflow"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers small edits only; questions are Claim 1b.
**Replicate verdicts:** r1=Verified (compound) · r2=Verified (compound) · r3=Verified
**Replicate annotations:** none

Old line 7 reads "When facing non-trivial tasks, select the right workflow".

**Evidence:** b73ac8a7 `global-instructions/CLAUDE.md:7`

---

## Claim 1b: The old file implied "Answer a question directly"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:19`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what the old file implied and how the new sentence reads beside the table. Does not establish how sessions will behave.
**Replicate verdicts:** r1=Mostly accurate (compound) · r2=Mostly accurate (compound) · r3=Incorrect
**Replicate annotations:** r1: "it holds only for trivial ones" · r2: "a session could skip divergent design or a spike because the user asked a question" · r3: "That risk is larger because the row 3 and 4 keyword lists went too"

Old rows 3, 4 and 8 sent questions to workflows: "Should we use Postgres or DynamoDB for this?", "Why is latency spiking only on Tuesdays?", "Can we use WebSockets for real-time sync here?". The new table keeps those rows, and row 8 still reads `A feasibility question: "can this work?"`. The sentence above it has no exception, so the two conflict, and the map's stated risk ("a session calls something small that isn't") does not cover it.

**Evidence:** `global-instructions/CLAUDE.md:7`, `:17-22`; b73ac8a7 `global-instructions/CLAUDE.md:7`, `:23-28`

---

## Claim 2: The map lists the old file's rules and where each one went

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:3`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers every rule in old lines 1-333. Does not establish that sessions open the guides.
**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Mostly accurate
**Replicate annotations:** r3: "Trivial: the Tools section lost the pointer to `test/generate-reports.bats` and the reason for the `git commit -F` rule"; both are in `guides/sandbox-tool-map.md`

Not disclosed: Review Artifacts went from "for writing-review outputs" to "for fact-checks, critiques and review rubrics", and row 2's recognition cues ("a bug list, a 'few things:' enumeration") are gone while point 1 names only rows 3, 4, 5, 9, 10 and 12. The WebFetch rule is Claim 3 and the questions are Claim 1b.

**Evidence:** b73ac8a7 `global-instructions/CLAUDE.md:22`, `:148-154`; `docs/working/rule-map-2026-12-25-slim-global-instructions.md:18`, `:41`, `:51`

---

## Claim 3: "Dropped: naming the Glob, Grep and WebFetch tools"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:61`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the global section's rules. Does not establish network behaviour in any session.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** none

The preference went with the name. The old file said "WebFetch (not `curl`/`wget`)"; the new one says nothing about fetching. The rule is still in `guides/sandbox-tool-map.md`.

**Evidence:** b73ac8a7 `global-instructions/CLAUDE.md:322-333`; `global-instructions/CLAUDE.md:138-144`

---

## Claim 4: "Both commands should produce no output when the guide is in sync"

**Location:** `guides/skill-trigger-guide.md:207`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the second command. Does not establish that any automated gate runs it.
**Replicate verdicts:** r1=Stale · r2=Stale · r3=—
**Replicate annotations:** r1: "The first command already printed 12 missing skills before this branch"

The new bullet names `code-simplifier`, a plugin, and the guide's second command expects each such name in `skills/`. It prints nothing on main's copy and `code-simplifier` on this branch.

**Evidence:** `guides/skill-trigger-guide.md:126`; r1 `stg.log`, r2 `run3.sh`

---

## Claim 5: a "yes" taken as an option (`skills/dev-cycle/SKILL.md:876-880`)

**Location:** `docs/audiences/owner.md:265`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers this line reference only.
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** none

Those lines are about re-dispatch. The rule is at `skills/dev-cycle/SKILL.md:1442`. The error is on main too, but this branch edits the sentence.

**Evidence:** `skills/dev-cycle/SKILL.md:876-880`, `:1442`

---

## Claim 6: "the draft is about 12.5 KB"; "its first review pass is running"

**Location:** `docs/roadmap.md:44-46`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the item's size and status text.
**Replicate verdicts:** r1=Stale · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r3 noted the same lines without a verdict

The file is 13,073 bytes and pass 1 is finished. The text comes from main.

**Evidence:** `docs/roadmap.md:41-48`

---

## Claim 7: Row 98: "cut from 39 KB to under 13 KB"

**Location:** `docs/decisions/log.md:121`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the size figure only.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

It is 13,073 bytes, so "about 13 KB".

**Evidence:** `docs/decisions/log.md:121`

---

## Claim 8a: "It keeps the old section headings that other files point to by name"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:5`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers tracked files outside `docs/working/`, `docs/reviews/` and `archive/`.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r3: "Autonomous Commit Format" is also named in decision record 020

No live pointer breaks. `docs/audiences/owner.md:17-18` still names "Returning to /active" in a list of evidence read in November.

**Evidence:** `docs/audiences/owner.md:17-18`

---

## Claim 8b: Commit 24b8a144: "Headings are kept"

**Location:** `commit 24b8a144`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the commit text, which is history and needs no edit.
**Replicate verdicts:** r1=Mostly accurate · r2=Verified (compound) · r3=Mostly accurate
**Replicate annotations:** none

Seven headings are gone; those that other files point to are kept.

**Evidence:** `global-instructions/CLAUDE.md`

---

## Claim 9: "A repo's own rules still win, such as never pushing in this one"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:11`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers tracked instruction files, constraints, settings, decisions, workflows, skills and guides.
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

No file in the repo says never to push. The owner's saved note does, and `workflows/pr-prep.md:22` says "Nothing is pushed" on the local-merge path. The global file says project files "supplement" it.

**Evidence:** `workflows/pr-prep.md:22`, `global-instructions/CLAUDE.md:3`

---

## Claim 10: "unchanged except that a phrase ... is gone and another is reworded"

**Location:** `guides/owner-questions.md:3`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a line diff against old lines 235-289.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Verified
**Replicate annotations:** none

The grammar fence also gained a `text` tag. No rule text changed.

**Evidence:** `guides/owner-questions.md:3-57`

---

## Claim 11: "two notes from the decision tree joined it"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:48`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the moved section's text.
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

Two bullets and one sentence joined. "Each workflow's" became "Most workflows have", and the warning not to confuse fan-out with decomposition is gone; the guide's comparison covers it.

**Evidence:** `guides/workflow-selection.md:84-116`

---

## Claim 12: Running questions: "Moved, except" three things

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:57`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what remains in the global section.
**Replicate verdicts:** r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
**Replicate annotations:** none

Two more rules stay: run `questions.sh check` before committing an entry, and `Q-NNN: [2]` is a complete instruction.

**Evidence:** `global-instructions/CLAUDE.md:113-119`

---

## Claim 13: Choice 1's account of pushing in the old and new files

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the wording; does not judge the interim.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "does not establish whether a session may merge into the default branch locally, which neither file's mode lists mention"; the old file also listed "Pushing to remote" under /active approvals · r3: "Opening draft PRs" also implied a push

The old /away list had commits, draft PRs and judgment calls. Pushing appears in the sample confirmation.

**Evidence:** b73ac8a7 `global-instructions/CLAUDE.md:190`, `:200`, `:217-224`; `global-instructions/CLAUDE.md:103`

---

## Claim 14: Choice 2: build loops, the guide and the settings line

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:12`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the floor's path rule and that the line parses. Does not establish a full `--merge` refusal on that path.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r3: a loop can land the guide only when its brief's `Paths:` line lists it · r3: "the composition notes and plugin list became self-mergeable in the same way"

The floor refuses instruction files by name and does not match the guide. `--settings` accepts the proposed line.

**Evidence:** `scripts/lib/dev-cycle-read.sh:681-689`; `docs/dev-cycle.md:11`

---

## Claim 15: The rest of row 98, and the map's account of Q-456

**Location:** `docs/decisions/log.md:121`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the moves, the test and the baseline. Does not establish the owner's approval in session.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Q-456 was answered [1], and the baseline "loads no CLAUDE.md in either arm".

**Evidence:** `docs/working/questions-archive.md:14427`; `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:110`

---

## Claim 16: The roadmap lines this branch adds

**Location:** `docs/roadmap.md:49-50`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two Ideas and the count.
**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** r3: its own pattern gave 13

Both Ideas exist, and a simple search finds 14 of 401 archived judgment entries with no options table.

**Evidence:** `docs/roadmap.md:49-50`, `:142`, `:526`

---

## Claim 17: "Read these closely", points 1 and 3-9

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:18-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Does not establish the predicted risks.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2: "a two-option 'X vs Y' question no longer matches row 3 by itself"

Quotes, rows and comparisons match, and an entry with no options table passes `questions.sh check`.

**Evidence:** `global-instructions/CLAUDE.md:13-144`

---

## Claim 18: "Smaller changes of meaning"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:30-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the five bullets.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

All five match both texts, and the batch hook is still wired.

**Evidence:** `hooks/wiring.json:60`

---

## Claim 19: The rest of "Every section"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:40-61`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Excludes Claims 2, 3, 11 and 12.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: rows 2, 4, 5 and 9 also keep short notes in place

Line ranges, outcomes and destinations match; all 12 rows are in order; the Gloss rule is byte-identical.

**Evidence:** `global-instructions/CLAUDE.md`; `workflows/parallel-worktrees.md:56-62`

---

## Claim 20: "Other files changed" and "If it goes badly"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:65-79`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Does not test an install or a revert.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Every changed file is listed except the map itself, and the installer stages the file and its guides together.

**Evidence:** `devcontainer-config/install.sh:146`

---

## Claim 21: Changed pointers lead to the rules they name

**Location:** `skills/dev-cycle/SKILL.md:124`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the changed pointers.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r2: the installed guide exists only after the next install

Also `:134`, `:608`, `chat-synthesis.md:79`, `docs/audiences/owner.md:38`, `:52`, `:266`, `workflows/divergent-design.md:301` and `workflows/codebase-onboarding.md:360`.

**Evidence:** `guides/owner-questions.md:30-51`

---

## Claim 22: Paths, skills and scripts named in the new global file

**Location:** `global-instructions/CLAUDE.md:3-144`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Does not cover plugin installs.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: batch fan-out says to group items that share files, then that shared files mean one task; carried over from the old file

All exist and hold what is claimed. Apart from Claim 1b, no sentence contradicts another.

**Evidence:** `global-instructions/CLAUDE.md`

---

## Claim 23: Health check 13 reports one direction only, because the other "would warn on every run"

**Location:** `scripts/health-check.sh:1227-1240`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the function called directly.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

On this tree the old version names 13 skills for each file and the new one reports nothing. On a fixture the new one flags only the global file's extra skill.

**Evidence:** `scripts/health-check.sh:1112-1250`

---

## Claim 24: The new gate 13 test passes

**Location:** `test/scripts/health-check.bats:864-876`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Does not establish a pass or a failure; the full health check does.
**Replicate verdicts:** r1=— · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** none

The replicates' runs timed out or were stopped: the file's setup runs the health check, which waits for the lock the full run held.

**Evidence:** `test/scripts/health-check.bats:34`

---

## Claim 25: The size test, and "grew by about 9 KB in two months"

**Location:** `test/agents-gemini-sync.bats:122-148`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this file's tests and history.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

All six tests pass. The file was 30,343 bytes on 2026-09-11 and 39,240 on 2026-11-06.

**Evidence:** `test/agents-gemini-sync.bats:122-148`

---

## Claim 26: AGENTS.md and GEMINI.md readers "have no skill descriptions or hooks"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:68`
**Type:** Architectural
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this repo's install route.
**Replicate verdicts:** r1=— · r2=Unverifiable · r3=Unverifiable
**Replicate annotations:** none

The repo installs nothing for those agents (`README.md:134`). What those tools can load needs their own docs.

**Evidence:** `README.md:134`

---

## Claim 27: Commit 6fd504cc: "left out 12 changes of meaning. Four rules are restored"

**Location:** `commit 6fd504cc`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two counts; the rest of the three messages matches the diffs.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Unverifiable
**Replicate annotations:** none

The counts rest on pass 1's reports, which the replicates were told not to read. The diff shows restored rules.

**Evidence:** `git show 6fd504cc`

---

## Claim 28: `find`, `fd`, `sed` and others "are not on the permission allowlist"

**Location:** `global-instructions/CLAUDE.md:140`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the guide.
**Replicate verdicts:** r1=Unverifiable · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

It matches the guide's markers. The live list is on the host only.

**Evidence:** `guides/sandbox-tool-map.md:75-82`

---

## Claim 29: The other changed guides, sibling files and the profile README

**Location:** `guides/README.md:35-37`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the changed lines.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

Descriptions match the new layout, and AGENTS.md and GEMINI.md agree.

**Evidence:** `guides/cross-project-setup.md:7-9`, `guides/skill-creation.md:45-48`

---

## Submitted Claims

## Claim S1: every old "Still require user approval (regardless of mode)" item is in the new file under a sentence covering both modes

**Location:** `global-instructions/CLAUDE.md:87`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the presence of all five old items and the sentence's both-modes reach; does not establish that a session obeys it, or that a hook or permission rule enforces it.

Old, `b73ac8a7:global-instructions/CLAUDE.md:223-225`:
> **Still require user approval (regardless of mode):**
> - Force-push, `git reset --hard`, deleting branches (except `git branch -d` of a branch already merged, which git refuses for an unmerged one), dropping database tables
> - Any destructive or irreversible operation

New, `:87`:
> **In either mode, get approval first:** force-push, `git reset --hard`, dropping database tables, deleting branches (except `git branch -d` of an already merged branch, which git refuses for an unmerged one), and any other destructive or irreversible operation.

All five items and the `-d` exception survive. The sentence says "In either mode" and does not spell out the names. They are defined at `:83`: "The mode is **active** or **away**".

I looked for a later /away line that weakens it and found none. `:103` allows "push the branch you are working on (never the default branch)", which does not exempt force-push. `:104` stops "for anything irreversible not covered above".

**Evidence:** `global-instructions/CLAUDE.md:83-87`, `:99-105`; `b73ac8a7:global-instructions/CLAUDE.md:213-229`

## Claim S2: the old /active approval items, the plan gate and the design-decision gate are all in the new /active section

**Location:** `global-instructions/CLAUDE.md:89-97`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the five items under the old "Require user approval before"; does not establish that the other mode rules are unchanged (/away now names pushing explicitly, for example).

| Old (`b73ac8a7`, lines 199-203) | New |
|---|---|
| "Creating git commits" / "Pushing to remote" / "Creating or updating pull requests" | `:93` "creating commits, pushing, or creating or updating pull requests" |
| "Proceeding past plan review gates (RPI step 4)" | `:94` "passing a plan review gate (RPI step 4)" |
| "Making architectural or design decisions not covered by the plan" | `:95` "making an architectural or design decision the plan doesn't cover" |

The lead-in, `:91`, is "The user is at their desk. Also get approval before:". The both-modes no-approval list at `:85` names none of these five.

**Evidence:** `global-instructions/CLAUDE.md:85-97`; `b73ac8a7:global-instructions/CLAUDE.md:194-211`

## Claim S3: the tool-precedence sentence is followed directly by an exception for verbatim retry and disabling the sandbox, and the sandbox guide agrees

**Location:** `global-instructions/CLAUDE.md:138`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers adjacency, both parts of the exception, and agreement with the guide's rules 2 and 3; does not establish that the rest of the guide agrees with a given session's tool instructions, or that a model will put this rule above a conflicting system prompt.

`:138`:
> **Where this section disagrees with the session's own tool instructions, follow the session's.** One rule holds whatever the session's instructions say: after a sandbox or permission failure, never retry the command verbatim, and never disable the sandbox as a first resort.

`guides/sandbox-tool-map.md:19-22`:
> 2. Never retry the denied command verbatim.
> 3. Never reach for `dangerouslyDisableSandbox` as a first resort — it is for confirmed sandbox-infrastructure failures, not for routing around the denylist.

The two are compatible. The guide adds when disabling is legitimate; the global file leaves that to the guide, which it names in the next sentence.

**Evidence:** `global-instructions/CLAUDE.md:138`; `guides/sandbox-tool-map.md:16-25`

## Claim S4: the "never close by inference" rule is in both files, and they agree on the observation condition

**Location:** `global-instructions/CLAUDE.md:117`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers presence and agreement of the condition; does not establish enforcement (I did not check whether `questions.sh check` detects a wrongly closed entry).

- Global, `:117`: "Never close an entry by inference: if its closing condition names something to be observed, it stays open until someone has observed it."
- Guide, `guides/owner-questions.md:51`: "**Never close an entry by inference when its own closure criterion names an observation.** … if it asks to see something, it stays open until someone has seen it."

Trigger and release are the same in both. Read alone, the global sentence's first clause ("Never close an entry by inference") is slightly broader; its colon clause narrows it to the guide's condition.

**Evidence:** `global-instructions/CLAUDE.md:117`; `guides/owner-questions.md:51`

## Claim S5: the branch changes nothing under hooks/, nor docs/constraints.md or docs/dev-cycle.md

**Location:** `git diff main...6fd504cc`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers file content on those three paths; does not establish that the branch leaves other enforcement files alone. It does change `scripts/health-check.sh` (12 lines in the stat).

- Search: `git diff --name-only main...6fd504cc -- hooks docs/constraints.md docs/dev-cycle.md`. Count: **0**.
- `git ls-tree` shows all three paths exist at the commit, so the zero is not a mistyped path.
- The full stat lists 26 files, none of them these.

**Evidence:** paraphrased — no quote available because the claim covers absence of changes (0 results)

## Claim S6: no live pointer to a removed global heading remains in the named paths, except docs/audiences/owner.md:17-18

**Location:** `docs/audiences/owner.md:17-18`
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers pointers by heading text, anchor or topic phrase in the listed paths; does not establish anything about docs outside them (`docs/decisions/`, `docs/working/`, `archive/`), or pointers that paraphrase a removed section without using its words.

**Precise version:** no *broken* pointer remains apart from owner.md:18. Two workflow lines still name the removed "Autonomous Commit Format" heading as a format, and both still resolve.

A heading diff gives the removed set: Plugin-shipped skills, Decision-helper skills, How workflows compose, How to switch modes, Acknowledgment protocol, Returning to /active, Autonomous Commit Format. (The `Q-NNN · <short-slug>` line also goes, but it was a template inside a code fence.)

A case-insensitive search for those seven over the listed paths gave **6** hits:
- `docs/audiences/owner.md:18`, `"Returning to /active"`: the stated exception. The heading named on line 17, "Running questions document", still exists (global `:113`), so only line 18's is removed.
- `guides/skill-trigger-guide.md:119` `### Plugin-shipped skills` and `guides/workflow-selection.md:101` `## How workflows compose`: the content's new homes, not pointers.
- `guides/claude-config-security-checkup.md:81` "plugin-shipped skills auto-trigger": ordinary prose.
- `workflows/research-plan-implement.md:452`: matched only "autonomous commit". Not a pointer.
- `workflows/parallel-worktrees.md:37`: "(conventional prefixes; autonomous commit format in /away mode)".

A looser search added `workflows/pr-prep.md:212`: "`CLAUDE.md`'s autonomous-commit format asks for a `Notes:` line". This and parallel-worktrees:37 are the two qualifying lines. Both are still true, because the format is at global `:106-109` ("**Log your decisions** in the body of each autonomous commit: … `Confidence:` … `Notes:`"). A reader searching for the old heading would not find it.

A search for `#anchor` links to the removed headings gave **0**.

**Evidence:** `workflows/pr-prep.md:212-213`, `workflows/parallel-worktrees.md:37`, `docs/audiences/owner.md:17-18`, `global-instructions/CLAUDE.md:106-109`

## Claim S7: no workflow or skill tells a session to push to the default branch

**Location:** `workflows/`, `skills/`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers text in `workflows/` and `skills/` at this commit, and literal `git push` commands in `scripts/` and `patterns/`; does not establish that no session will do it (a generic "push the branch" run while on `main` would), nor cover the host-only `cc-push` tool in `guides/cc-isolated-usage.md:32-38`.

Search: `git grep -niE '\bpush(es|ed|ing)?\b' 6fd504cc -- workflows skills`. Count: **50 lines**, all reviewed. None names `main`, `master` or the default branch as a push target. A separate search for `origin main`, `origin master`, `origin HEAD` and `gh pr merge` across skills, workflows, guides, patterns, scripts and hooks found one hit, a fetch (`workflows/pr-prep.md:49`).

Literal `git push` occurs on 7 lines, all in `workflows/branch-strategy.md`:
- `:98` and `:331` push `feat/my-feature` and `dev-refresh-<YYYY-MM-DD>`
- `:122` and `:433` delete a merged feature branch on the remote
- `:182`, `:186` and `:351` force-push `dev`, which `:187` calls a "**gated operation requiring explicit human approval**"

Nearest candidates for a counterexample:
- `workflows/pr-prep.md:26` merges into `main` with `git checkout main && git merge --no-ff`, but that path says "Nothing is pushed" (`:22`).
- `workflows/pr-prep.md:141` "Push the branch and open a draft PR" and `:314` "push the rebased branch" mean the feature branch.
- `skills/pr-prep/SKILL.md:15` "Merging into `main`, pushing, and opening a PR follow the Operating Modes approval rules" defers to the global file and is not an instruction to push `main`.

**Evidence:** `workflows/branch-strategy.md:94-98,122,182-187,331,351,433`; `workflows/pr-prep.md:22-28,141,314`; `skills/pr-prep/SKILL.md:15`

## Claim S8: no script or test reads the removed health-check line

**Location:** `scripts/health-check.sh:1227-1241`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consumers in `scripts/`, `test/` and `hooks/` at this commit; does not establish that no person or agent relied on the warning, nor whether dropping it was a good choice.

The branch removes `warn "Skills referenced in $sibling but not $GLOBAL_MD: …"` and its `divergence` increment.

- `git grep 'Skills referenced in'` over the whole tree finds 5 files: `scripts/health-check.sh` (only the kept opposite direction, `:1237`) and four old reports in `docs/reviews/`. In scripts, tests and hooks the only hit is that emitting line; readers: **0**.
- `test/scripts/health-check.bats:873-874` match the kept direction ("but not AGENTS.md: only-global", "but not GEMINI.md: only-global"). `:875` asserts the removed direction is absent: `[[ "$output" != *"only-sibling"* ]]`.
- Tests at `:493` and `:1012` match "In AGENTS.md / GEMINI.md but not global-instructions/CLAUDE.md: …". That is a different message, with a `✗` and about workflow files, and it is not removed.
- The `divergence` count the line fed is used only inside the same function (`:1244-1248`), whose header says "Soft warnings only" (`:1107`). No script or test reads its "divergence signal(s)" text.

I did not run the suite, as instructed.

**Evidence:** `scripts/health-check.sh:1103-1109,1227-1249`; `test/scripts/health-check.bats:493,864-876,1012`

## Claim S9: workflows/research-plan-implement.md:368 is still true: plan review gates are listed under /active only

**Location:** `workflows/research-plan-implement.md:368`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers where the global file lists plan review gates; does not establish that other steps of the RPI workflow match the new global file.

`:368`: "In /away mode and autonomous loops there is no one to approve, so the gate does not apply (global CLAUDE.md lists plan review gates under /active only)."

A case-insensitive search of the global file for `plan[- ]review gate|plan gate|RPI step 4` gives **1** hit, `:94` "passing a plan review gate (RPI step 4)", inside `### /active` (`:89-97`). Neither both-modes sentence (`:85`, `:87`) nor /away (`:99-111`) mentions a plan gate. `:85` lists writing "plans" as needing no approval, which is consistent. The workflow file is identical to its version at b73ac8a7.

**Evidence:** `workflows/research-plan-implement.md:366-368`; `global-instructions/CLAUDE.md:85-111`

## Claims Requiring Attention

### Incorrect
- **Claim 1b** (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:19`)

### Stale
- **Claim 4** (`guides/skill-trigger-guide.md:207`)
- **Claim 5** (`docs/audiences/owner.md:265`)
- **Claim 6** (`docs/roadmap.md:44-46`)

### Mostly accurate
- **Claim 2** (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:3`)
- **Claim 3** (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:61`)
- **Claim 7** (`docs/decisions/log.md:121`)
- **Claim 8a** (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:5`)
- **Claim 8b** (`commit 24b8a144`)
- **Claim 9** (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:11`)
- **Claim 10** (`guides/owner-questions.md:3`)
- **Claim 11** (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:48`)
- **Claim 12** (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:57`)

### Unverifiable
- **Claim 24** (`test/scripts/health-check.bats:864-876`)
- **Claim 26** (`docs/working/rule-map-2026-12-25-slim-global-instructions.md:68`)
- **Claim 27** (`commit 6fd504cc`)
- **Claim 28** (`global-instructions/CLAUDE.md:140`)

## Escalations

- `docs/working/rule-map-2026-12-25-slim-global-instructions.md:19`, `global-instructions/CLAUDE.md:7` (Claim 1b), raised by r1, r2 and r3, addressee `orchestrator`: the owner reads the map in place of the diff, and it presents a change in how questions are routed as already implied.
- `test/scripts/health-check.bats:864` (Claim 24), raised by r1, r2 and r3, addressee `orchestrator`: confirm the new test from the full health check.

## Verdict stability

31 claims; the reporting replicates agreed on 23 and disagreed on 8 (74% agreement).

- Claim 1b: r1=Mostly accurate (compound) · r2=Mostly accurate (compound) · r3=Incorrect
- Claim 3: r1=Mostly accurate · r2=Mostly accurate · r3=Verified (compound)
- Claim 8a: r1=Verified · r2=Mostly accurate · r3=Mostly accurate
- Claim 8b: r1=Mostly accurate · r2=Verified (compound) · r3=Mostly accurate
- Claim 10: r1=Mostly accurate · r2=Mostly accurate · r3=Verified
- Claim 11: r1=Verified (compound) · r2=Mostly accurate · r3=Mostly accurate
- Claim 12: r1=Verified (compound) · r2=Mostly accurate · r3=Verified (compound)
- Claim 27: r1=Verified · r2=Verified · r3=Unverifiable

## Goal-Alignment Note
- Success criterion: verdict every checkable claim in the map, row 98, the changed guides, comments and commit messages, and list any old rule whose change is not disclosed.
- Answered: yes
- Out of scope: whether the cuts are wise; `docs/reviews/`
- Escalate: Claims 1b and 24, above
