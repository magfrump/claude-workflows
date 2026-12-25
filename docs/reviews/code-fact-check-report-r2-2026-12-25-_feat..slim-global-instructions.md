Commit: 6fd504cc

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-slim-global (feat/slim-global-instructions)
**Scope:** `git diff main...HEAD` without `docs/reviews/`. The old global file was read rule by rule; it is byte-identical to main's copy and to b73ac8a7.
**Checked:** 2026-12-25
**Total claims checked:** 26
**Summary:** 14 verified, 8 mostly accurate, 2 stale, 0 incorrect, 2 unverifiable

HEAD is 6fd504cc. No claim is Incorrect. The one that matters most to the owner is **Claim 10**: the map understates what "Answer a question directly" changes. Claims 20, 16 and 8 are next.

Below, "map" is `docs/working/rule-map-2026-12-25-slim-global-instructions.md`, "old" is `b73ac8a7:global-instructions/CLAUDE.md`, and "new" is `global-instructions/CLAUDE.md`. Executed output is in `/tmp/claude-1000/s/981769693536/scratchpad/slim-review/f/r2/` (called R2) or in this report. It was not written to `docs/reviews/execution-logs/`, because the brief forbids editing the worktree.

## Rules whose change the map does not disclose, or discloses only in part

1. **Questions are now exempt from the routing table** (Claim 10). Old rows 3, 4 and 8 routed certain questions to workflows.
2. **"WebFetch (not `curl`/`wget`)" is gone as a rule** (Claim 16). The map says only that the tool names were dropped.
3. **Smaller edits to the composition notes** (Claim 14).

Every other old rule is kept, moved to the place the map names, or listed in the map. Dropped explanatory asides ("small commits are cheap", the critic names under Review Artifacts, the `.tsx`/Tailwind examples in the UI row) are covered by "shortened".

---

## Claim 1: "for agents that have no skill descriptions or hooks"

**Location:** map:68; also `docs/decisions/log.md:121` and the comment in `scripts/health-check.sh` check 13
**Type:** Architectural
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this repo's install route; does not establish what Gemini CLI, Codex or other tools can load today.

The repo ships no install for those agents: "No install recipe ships for it (decision 037)" (`README.md:134`). So they don't get this repo's skill descriptions from it. As a general statement about those tools, it needs their current docs.

**Evidence:** `README.md:134`, `docs/decisions/037-bare-host-copy-install.md:36`

---

## Claim 2: Changed pointers in the owner profile lead to the named rules

**Location:** `docs/audiences/owner.md:53`, `:62-66`, `:265-266`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three changed pointers; does not cover the older line reference in Claim 3.

`guides/owner-questions.md` holds "**Answering costs one line.**", "**The options table is the format, not a suggestion**" (`:30`) and "**Never close an entry by inference…**". "Gloss every reference" is at new:119.

**Evidence:** `guides/owner-questions.md:30-51`, `global-instructions/CLAUDE.md:119`

---

## Claim 3: "a 'yes' taken as an option (`skills/dev-cycle/SKILL.md:876-880`)"

**Location:** `docs/audiences/owner.md:265`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers this line reference; does not cover the profile's other line references.

Lines 876-880 are now about re-dispatch: "the brief is still open and no subagent of this session runs it, step 10 re-dispatches it". The rule is at `:1442`: `never inferred from "yes"`. Main has the same drift, so this branch did not cause it. It did edit the same sentence.

**Evidence:** `skills/dev-cycle/SKILL.md:876-880`, `:1442`

---

## Claim 4: "cut from 39 KB to under 13 KB"

**Location:** `docs/decisions/log.md:121`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers byte counts at this commit; does not cover token counts.

The file is 13,073 bytes. It was 12,600 at 24b8a144, so that commit's "under 13 KB" was right then. By the units that make 39,237 bytes "39 KB", it is now just over 13. "About 13 KB", as in the map, is right.

Command: `wc -c global-instructions/CLAUDE.md`, cwd the worktree, exit 0, about 02:08 -0800.

**Evidence:** `global-instructions/CLAUDE.md`; R2 `run.sh` and `run2.sh`

---

## Claim 5: The rest of decision-log row 98

**Location:** `docs/decisions/log.md:121`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers where the rules moved, the 15,000-byte test, the 2026-12-09 idea, and what Q-456's baseline covered; does not cover Claims 1 and 4, or whether the exception was approved in session.

The baseline ran three decisions and two negatives with "decision tree and hooks not loaded in either arm" (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md:133`). The archive reads `Q-456: [1]`, and option [1] is "Measure first".

**Evidence:** `docs/working/questions-archive.md:14427-14446`, `docs/roadmap.md:141`

---

## Claim 6: "It keeps the old section headings that other files point to by name"

**Location:** map:5
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers live files outside `docs/working/`, `docs/reviews/` and `archive/`; does not cover those folders.

One live file still names a removed heading: the global file's "Returning to /active" (`docs/audiences/owner.md:17-18`). It is a list of evidence read in November, so nobody following an instruction is misled. The old composition heading's one live pointer was updated in `workflows/codebase-onboarding.md:360`.

**Evidence:** `docs/audiences/owner.md:17-18`; heading comparison by R2 `cmp.py`

---

## Claim 7: Choice 1's account of pushing in the old and new files

**Location:** map:11
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the old wording and the interim; does not cover the closing sentence (Claim 8).

The old /away list had commits, draft PRs and judgment calls, and no push. The only mention was the sample "I will commit and push autonomously after each completed step". The new text is "push the branch you are working on (never the default branch)" (new:103).

**Evidence:** old:186-233, new:101-103

---

## Claim 8: "A repo's own rules still win, such as never pushing in this one."

**Location:** map:11
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers rules written in the repo; does not cover the owner's private memory notes beyond noting that one exists.

I found no never-push rule in this repo's `CLAUDE.md`, `docs/constraints.md`, `docs/dev-cycle.md`, `docs/decisions/` or `docs/thoughts/` (paraphrased — no quote available because the claim covers absence of text). The rule is in the owner's auto-memory ("never push or open PRs for /workspace"). The nearest repo text is `workflows/pr-prep.md:22`, on the local-merge path: "Nothing is pushed and no PR is opened".

The new global file says project files "supplement" it (new:3), not that they win. More precise: "your saved note never to push from this repo still applies; no file in the repo says it."

**Evidence:** `workflows/pr-prep.md:22`, `global-instructions/CLAUDE.md:3`

---

## Claim 9: Choice 2, build loops and `guides/owner-questions.md`

**Location:** map:12
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the floor's path rule, the gate-code pattern and the settings-line grammar; does not run a full `build-loop.sh --merge`.

- The floor's path rule refuses `global-instructions/claude.md` as an instruction file, and does not refuse `guides/owner-questions.md`, which is not gate code either.
- The current line is `Self-merge never: workflows/` (`docs/dev-cycle.md:11`).
- The proposed line passes the script's own parser: `why=[] n=2 workflows/ guides/owner-questions.md`.

Command: `bash R2/run2.sh`, cwd the worktree, exit 0, between 02:08 and 02:12 -0800.

**Evidence:** `scripts/lib/dev-cycle-read.sh:689`, `scripts/build-loop.sh:1161-1195`; R2 `glob.sh`, `floor.sh`

---

## Claim 10: "The old file implied this by saying 'non-trivial tasks'."

**Location:** map:19 (point 2), about new:7
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what the old text implied for small edits and for questions; does not establish how sessions will behave.

It holds for small edits and simple questions. It does not hold for the questions that old rows 3, 4 and 8 sent to workflows, with these examples:

- "Should we use Postgres or DynamoDB for this?" (row 3)
- "Why is latency spiking only on Tuesdays?" (row 4)
- "Can we use WebSockets for real-time sync here?" (row 8)

The new file says "Answer a question directly" just above a table that keeps those rows, and row 8 still reads `A feasibility question: "can this work?"`. Read cold, the sentence and the rows conflict, and a session could skip divergent design or a spike because the user asked a question. The map's stated risk, "a session calls something small that isn't", does not cover this.

A precise version of the rule would exempt a question that no row matches. Otherwise the map should name this risk.

**Evidence:** new:7, new:17-22; old:23-28

---

## Claim 11: "Read these closely", points 1 and 3-9

**Location:** map:18, map:20-26
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the quotes, row numbers and old/new comparisons; does not cover the predicted risks, or point 4's sentence on `questions.sh` (Claim 12).

All quotes match. `guides/skill-trigger-guide.md` covers all seven decision-helper skills. The approval items are the same set. A nuance on point 1: the old keywords were alternative triggers ("or keywords"), so a two-option "X vs Y" question no longer matches row 3 by itself.

**Evidence:** old:22-32, 101-113, 140-144, 156-167, 213-233; new:13-26, 55-59, 65-75, 83-105, 136-144

---

## Claim 12: "`questions.sh check` catches grammar mistakes, not a weak question or a missing options table"

**Location:** map:21
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a `you: judgment` entry with no table; does not test each grammar error.

A fixture entry with one bare question and no table passed: "✓ questions: structure valid, indexes current", check rc=0.

Command: `bash R2/run3.sh`, which runs `questions.sh check` in a throwaway repo under R2, exit 0, 02:12 -0800.

**Evidence:** `scripts/questions.sh`; R2 `run3.sh`

---

## Claim 13: "Smaller changes of meaning", and the "Every section" rows not listed separately

**Location:** map:30-34, map:40-61
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers line ranges, outcomes and named destinations; does not cover rows 48, 57 and 61 (Claims 14-16).

- All line ranges match the old headings.
- The batch hook is still wired (`hooks/wiring.json:60`).
- `guides/sandbox-tool-map.md` has `deny-prefix: sed`.
- `workflows/parallel-worktrees.md` holds the rest of the fan-out procedure.
- `guides/debugging-examples.md` has a good/bad hypothesis pair.
- The scaffolding audit does call the "1-2 hours" rule obsolete.

**Evidence:** `hooks/wiring.json:60`, `workflows/parallel-worktrees.md:9-62`, `guides/debugging-examples.md`, `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:12`

---

## Claim 14: "with small edits: a batch item merges 'once its review loop has ended', not 'when clean'; two notes from the decision tree joined it"

**Location:** map:48
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the moved section's text; does not establish that the edits change outcomes.

Three notes joined, not two: "Inside Divergent Design", "RPI → its own verify step", and "This is the most common composition". Also unlisted:

- "Each workflow's 'When to pivot'" became "Most workflows have" one. That is correct: 6 of 10 do.
- The warning not to confuse fan-out with task decomposition is gone from this section. The guide's own comparison covers it.

**Evidence:** `guides/workflow-selection.md:101-115`, old:115-127

---

## Claim 15: Running questions "Moved, except" three things

**Location:** map:57
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what remains in the global section; does not cover the guide's text (Claim 19).

Two more rules also stay: "Run `~/.claude/scripts/questions.sh check` before committing an entry" and "When the user writes `Q-NNN: [2]`, that is a complete instruction" (new:117). This is harmless, since more was kept than stated. The Gloss line is byte-identical (R2 `cmp.py`: `gloss same True`).

**Evidence:** new:113-119, old:235-289

---

## Claim 16: Tool Preferences, "Dropped: naming the Glob, Grep and WebFetch tools"

**Location:** map:61
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the global section's rules; does not establish network behaviour in any session.

The preference went with the name. The old file said "WebFetch (not `curl`/`wget`)". The new one prefers only "the dedicated read, edit and write tools" (new:141) and says nothing about fetching. The substitution is still in `guides/sandbox-tool-map.md`. The map should say the rule was dropped.

**Evidence:** new:138-144, old:322-333, `guides/sandbox-tool-map.md`

---

## Claim 17: "Other files changed" and "If it goes badly"

**Location:** map:65-79
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the file list against the diff and the install route; does not test an install or a revert, or cover Claim 1.

Every changed file is listed except the map itself. `install.sh` stages `global-instructions/CLAUDE.md` for the image and has a separate host target.

**Evidence:** `git diff --stat main...HEAD`, `devcontainer-config/install.sh:126-146`, `:843`

---

## Claim 18: Paths, headings, skills and scripts named in the new global file

**Location:** `global-instructions/CLAUDE.md:3-144`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers existence and stated content; does not cover the wording conflict in Claim 10, or the installed copy, which gets `guides/owner-questions.md` only at the next install.

All workflows, skills, guides and scripts exist. `skill-creator` is a plugin skill, as the guide says. Apart from Claim 10, I found no sentence that contradicts another.

**Evidence:** listings of `guides/`, `workflows/`, `skills/`; `workflows/research-plan-implement.md:465`

---

## Claim 19: "unchanged except that a phrase about where the text sits is gone and another is reworded"

**Location:** `guides/owner-questions.md:3`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a diff of the moved text against old lines 235-289; does not judge the rules.

Besides those two edits and the Gloss rule, whose absence the header states, the grammar fence gained a `text` tag. No rule text changed.

Command: `diff R2/o2.txt R2/g.txt`, run in `run2.sh`, cwd the worktree, between 02:08 and 02:12 -0800; the script exited 0.

**Evidence:** R2 `o2.txt`, `g.txt`; `guides/owner-questions.md:11`

---

## Claim 20: "Both commands should produce no output when the guide is in sync."

**Location:** `guides/skill-trigger-guide.md:207`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the second command, skills named in backticks; does not cover the first command, which I did not run.

This branch causes it. The new bullet **`code-simplifier`** (`:126`) matches the command's pattern, but it is a plugin and not in `skills/`. On HEAD the command's logic prints `code-simplifier`; on main's copy it prints nothing. The other plugin names contain a colon, so they don't match.

Writing it as `code-simplifier:code-simplifier`, or noting the exception, would fix it.

Command: the guide's loop, reproduced in `R2/run3.sh`, cwd the worktree, exit 0, 02:12 -0800.

**Evidence:** `guides/skill-trigger-guide.md:126`, `:184-207`; R2 `run3.sh`

---

## Claim 21: The other changed guides

**Location:** `guides/workflow-selection.md:51`, `:101-115`; `guides/README.md:35-37`; `guides/cross-project-setup.md:7-9`; `guides/skill-creation.md:45-48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the changed lines; does not cover the rest of these guides.

The descriptions match the new layout, and the example table row matches the new routing table's columns.

**Evidence:** new:53-57, `workflows/research-plan-implement.md:465`

---

## Claim 22: Health check 13 reports one direction only, because the other "would warn on every run"

**Location:** `scripts/health-check.sh`, check 13, part 3 comment; map:70
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `check_md_semantic_divergence` run alone with stubbed print and discovery helpers; does not cover the whole script.

On this branch's files, main's version warns about 13 skills for each sibling file, and HEAD's prints "No semantic divergence detected". On a fixture, HEAD's still flags `only-global` for both files and not `only-sibling`; main's flags both.

Command: `bash R2/run3.sh` and `bash R2/g13.sh`, each version rc=0 in `g13.sh`, 02:12 and 02:17 -0800.

**Evidence:** R2 `g13.txt`

---

## Claim 23: The new "gate 13" test in `health-check.bats` passes

**Location:** `test/scripts/health-check.bats:864-876`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers two attempts at the .bats test; does not establish a pass or a failure.

Both runs timed out with no result (exit 124, after 500 s and 110 s), with the load average near 48 while other runs were active. The assertions match what the function printed in Claim 22. The orchestrator's full suite run should settle it.

Command: `timeout 500 bats test/scripts/health-check.bats -f "gate 13"`, cwd the worktree, ended about 02:17 -0800.

**Evidence:** R2 `hc.txt`, `hc2.txt`, `g13.txt`

---

## Claim 24: Pointers in the dev-cycle skill, chat-synthesis and the two workflows

**Location:** `skills/dev-cycle/SKILL.md:124-127`, `:134`, `:608-609`; `skills/code-review/references/chat-synthesis.md:79-80`; `workflows/divergent-design.md:301`; `workflows/codebase-onboarding.md:360`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the changed pointers; does not cover other references in these files.

Each named rule is in the file it points to. The "Gloss every reference" pointer test passed, 1 of 1. Chat-synthesis uses `you: judgment`, `you: terminal` and `agent`, as it says.

Command: `timeout 300 bats test/questions-doc.bats -f "loss|rule"`, cwd the worktree, exit 0, about 02:17 -0800.

**Evidence:** `guides/owner-questions.md:30-49`; R2 `qd.txt`

---

## Claim 25: The size tests, and "grew by about 9 KB in two months"

**Location:** `test/agents-gemini-sync.bats:122-148`; map:71
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this test file and the file's git history; does not establish that the suite runs before every merge.

All 6 tests passed. The file went from 30,343 bytes (2026-09-11) to 39,240 (2026-11-06).

Command: `timeout 300 bats test/agents-gemini-sync.bats`, cwd the worktree, exit 0, 02:08 -0800.

**Evidence:** R2 `sync.txt`, `run.sh`

---

## Claim 26: The three commit messages

**Location:** commits 24b8a144, 4c6fcff7, 6fd504cc
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the described file changes; does not cover pass 1's count of 12, which rules make up the "four restored", or the in-session approval.

`check_md_consistency` does fail when the three files name different workflows. The last commit's changes to the global file match its message.

**Evidence:** `scripts/health-check.sh:297-346`, `git diff 4c6fcff7 HEAD -- global-instructions/CLAUDE.md`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 20** (`guides/skill-trigger-guide.md:207`): this branch's `code-simplifier` bullet makes the guide's own sync command print output.
- **Claim 3** (`docs/audiences/owner.md:265`): `SKILL.md:876-880` should be `:1442`. Already wrong on main.

### Mostly Accurate
- **Claim 10** (map:19): the old file did not exempt the questions rows 3, 4 and 8 cover. Narrow new:7 or name the risk.
- **Claim 16** (map:61): say that the "WebFetch, not curl/wget" preference was dropped, not only the tool name.
- **Claim 8** (map:11): "never pushing in this one" is in the owner's saved notes, not in a repo file.
- **Claim 14** (map:48): three notes joined, not two, and two other edits are unlisted.
- **Claim 4** (`docs/decisions/log.md:121`): "under 13 KB" should be "about 13 KB".
- **Claim 15** (map:57): two more rules stay in the global file.
- **Claim 6** (map:5): `docs/audiences/owner.md:18` still names a removed heading.
- **Claim 19** (`guides/owner-questions.md:3`): the fence tag also changed.

### Unverifiable
- **Claim 23** (`test/scripts/health-check.bats:864`): needs a completed run; mine timed out under load.
- **Claim 1** (map:68): needs the other tools' current docs.

## Goal-Alignment Note

- **Success criterion:** verdict every checkable claim in the map, row 98, the changed guides, comments and commit messages, and list any old rule whose change is not disclosed.
- **Answered:** yes. Similar verified claims are grouped. The undisclosed or partly disclosed changes are listed at the top.
- **Out of scope:** whether the cuts are wise, the deliberately dropped nudges, and whether build loops should need review for the guide. I added nothing to the hallucination log, because no claim was a fabrication and the brief forbids edits.
- **Escalate:** Claim 10, because the owner reads the map in place of the diff and this sentence affects three routing rows. Also confirm Claim 23 from the orchestrator's suite run.
