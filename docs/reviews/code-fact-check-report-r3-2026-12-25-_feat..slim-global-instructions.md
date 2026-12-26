Commit: 80541c27

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-slim-global (`feat/slim-global-instructions`)
**Scope:** `git diff main...HEAD` without `docs/reviews/`, plus the old global file at b73ac8a7
**Checked:** 2026-12-25
**Total claims checked:** 20
**Summary:** 13 verified, 3 mostly accurate, 1 stale, 3 incorrect, 0 unverifiable

HEAD is 80541c27, as the brief says. "Old" means `global-instructions/CLAUDE.md` at b73ac8a7 (39,237 bytes, byte-identical to the installed copy). "Map" means `docs/working/rule-map-2026-12-25-slim-global-instructions.md`. I didn't read `docs/reviews/hallucination-patterns.md`, because my task rules out `docs/reviews/`. Captured output is in `/tmp/claude-1000/s/981769693536/scratchpad/slim-review/p3/r3/`.

**Main result:** the map is complete, with one exception that matters. It says a two-option "X or Y?" question still goes to row 3. Under the new row 3 it does not, and the map never discloses that change.

---

## Claim 1: "The headings that other files point to by name stay."

**Location:** `docs/decisions/log.md:121`; also Map:5 and the 24b8a144 message ("Headings are kept, so pointers from skills and scripts still resolve")
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers pointers in skills, workflows, guides, hooks, scripts and `docs/audiences/`; does not cover archived docs, or citations of the old file as past evidence.

The dropped headings are "Plugin-shipped skills", "Decision-helper skills", "How workflows compose", "How to switch modes", "Acknowledgment protocol", "Returning to /active" and "Autonomous Commit Format". No instruction in those directories sends a reader to one of them in the global file (paraphrased — no quote available because the claim covers an absence of matches). The nearest case, `workflows/research-plan-implement.md:452`, points to a kept heading: "the autonomous commit format (see CLAUDE.md `/away` mode)".

One name survives. `docs/audiences/owner.md:17-18` lists `the global CLAUDE.md's "Running questions document" and "Returning to /active"` under "**Evidence read:**". I read that as a record of what was consulted, not a live pointer.

**Evidence:** `docs/audiences/owner.md:10-18`, `workflows/research-plan-implement.md:452`

---

## Claim 2: Row 98's other statements

**Location:** `docs/decisions/log.md:121`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers sizes, where text moved, the size test, the baseline-run description and the Q-456 exception; does not establish that the cut is safe.

- **Size:** 39,237 to 13,176 bytes (paraphrased — no quote available because these are `wc -c` results).
- **Baseline run:** "three decisions with a planted hard constraint (dd1-dd3) and two negatives that must not route" (`docs/working/research-2026-12-15-no-workflow-baseline-arm.md`, "What exists"). It ran with "`--safe-mode` still dropping user skills, plugins and memory", so it never loaded the global file.
- **Q-456:** `Q-456: [1]` is in `docs/working/questions-archive.md:14429`, and commit a619bfa8c recorded it on 2026-12-14.

**Evidence:** `docs/working/questions-archive.md:14427-14446`, `docs/working/research-2026-12-15-no-workflow-baseline-arm.md`

---

## Claim 3: "(14 of 401 archived ones have none, by a simple pattern)"

**Location:** `docs/roadmap.md:145`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count of archived `you: judgment` entries without a table; does not establish which pattern the author used.

401 is right. I get 13, not 14, with either of two patterns: any line starting `|`, or a line starting `| Option` (paraphrased — no quote available because this is a count over the whole archive). The point holds. Precise version: "about 13 of 401".

**Evidence:** `docs/working/questions-archive.md`, `hist.sh` in the scratch directory

---

## Claim 4: The roadmap item's other statements

**Location:** `docs/roadmap.md:95-109`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two Ideas it says to close and the size; does not cover the review reports' content.

Both Ideas exist (`docs/roadmap.md:144` and `:529`). The second says "three phrases in `global-instructions/CLAUDE.md`" still say a loop runs until clean. None of the three remains in the new file (paraphrased — no quote available because the claim covers an absence).

**Evidence:** `docs/roadmap.md:144`, `docs/roadmap.md:529`

---

## Claim 5: Choice 1, how much /away may push

**Location:** Map:11-16
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the description of the old rule, the new rule and the interim; does not establish that no branch of this repo has ever been pushed.

- **Old file:** its /away list has "Opening draft PRs" and doesn't mention pushing. Its sample confirmation (old line 190) reads "I will commit and push autonomously after each completed step."
- **New file:** "(pushing the feature branch you made for one is part of that; ask before any other push)" (`global-instructions/CLAUDE.md:103`), which matches option [1].
- **"Nothing gets pushed here"** is right as a consequence of [1]. `origin/proposal/dev-cycle-attention-for-tokens` shows that a session branch has reached the remote before.

**Evidence:** `global-instructions/CLAUDE.md:89-106`, old lines 186-223

---

## Claim 6: Choice 2, build loops and `guides/owner-questions.md`

**Location:** Map:17
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the current setting, the floor on instruction files, and that the proposed line parses as valid; does not run a merge that the new line refuses.

- **Current line:** `Self-merge never: workflows/` (`docs/dev-cycle.md:11`).
- **Guides can self-merge:** the same file says "sessions here read `skills/` (beyond the floor's `SKILL.md`), `guides/` and `patterns/`" among the costs accepted, and changed paths must be "listed in the brief's `Paths:` line".
- **Global file can't:** the floor refuses instruction files, `elif isstart "$1"; then TRUTH_WHY="instr"` (`scripts/lib/dev-cycle-read.sh:1012`).
- **Proposed line parses.** In a temp repo, `build-loop.sh --settings` printed `never workflows/ guides/owner-questions.md set: line 3 of docs/dev-cycle.md`.

Provenance: `bash probe2.sh`; cwd was a fresh temp dir under the scratch directory; exit 0; 2026-12-25T10:31:24Z.

**Evidence:** `docs/dev-cycle.md:11-53`, `scripts/lib/dev-cycle-read.sh:689`, `scripts/lib/dev-cycle-read.sh:1009-1017`, `probe2.log`

---

## Claim 7a: "Questions such as "X or Y?" ... still go to their rows (3 ...)"

**Location:** Map:24
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers what the global file's row 3 matches for a two-option question; does not establish how often a session would still reach the workflow through the skill description or the hook.

Old row 3 matched on either of two conditions:

> "3+ viable approaches, **or keywords**: ... "X vs Y", "should we use X or Y"" (old line 23)

Its example was a two-option question: "Should we use Postgres or DynamoDB for this?" The new row 3 has only the first condition:

> "A design choice with 3+ viable options that differ on a tradeoff" (`global-instructions/CLAUDE.md:17`)

So "X or Y?" with two options no longer matches. The new opening rule, "Answer a question directly unless a row matches it" (`:7`), then tells the session to answer it directly.

The skill's own test agrees: "Can you name **3+ viable options that differ on a tradeoff axis**?" (`skills/divergent-design/SKILL.md`). The only remaining pulls are that skill's trigger list and `hooks/dd-routing-reminder.sh`, which still fires on `should (we|i|you) use ... or`.

This is the one rule change I found that the map doesn't disclose. Point 1 says the keyword lists are gone, but gives the risk as "a workflow gets missed more often", not that two-option questions fall outside the row. Point 2 says the opposite. Either correct the map, or widen row 3 if two-option questions are meant to match.

**Evidence:** `global-instructions/CLAUDE.md:7-17`, old line 23, `skills/divergent-design/SKILL.md:1-30`, `hooks/dd-routing-reminder.sh:36-55`

---

## Claim 7b: ""why does this happen?" and "can this work?" still go to their rows (... 4 and 8)"

**Location:** Map:24
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers rows 4 and 8 as written; does not establish that a session follows them.

Row 4 is "The goal is to explain or generate hypotheses, not to build". Row 8 is 'A feasibility question: "can this work?"' (`global-instructions/CLAUDE.md:18`, `:22`).

**Evidence:** `global-instructions/CLAUDE.md:18-22`

---

## Claim 8: The rest of "Read these closely" (points 1 and 3-9, and point 2's other sentences)

**Location:** Map:19-31
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what changed between the old and new text; does not establish the stated risks.

I compared each point with both files. The quotes are exact. The keyword lists named are the ones that existed. All seven helper skills are in `guides/skill-trigger-guide.md`. The approval items are the same set. `scripts/questions.sh` has no options-table check, as point 4 says (paraphrased — no quote available because this compares two whole files, and one part covers an absence).

**Evidence:** `global-instructions/CLAUDE.md:1-144`, old lines 5-333, `scripts/questions.sh`

---

## Claim 9: "Smaller changes of meaning", all six bullets

**Location:** Map:33-40
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each bullet's account of the old and new text; does not run the hook.

- **Hook:** still wired, `bash {{CLAUDE_DIR}}/hooks/batch-feedback-routing-reminder.sh` (`hooks/wiring.json:60`).
- **`sed`:** the tool map says "`sed` removed from allowlist (scripting surface)" (`guides/sandbox-tool-map.md:35`).
- **The other four** match the two texts (paraphrased — no quote available because each describes text that was removed).

**Evidence:** `hooks/wiring.json:60`, `guides/sandbox-tool-map.md:35`, `guides/sandbox-tool-map.md:77`

---

## Claim 10: "Moved to `guides/workflow-selection.md`, with small edits: ..."

**Location:** Map:54
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether the listed edits are all of them; does not suggest that a rule was lost.

The listed edits are right, but two are missing:
- Old: "**Each** workflow's "When to pivot" section". New: "**Most** workflows have a "When to pivot" section" (`guides/workflow-selection.md:119`). The new wording is the correct one: `branch-strategy.md`, `pr-prep.md`, `review-fix-loop.md` and `task-decomposition.md` have no such text.
- The debugging-to-RPI bullet no longer names the handoff file. It refers to the Debugging defaults instead (`:117`), which do name it.

**Evidence:** `guides/workflow-selection.md:105-119`, old lines 115-127

---

## Claim 11: The other rows of "Every section"

**Location:** Map:42-67
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a rule-by-rule pass over the old file against the new file, the guides and the map; does not list dropped rationale or examples that carry no rule.

- **Table and debugging:** all 12 rows are kept in order, and all six debugging rules are kept.
- **Batch detail:** the rest is in `workflows/parallel-worktrees.md`, sections 1-4.
- **"~1-2 hours":** the scaffolding audit's row G4 says "Drop the time claim".
- **"Gloss every reference":** the bullet is byte-identical.
- **Harness script commands:** in `guides/harness-feedback.md:26-33`.

Apart from Claim 7a, I found no rule change that the map leaves out (paraphrased — no quote available because this spans the whole old file).

**Evidence:** `workflows/parallel-worktrees.md:20-62`, `docs/working/feedback/claude-workflows audit scaffolding for weaker models.md:47`, `guides/harness-feedback.md:26-33`

---

## Claim 12: "Other files changed" and "If it goes badly"

**Location:** Map:69-85
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the file list against the diff and the two install routes; does not run an install.

Every changed file is listed, and each description matches its diff. The install claim matches the header of `devcontainer-config/install.sh`: payload baked into the image, plus "the global Claude Code files in ~/.claude for bare-host sessions" (`:7`).

**Evidence:** `devcontainer-config/install.sh:7-20`, `devcontainer-config/install.sh:141-146`

---

## Claim 13: Paths, headings, skills and scripts named by the new global file

**Location:** `global-instructions/CLAUDE.md:1-144`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each named repo file and skill exists and holds what is claimed; does not cover project-side files that may be absent, such as `docs/thoughts/`.

All named guides, workflows, skills and `scripts/questions.sh` exist. `skill-creator` comes from a plugin, not from `skills/` (paraphrased — no quote available because the claim is about file existence).

**Evidence:** `guides/`, `workflows/`, `skills/`, `scripts/questions.sh`

---

## Claim 14: "Add a routing entry to your `CLAUDE.md` skill table so it activates on the right triggers."

**Location:** `guides/cross-project-setup.md:19`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers this unchanged line in a guide the branch edits; does not cover the guide's other steps.

The branch changed the matching advice in `guides/skill-creation.md:43` to "A skill normally triggers from its `description`, so most need no entry." This line still tells every adopter to add one, and gives activation as the reason. Low severity.

**Evidence:** `guides/cross-project-setup.md:17-20`, `guides/skill-creation.md:41-49`

---

## Claim 15: "Everything below the line was moved from there on 2026-12-25, unchanged except ..."

**Location:** `guides/owner-questions.md:3`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a line diff of the guide against old lines 237-289; does not judge the rules.

The diff shows the three stated edits (fence tag, removed phrase, reworded phrase) and the absence of the "Gloss every reference" bullet, which the same paragraph explains (paraphrased — no quote available because this is a diff result).

**Evidence:** `guides/owner-questions.md:7-57`, old lines 237-289

---

## Claim 16: "Installed plugins ... ship skills ... **`code-simplifier:code-simplifier`**"

**Location:** `guides/skill-trigger-guide.md:121-126`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the installed 1.0.0 copy of this plugin; does not cover the other three plugins, whose entries I found no problem with.

This plugin ships an agent, not a skill. Its installed directory holds only `LICENSE` and `agents/code-simplifier.md` (paraphrased — no quote available because the claim is about directory layout). The name works as an agent type, but not in a Skill call. The old file had the same error under the name `code-simplifier`; this branch moved it and changed the name. Fix: say that this one is an agent, started with the Agent tool. Low severity.

**Evidence:** `guides/skill-trigger-guide.md:119-128`, `/home/node/.claude/plugins/cache/claude-plugins-official/code-simplifier/1.0.0/agents/code-simplifier.md`

---

## Claim 17: Check 13 reports only skills the global file names and a sibling doesn't; the other direction "would warn on every run"

**Location:** `scripts/health-check.sh:1227-1230`; also Map:76 and the test "gate 13: a skill only the global file names is flagged; one only the siblings name is not"
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers check 13's function on this repo and on a fixture like the test's; does not run `health-check.bats` itself, which the brief rules out.

- **New check, this repo:** "No semantic divergence detected across MD files".
- **Old check, this repo:** it warns twice, once per sibling, and names 13 skills.
- **New check, fixture:** it flags `only-global` for both siblings and never prints `only-sibling`.

Provenance: `bash gate13.sh` (2026-12-25T10:30:33Z, exit 0) and `bash probe2.sh` (2026-12-25T10:31:24Z, exit 0); cwd was a fresh temp dir under the scratch directory for each. In `gate13.log` the two old-check runs failed on a missing library, so the old-check result comes from `probe2.log`.

**Evidence:** `scripts/health-check.sh:1181-1249`, `gate13.log`, `probe2.log`

---

## Claim 18: The size test and its comment ("grew by about 9 KB in two months")

**Location:** `test/agents-gemini-sync.bats:120-145`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the limit, its failure cases and the growth figure; does not cover the rest of the suite.

All 6 tests pass, including the case at the limit, above it, and with a missing file. The file grew from 30,343 bytes (2026-09-11) to 39,240 (2026-11-06) (paraphrased — no quote available because these are sizes from git history).

Provenance: `timeout 110 bats test/agents-gemini-sync.bats`; cwd `/workspace/.worktrees/wt-slim-global`; exit 0; 2026-12-25T10:29:46Z.

**Evidence:** `test/agents-gemini-sync.bats:120-145`, `bats.log`

---

## Claim 19: The changed pointers lead to the rule they name

**Location:** `skills/dev-cycle/SKILL.md:121-135`, `:395`, `:605`; `skills/code-review/references/chat-synthesis.md:76-80`; `docs/audiences/owner.md:52-76`; `workflows/divergent-design.md:301`; `workflows/codebase-onboarding.md:360`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each target's existence and content; does not cover pointers the branch left unchanged.

Every target is in place. `docs/audiences/owner.md:75` cites `skills/dev-cycle/SKILL.md:1440-1443`, and those lines hold 'never inferred from "yes" or from which entry is open'. `chat-synthesis.md` correctly names `agent` as an addition to the guide's four routes.

**Evidence:** `guides/owner-questions.md:36-57`, `skills/dev-cycle/SKILL.md:1440-1443`

---

## Claim 20a: "Pushing in /away mode is narrowed to the feature branch made for a draft PR, which is all the old file implied."

**Location:** commit 80541c27, message body
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the clause "which is all the old file implied"; does not dispute the narrowing itself.

The old file implied more. Its sample confirmation for /away was "I will commit and push autonomously after each completed step" (old line 190). The map says this correctly (Map:11), so the owner's reading aid is right and only the commit message is wrong. If you don't want to amend, the merge commit can carry the correct account.

**Evidence:** old lines 186-190, Map:11

---

## Claim 20b: The branch's other commit-message claims

**Location:** commits 24b8a144, 4c6fcff7, 6fd504cc, 80541c27
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers claims about the resulting files; does not recount review pass 1's "12 changes of meaning".

- **"under 13 KB"** (24b8a144) was true then, at 12,600 bytes. It is 13,176 now, and later text says "about 13 KB".
- **"Rule by rule account in ..."** (24b8a144) overstates that commit's map. Later commits added omissions to it.
- **The rest checks out:** the missing dev-cycle question is added, the web-fetch preference is back, and AGENTS.md and GEMINI.md do leave out `review-fix-loop.md` (paraphrased — no quote available because this covers several commits).

No change is needed.

**Evidence:** `git log main..HEAD`, `guides/workflow-selection.md:56-58`, `global-instructions/CLAUDE.md:141`

---

## Cold read of the new global file

I found no sentence that contradicts another. Two places could be read differently from what is meant. Both were in the old file too, so they are observations, not findings:
- **Row 6 comes before row 7.** A task that spans several subsystems nearly always touches more than one file, so "first row that matches" picks row 6. The old row 7 note "Layer on top of RPI" softened this. It now survives only in `guides/workflow-selection.md:101`.
- **Row 4 is broad.** "The goal is to explain" can catch an ordinary "explain this function", which the opening line probably means to be answered directly.

## Old rules whose change is not disclosed

1. **Row 3 no longer matches two-option questions** ("X vs Y", "should we use X or Y"). The map says they still match (Claim 7a).

There are no others. Claim 10's two missing edits change wording, not rules.

## Claims Requiring Attention

### Incorrect
- **Claim 7a** (Map:24): "X or Y?" doesn't match the new row 3, which needs 3+ options. Correct the map and disclose the change, or widen the row. Fix this before the owner reads the map.
- **Claim 16** (`guides/skill-trigger-guide.md:126`): `code-simplifier` is an agent, not a skill.
- **Claim 20a** (commit 80541c27): the old file implied more pushing than the message says. The map is right.

### Stale
- **Claim 14** (`guides/cross-project-setup.md:19`): still tells every adopter to add a routing entry, against the new advice in `guides/skill-creation.md`.

### Mostly Accurate
- **Claim 3** (`docs/roadmap.md:145`): I count 13 of 401, not 14.
- **Claim 10** (Map:54): the list of edits leaves out two small ones.
- **Claim 20b** (commit messages): two early statements were overtaken by later commits. No action.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a report in the skill's format that gives a verdict on every checkable claim in the map, row 98, the changed guides, comments and commit messages, and lists any undisclosed rule change.
- **Answered:** yes, with similar Verified claims grouped. All seven items in the brief were checked, and one undisclosed rule change was found.
- **Out of scope:** the full health check and `test/scripts/health-check.bats` (the brief rules them out), a real self-merge under the proposed never line, earlier review reports, and the hallucination-pattern log.
- **Escalate:** Claim 7a. It is in the document the owner reads instead of the diff, and it tells them a routing behavior is unchanged when it isn't. Whether two-option questions should reach `divergent-design` is the owner's decision. Correcting the map is not.
