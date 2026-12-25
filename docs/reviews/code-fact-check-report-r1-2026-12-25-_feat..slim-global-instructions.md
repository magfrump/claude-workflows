Commit: 6fd504cc

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-slim-global (claude-workflows)
**Scope:** `git diff main...HEAD` without `docs/reviews/`; old file read whole at b73ac8a7
**Checked:** 2026-12-25
**Total claims checked:** 23
**Summary:** 14 verified, 5 mostly accurate, 3 stale, 0 incorrect, 1 unverifiable

HEAD was 6fd504cc and the tree was clean before and after. I compared every old rule with the new file and the map. No kept approval, stop or debugging rule is lost. The map's account is accurate except for the points in Claims 1, 2 and 3.

**Process note for the orchestrator.** I ran `bats -f 'gate 13' test/scripts/health-check.bats`. That file's `setup_file` runs the whole health check, which the brief said not to do. It ran from about 10:08 to 10:16 UTC alongside yours, and I killed its 10 processes by PID. If your run shows lock waits or load failures in that window, this is a likely cause. I checked Claim 11 by calling the function directly instead.

"Scratch" below is /tmp/claude-1000/s/981769693536/scratchpad/slim-review/f/r1/.

---

## Claim 1: Map, point 2: "The old file implied this by saying 'non-trivial tasks'"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:19`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether the old text implied both halves of the added sentence; does not establish how sessions will behave.

This is the most important item for the owner.

- **Small edits:** the claim holds. Old line 7 reads "When facing non-trivial tasks, select the right workflow".
- **Questions:** it holds only for trivial ones. The new sentence has no such limit: "Answer a question directly" (`global-instructions/CLAUDE.md:7`).
- **The old table sent real questions to workflows:**
  - Row 4: `"why does", "what's causing"`, with the example "Why is latency spiking only on Tuesdays?" (old line 24).
  - Row 8: "Can we use WebSockets for real-time sync here?" (old line 28).
  - Row 3: "Should we use Postgres or DynamoDB for this?" (old line 23).
- **The new file still has rows 3, 4 and 8.** Row 8 is itself worded as a question: `A feasibility question: "can this work?"`. Read cold, line 7 and those rows disagree.
- **The map's stated risk covers only size:** "a session calls something small that isn't".

Precise version: limit line 7 to a simple question, or one no row matches. Otherwise, add to the map's risk that "why", "can this work" and "X or Y" questions may skip rows 3, 4 and 8.

**Evidence:** `global-instructions/CLAUDE.md:7`, `:17-22`; b73ac8a7 `global-instructions/CLAUDE.md:7`, `:23-28`

---

## Claim 2: The map lists the old file's rules and where each one went (completeness)

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:3`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers every rule in old lines 1-333 against the new file, the guides and the map; does not establish that sessions open the guides.

All sections and their old line ranges are right. Three small changes are not disclosed:

1. **"WebFetch (not `curl`/`wget`)" is gone as a rule.** The map says only "Dropped: naming the Glob, Grep and WebFetch tools" (`:65`), which reads as a naming change. The new bullet covers only "read, edit and write tools" (`global-instructions/CLAUDE.md:141`). The preference survives in `guides/sandbox-tool-map.md:42`.
2. **Review Artifacts is wider.** Old: "for writing-review outputs", naming the `fact-check`, critic and `draft-review` outputs. New: "for fact-checks, critiques and review rubrics" (`:71`), which also takes in code reviews. The map says "Shortened".
3. **Row 2's recognition cues are gone from its trigger column:** "a batch of end-user feedback, a bug list, a 'few things:' enumeration, a numbered/bulleted list of asks". Point 1 lists keyword cuts for rows 3, 4, 5, 9, 10 and 12, but not row 2. The table's general "Examples, keywords and notes dropped" covers it loosely.

**Evidence:** b73ac8a7 `global-instructions/CLAUDE.md:22`, `:148-154`, `:322-333`; map `:18`, `:45`, `:65`

---

## Claim 3: Map: plugin list moved to `guides/skill-trigger-guide.md`; the guide's own check "should produce no output when the guide is in sync"

**Location:** `guides/skill-trigger-guide.md:126`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the guide's second self-check command before and after this branch; does not establish that any automated gate runs it (I found none).

The move is real and complete. But the new bullet writes `code-simplifier` in backticks, and the guide's second command expects each such name to exist in `skills/`.

- On main's copy the second command prints nothing. On this branch it prints `REFERENCED but not in skills/: code-simplifier`.
- The first command already printed 12 missing skills before this branch, so "both commands" was already untrue.

Command: the guide's second loop, run on both copies in the worktree at 2026-12-25 10:16 UTC (exit code not captured separately).

**Evidence:** Scratch `stg.log`; `guides/skill-trigger-guide.md:126`, plus the "Health-Check Validation" section

---

## Claim 4: owner.md: 'a "yes" taken as an option (`skills/dev-cycle/SKILL.md:876-880`)'

**Location:** `docs/audiences/owner.md:265`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers this line reference only; the neighbouring pointers to `guides/owner-questions.md` are Verified in Claim 14.

Lines 876-880 are about re-dispatching briefs: "the brief is still open and no subagent of this session runs it, step 10 re-dispatches it". The rule is now at `skills/dev-cycle/SKILL.md:1440-1443`: `never inferred from "yes" or from which entry is open`. The reference was already wrong on main, but this branch edits the same sentence.

**Evidence:** `skills/dev-cycle/SKILL.md:876-880`, `:1440-1443`

---

## Claim 5: Roadmap: "the draft is about 12.5 KB"; "(4c6fcff7); its first review pass is running"

**Location:** `docs/roadmap.md:44-46`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the item's size and status text; the two lines this branch adds are Verified in Claim 13.

Pass 1 has finished, the head is 6fd504cc, and the file is 13,073 bytes. These lines come from main, not this branch, so updating them at merge is enough.

**Evidence:** `docs/roadmap.md:41-48`; Scratch `a.sh` output

---

## Claim 6: Decision-log row 98: "cut from 39 KB to under 13 KB"

**Location:** `docs/decisions/log.md:121`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the size figure only; the rest of row 98 is Claim 12.

The file is 13,073 bytes now, against 39,237 before. "39 KB" uses 1,000-byte units, and in those units the new file is just over 13 KB. "Under 13 KB" was true at 24b8a144 (12,600 bytes). Use "about 13 KB", as the map and `profiles/interview/README.md` do.

**Evidence:** `docs/decisions/log.md:121`; `wc -c` output

---

## Claim 7: owner-questions.md: "unchanged except that a phrase about where the text sits is gone and another is reworded"

**Location:** `guides/owner-questions.md:3`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers a line diff of old lines 235-289 against the guide's body; does not judge the moved rules.

The diff shows the two disclosed phrase changes, the Gloss bullet left out (disclosed), and a `text` tag added to the grammar fence (disclosed only in commit 4c6fcff7). Every rule moved word for word. This is trivial and needs no action unless the line is edited anyway.

**Evidence:** `guides/owner-questions.md:3-57`; b73ac8a7 `global-instructions/CLAUDE.md:235-289`

---

## Claim 8: Commit 24b8a144: "Headings are kept, so pointers from skills and scripts still resolve"

**Location:** commit 24b8a144 message
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers headings and named references in `skills/`, `workflows/`, `guides/`, `hooks/` and `scripts/` at HEAD; the commit text is history and needs no edit.

Seven old headings are gone: Plugin-shipped skills, Decision-helper skills, How workflows compose, How to switch modes, Acknowledgment protocol, Returning to /active, and Autonomous Commit Format. The map's wording, "the old section headings that other files point to by name", is the precise one, and it holds. The remaining mentions name the idea or cite evidence read at an older commit (`workflows/parallel-worktrees.md:37`, `docs/audiences/owner.md:17-18`), not a live heading (paraphrased — no quote available because the claim covers absence of matches across many files).

**Evidence:** Scratch `a.sh` and `b.sh` output

---

## Claim 9: Map, "Two choices for you", choice 1 (pushing)

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the old and new wording on pushing; does not establish whether a session may merge into the default branch locally, which neither file's mode lists mention.

The old file mentions pushing three times:

- the sample confirmation (old line 190)
- "Pushing to remote" under the /active approvals (old line 200)
- force-push (old line 224)

The /away list never names it. Two weak hints go unmentioned: listing it only under /active, and allowing "Opening draft PRs". The new text matches the map's quote (`global-instructions/CLAUDE.md:103`).

**Evidence:** b73ac8a7 `global-instructions/CLAUDE.md:190`, `:200`, `:217-224`

---

## Claim 10: Map, choice 2: build loops and `guides/owner-questions.md`, and the proposed settings line

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:12`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the gate's file-name rule and that the proposed line parses; does not establish a full `--merge` refusal on that path, which I did not run.

- **Old location:** the floor refuses instruction files by name: `INSTRUCTION_FILE='^(claude|agents?|gemini)...\.md$|^skill\.md$'` (`scripts/lib/dev-cycle-read.sh`).
- **New location:** a guide matches neither that rule nor today's `Self-merge never: workflows/`. It can self-merge when the brief's `Paths:` line lists it. The map leaves out that condition, which `docs/dev-cycle.md:20-26` states.
- **Proposed line:** in a scratch repo, `build-loop.sh --settings` (exit 0, 2026-12-25 10:12 UTC) printed `never workflows/ guides/owner-questions.md set: line 11`.

**Evidence:** Scratch `e.log`; `scripts/build-loop.sh` `srules()`; `docs/dev-cycle.md:11`

---

## Claim 11: Health-check check 13 and the new tests do what the comments, the map and row 98 say

**Location:** `scripts/health-check.sh:1227-1241`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the function on the real tree and on a fixture equivalent to the new test's, and the size tests; does not establish that the new `health-check.bats` case passes under bats, which I stopped (see the process note).

I sourced each script and called `check_md_semantic_divergence` (`h.sh`, exit 0, 2026-12-25 10:15 UTC):

- **Real tree, new script:** no divergence.
- **Real tree, old script:** two warnings, each naming 13 skills, so "it would warn on every run" is right.
- **Fixture, new script:** warns `only-global` for both sibling files and never prints `only-sibling`.

`bats test/agents-gemini-sync.bats` passed 6 of 6 (exit 0, 10:08 UTC), including the 15,000-byte limit and its failure cases. The test comment "grew by about 9 KB in two months" holds: 30,343 bytes on 2026-09-11 and 39,240 on 2026-11-06.

**Evidence:** Scratch `h.log`, `sync.log`; `test/agents-gemini-sync.bats:121-148`

---

## Claim 12: Row 98's remaining facts, and the map's account of Q-456

**Location:** `docs/decisions/log.md:121`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the baseline run, Q-456 and the moves; does not establish the owner's in-session approval, which no file can show.

- **Q-456** was answered `[1]`, "Measure first", in an entry opened 2026-12-14.
- **The baseline** had "three decisions with a planted hard constraint (dd1-dd3) and two negatives that must not route". It "loads no CLAUDE.md in either arm" (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:12`, `:110`).
- **The moves** landed where row 98 says.

**Evidence:** `docs/working/questions-archive.md:14427`; `docs/working/research-2026-12-15-no-workflow-baseline-arm.md:12`, `:110`, `:138`

---

## Claim 13: The roadmap lines this branch adds

**Location:** `docs/roadmap.md:49-50`, `:142`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two Ideas to close and the "14 of 401" count; does not cover finding D4 in the tech-debt review, which I was told not to read.

Both Ideas exist, and this branch covers them. The three "until clean" phrases are gone from the global file, and the moved composition note says "once its review loop has ended". A simple search for `**[1]` finds 14 of 401 archived `you: judgment` entries without it (`g.sh`, 2026-12-25 10:13 UTC; exit code not captured).

**Evidence:** Scratch `g.log`; `docs/roadmap.md:526`

---

## Claim 14: Changed pointers lead to the rule they name

**Location:** `skills/dev-cycle/SKILL.md:124`, `:134`, `:608`; `skills/code-review/references/chat-synthesis.md:79`; `docs/audiences/owner.md:38`, `:52`, `:266`; `workflows/divergent-design.md:301`; `workflows/codebase-onboarding.md:360`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each changed pointer's target file and quoted rule; the unchanged line reference in owner.md is Claim 4. The installed `~/.claude/guides/owner-questions.md` exists only after the next image install.

Each quoted name is in `guides/owner-questions.md`: "Answering costs one line" (`:42`), "One judgment per entry" (`:49`), "Never close an entry by inference" (`:51`) and "collect into a single paste" (`:39`). chat-synthesis uses `you: judgment` and `you: terminal` from the guide plus its own `agent`, as it now says.

**Evidence:** `guides/owner-questions.md:39-51`; `skills/code-review/references/chat-synthesis.md:76-90`

---

## Claim 15: Map, "Read these closely", points 1 and 3-9

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:18-26`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers old and new wording for each point (row 2's cues are in Claim 2); does not establish the predicted risks.

- **Point 3:** all seven decision-helper skills are in the trigger guide.
- **Point 4:** a `you: judgment` entry with no options table passes `questions.sh check` (exit 0, scratch repo, 2026-12-25 10:13 UTC), as the map says.
- **Point 6:** the approval items are the same.
- **Points 1, 5, 7, 8 and 9:** they match both texts.

**Evidence:** Scratch `g.log`; `global-instructions/CLAUDE.md:23`, `:57`, `:67`, `:75`, `:87`, `:117`, `:138`

---

## Claim 16: Map, "Smaller changes of meaning"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:30-34`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all five bullets; the additions I suggest are in Claim 2.

All five match. The batch hook is still wired (`hooks/wiring.json:60`), and its text points to "Batch fan-out", which still exists. The tool map already had `deny-prefix: sed`.

**Evidence:** `hooks/wiring.json:60`; `guides/sandbox-tool-map.md:77`

---

## Claim 17: Map, "Every section"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:38-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every row's line range, outcome and stated destination, except the two gaps in Claim 2 (WebFetch, Review Artifacts).

- All 12 table rows are kept in order.
- The Gloss rule is byte-identical.
- The notes said to be in `guides/workflow-selection.md` are there.
- `workflows/parallel-worktrees.md` holds the rest of the batch procedure.
- The review loop does have exits other than a clean pass (`workflows/review-fix-loop.md:61-69`).
- The scaffolding audit does call the "1-2 hours" rule obsolete.

**Evidence:** `guides/workflow-selection.md:101-115`; `workflows/review-fix-loop.md:61-69`; `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:12`, `:47`

---

## Claim 18: Map, "Other files changed" and "If it goes badly"

**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:69-85`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the file list against `git diff --stat` and the install route; does not establish that a revert would apply cleanly later.

Every changed file is listed except the map itself. `install.sh` stages `global-instructions/CLAUDE.md` and `guides` together, both for the image and for the host target, so the file and its guides arrive in the same install.

**Evidence:** `devcontainer-config/install.sh:146`, `:843`

---

## Claim 19: Paths, skills and scripts named by the new global file and changed guides

**Location:** `global-instructions/CLAUDE.md:3-144`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers existence and the described content; does not cover plugin installation in other projects.

Every named guide, workflow, skill and script exists and holds what is claimed. "Most workflows have a 'When to pivot' section" is right: 6 of 10 do. RPI step 4 is the plan review, and step 7 is "Verify and loop".

**Evidence:** Scratch `b.sh` output (no `MISSING` line)

---

## Claim 20: The new global file read cold

**Location:** `global-instructions/CLAUDE.md:1-144`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers contradictions between sentences, except the "answer a question directly" conflict in Claim 1; does not establish how a model will weigh them.

I found no other contradiction. The approval list, the /active additions and the /away stop rules fit together. The sandbox rule is now clearly outside "follow the session's". The closing-by-inference sentence states its condition.

**Evidence:** `global-instructions/CLAUDE.md:83-119`, `:138`

---

## Claim 21: Other guide, sibling-file and README edits

**Location:** `guides/README.md:35-37`; `guides/cross-project-setup.md:7-9`; `guides/skill-creation.md:46-48`; `AGENTS.md:13`, `:30`; `GEMINI.md:13`, `:30`; `profiles/interview/README.md:10`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the changed lines; does not cover unchanged text around them.

The descriptions match the new layout, the template row matches the new two-column table, and AGENTS.md and GEMINI.md stay in sync.

**Evidence:** the files above; Scratch `sync.log`

---

## Claim 22: Commit messages 4c6fcff7 and 6fd504cc

**Location:** commits 4c6fcff7, 6fd504cc
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the described edits; the count of 12 omissions rests on the brief, because pass 1's reports were off limits.

- **Fence tag:** the paste check fails the 24b8a144 copy with "not classed (tag: none)" (exit 2, about 10:16 UTC) and no longer reports that on the current copy. The current copy also exits 2, but only because the scratch folder held no shell block.
- **Workflow names:** AGENTS.md and GEMINI.md do leave out `review-fix-loop.md`, and `check_md_consistency` passes.
- **"Four rules are restored":** this fits the diff if it counts pushing, row 12's "The user asks for", the tooling search however the task came in, and the full-review check.

**Evidence:** Scratch `pg.log`, `pg2.log`, `h.log`; `git show 6fd504cc`

---

## Claim 23: "`find`, `fd`, `sed`, `wsl`, `hyperfine` and `terraform plan` are not on the permission allowlist"

**Location:** `global-instructions/CLAUDE.md:140`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the guide's markers; does not establish the live host setting.

It matches the `deny-prefix` lines at `guides/sandbox-tool-map.md:75-82`. The live list is only on the host: "The allow list lives only on the host" (`test/sandbox-tool-map-drift.bats`). This sandbox's settings file has no allow list. To verify, run that test on the host with `REQUIRE_LIVE_SETTINGS=1`.

**Evidence:** `guides/sandbox-tool-map.md:75-82`; `test/sandbox-tool-map-drift.bats`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- **Claim 3** (`guides/skill-trigger-guide.md:126`): the new `code-simplifier` bullet makes the guide's own second check print a false mismatch.
- **Claim 4** (`docs/audiences/owner.md:265`): point to `skills/dev-cycle/SKILL.md:1440-1443`, not `876-880`. The error predates this branch.
- **Claim 5** (`docs/roadmap.md:44-46`): the size and "first review pass is running" are out of date. The text comes from main.

### Mostly Accurate
- **Claim 1** (map `:19`, global file `:7`): the old file did not imply answering every question directly, and rows 3, 4 and 8 still route questions. Limit the sentence or disclose the risk.
- **Claim 2** (map `:18`, `:45`, `:65`): add the WebFetch-over-curl rule, the wider Review Artifacts scope and row 2's dropped cues.
- **Claim 6** (`docs/decisions/log.md:121`): "under 13 KB" should be "about 13 KB" (13,073 bytes).
- **Claim 7** (`guides/owner-questions.md:3`): the fence tag is a third, trivial change.
- **Claim 8** (commit 24b8a144): only the headings other files point to were kept. No edit needed.

### Unverifiable
- **Claim 23** (`global-instructions/CLAUDE.md:140`): needs a host run of the allowlist drift test.

## Goal-Alignment Note
- **Success criterion restated:** verdict every checkable claim in the map, row 98, the changed guides, comments and commit messages, and list any old rule whose change is not disclosed.
- **Answered:** yes, for all seven items in the brief. The undisclosed changes are the three in Claim 2, plus the under-described one in Claim 1.
- **Out of scope:** whether dropping the workflow nudges is wise; the reports under `docs/reviews/`; finding D4 in the tech-debt review.
- **Escalate:** Claim 1. The owner reads the map in place of the diff, and it presents a real change in how questions are routed as already implied. Also, your own run needs to confirm that the new `health-check.bats` case passes, because I stopped mine.
- **Separate observation:** `build-loop.sh --settings` says the `Reader roots` and `Reader homes` lines in `docs/dev-cycle.md` are no longer read and can be deleted, while that file still describes them as in use. This is not from this branch.
