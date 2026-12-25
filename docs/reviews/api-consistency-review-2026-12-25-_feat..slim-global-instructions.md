Commit: 6fd504cc

# API Consistency Review — feat/slim-global-instructions, pass 2

**Scope:** `git diff main...HEAD` without `docs/reviews/`; HEAD confirmed at 6fd504cc
**Date:** 2026-12-25
**Based on:** `docs/reviews/code-fact-check-report-2026-12-25-_feat..slim-global-instructions.md`

**Result:** no consumer is broken. I have five findings, none Breaking. Two are worth fixing before merge: finding 1, because the planned Claim 1b fix would expose it, and finding 2, because the skill-authoring guide contradicts the new layout.

### Baseline Conventions
- Other files cite the global file by heading or bold rule name ("Debugging defaults", "Operating Modes", "Gloss every reference"), or by decision-tree row number. They never cite it by line.
- Workflows and most skills write guide paths as `guides/X.md`. `skills/dev-cycle/SKILL.md` writes `~/.claude/guides/X.md`. The new global header (line 3) defines the bare form.
- The global file is canonical, and `guides/workflow-selection.md:5` and `guides/skill-trigger-guide.md:5` both defer to it.
- AGENTS.md and GEMINI.md mirror each other, and a test enforces it.

**What I searched**
- **Where:** `skills/`, `workflows/`, `guides/`, `hooks/`, `scripts/`, `devcontainer-config/`, `profiles/`, `AGENTS.md`, `GEMINI.md`, `README.md`, the root `CLAUDE.md` and `docs/audiences/`. For pointers to the global file I also searched `test/`, `docs/decisions/`, `docs/thoughts/`, `docs/roadmap.md`, and the live questions and watching files.
- **For what:** every old and new heading, "row N", "global instructions", "global CLAUDE", `CLAUDE.md`, the route names, "options table", "entry grammar", push wording, PR-trigger wording, "by inference", `owner-questions`, and "routing table".
- **Not searched:** other repos that install these files, which I can't see from here.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `guides/owner-questions.md` | guide file | `harness-feedback.md`, `convention-changes.md`, `doc-freshness.md` | `guides/*.md` | Consistent: kebab-case noun, indexed in the README |
| "How workflows compose" (in the guide) | heading | the same heading in the old global file | b73ac8a7 `global-instructions/CLAUDE.md` | Consistent: name kept |
| "Plugin-shipped skills" (in the guide) | heading | the same heading in the old global file | b73ac8a7 `global-instructions/CLAUDE.md` | Consistent: name kept |
| `check_size` | test helper | `check_no_imports` | `test/agents-gemini-sync.bats` | Consistent |
| "gate 13: a skill only the global file names…" | test name | "gate 13: AGENTS.md and GEMINI.md with different sections are flagged" | `test/scripts/health-check.bats:855` | Consistent |

Removed health-check output: the line `Skills referenced in <sibling> but not <global>`. I found no reader of it in `scripts/`, `test/`, `guides/` or `skills/`.

### Findings

#### 1. The planned fix for Claim 1b still leaves the direct-answer rule and the default row in conflict

**Severity:** Inconsistent
**Location:** `global-instructions/CLAUDE.md:7`, `global-instructions/CLAUDE.md:11`; `guides/workflow-selection.md:9`
**Move:** #3 Trace the consumer contract
**Confidence:** Medium
**Consumer:** every session that routes a task, and readers of the selection guide
**Legibility-target:** for-author

- The global file says "Answer a question directly, and make a small edit without a workflow". Under the table heading it then says "Take the **first** row that matches. If none does, use research-plan-implement (RPI)."
- The accepted fix limits the first sentence to questions no row matches. Those are exactly the cases the second sentence sends to RPI, so the two would give opposite instructions for the same input.
- Today "For a non-trivial task, use the table" separates them, though only by implication.
- The guide repeats the unconditional default: "if none match, default to RPI".

**Recommendation:** Fix both sentences together. For example, line 11 could read: "If none does and the task is non-trivial, use research-plan-implement (RPI)." Make the same change at `guides/workflow-selection.md:9`. The map's point 2 should describe the final pair.

#### 2. The skill-creation guide still tells authors to register every skill in the global table

**Severity:** Inconsistent
**Location:** `guides/skill-creation.md:43`
**Move:** #3 Trace the consumer contract (documentation drift)
**Confidence:** High
**Consumer:** anyone adding a skill, and the size test
**Legibility-target:** for-author

- The guide says "Register the skill in CLAUDE.md's skill routing table so it activates proactively". This branch updated the example table just below it but not the instruction.
- The new global file says the opposite for all but three skills: "Other skills trigger from their own descriptions".
- Following the guide grows the file that `test/agents-gemini-sync.bats` caps at 15,000 bytes. It also raises a health-check 13 warning unless AGENTS.md and GEMINI.md name the skill too.

**Recommendation:** Say that a skill normally triggers from its `description`, and needs a row only when it must run on a kind of diff without being asked. Such a row also goes in AGENTS.md and GEMINI.md. `guides/cross-project-setup.md:19` ("Add a routing entry…") can stay, because it is about another project's file.

#### 3. The guide the global file names for close calls has no row 12

**Severity:** Minor
**Location:** `guides/workflow-selection.md:11-54`; pointer at `global-instructions/CLAUDE.md:11`
**Move:** #7 Look for the asymmetry
**Confidence:** High
**Consumer:** sessions following "For close calls… see `guides/workflow-selection.md`"
**Legibility-target:** for-author

- The global table has 12 rows. The guide's tree covers rows 1 to 11 and then ends at "NO → research-plan-implement (the default)".
- Its "Workflow Reference" table also leaves out `dev-cycle`. "What should we work on next" therefore reaches `dev-cycle` in one tree and RPI in the other.
- The gap was there before this branch. It matters more now, because the global file sends readers there and this branch edited that tree to match row 9. The global file wins a conflict, which limits the harm.

**Recommendation:** Add a last question to the tree: "Did the user ask for a maintenance or planning pass?" → `dev-cycle` skill.

#### 4. The copyable section refers to approval rules that are not copied with it

**Severity:** Minor
**Location:** `guides/cross-project-setup.md:7`; `global-instructions/CLAUDE.md:7`
**Move:** #3 Trace the consumer contract
**Confidence:** Medium
**Consumer:** other repos that adopt option A by copying "Workflow & Skill Activation"
**Legibility-target:** for-author

- The guide tells adopters to copy only that section. It now contains "the approval rules below still apply".
- Those rules are under "Operating Modes", outside the copied section, so in the copy "below" points at nothing.
- An adopter who also has the installed global file is unaffected.

**Recommendation:** Name the section in the global file ("the approval rules in Operating Modes still apply"). In the setup guide, add that Operating Modes must be copied too, or the clause removed.

#### 5. Two rules now read differently in two places

**Severity:** Informational
**Location:** `global-instructions/CLAUDE.md:117` and `guides/owner-questions.md:51`; `global-instructions/CLAUDE.md` "Shared Thoughts" and `AGENTS.md` "Shared Thoughts"
**Move:** #7 Look for the asymmetry
**Confidence:** High
**Consumer:** agents that close entries; agents that read AGENTS.md or GEMINI.md
**Legibility-target:** for-author

- **Closing an entry:** the global file opens with an unconditional "Never close an entry by inference:" and then gives the condition. The guide builds the condition in: "Never close an entry by inference when its own closure criterion names an observation." Read alone, the global opening is stricter. The outcome matches whenever the condition applies, and the difference errs on the safe side.
- **`docs/thoughts/`:** the global file says "Read the ones that bear on your task". AGENTS.md and GEMINI.md still say "Read them at the start of a session if they exist". The map says their longer text stays, so this looks intended.

**Recommendation:** No change is needed for `docs/thoughts/`. If line 117 is edited anyway, use the guide's wording: "Never close an entry by inference when its closing condition names something to be observed".

### What Looks Good
- The headings that live pointers cite by name are kept, and row numbers are unchanged, so row citations in `workflows/parallel-worktrees.md` and `hooks/batch-feedback-routing-reminder.sh` still match.
- The four `Needs:` routes are named identically in the guide and in `chat-synthesis.md`. The latter now says plainly that `agent` is an extra label, not a questions-file route.
- The wider "ready to land" trigger matches across the global file, AGENTS.md, GEMINI.md, `workflow-selection.md` and `skills/pr-prep/SKILL.md:15`.
- The size test's failure message says what to do next.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The Claim 1b fix leaves the direct-answer rule and the RPI default in conflict | Inconsistent | `global-instructions/CLAUDE.md:7`, `:11` | Medium |
| 2 | Skill-creation guide still says to register every skill | Inconsistent | `guides/skill-creation.md:43` | High |
| 3 | The selection guide's tree lacks row 12 | Minor | `guides/workflow-selection.md:11-54` | High |
| 4 | Copied section refers to rules that are not copied | Minor | `guides/cross-project-setup.md:7` | Medium |
| 5 | Two rules worded differently in two places | Informational | `global-instructions/CLAUDE.md:117` | High |

### Overall Assessment
The branch keeps its contracts: headings, row numbers, route names and entry grammar all survive, and the moved rules have working pointers. What remains is guide text that still describes the old layout or lacks a row, plus one interaction with a planned fix. Each can be fixed in place with a sentence or two.

## Endorsement claims
These are for a fact-checker to verify.
1. **No live pointer to a removed global heading remains in the searched consumer directories.** Evidence: a search for each removed heading. The remaining hits are the two headings now in guides, and `docs/audiences/owner.md:17-18`, a list of evidence already covered by Claim 8a.
2. **The "Gloss every reference" contract holds.** Evidence: that one test in `test/questions-doc.bats` passes. It checks that the rule is defined once and that the three pointers name it.
3. **The sync, index and link tests pass on this commit.** Evidence: I ran `agents-gemini-sync` (6 of 6), `guide-index-sync` (1 of 1), `cross-reference-integrity` (1 of 1), `workflow-required-sections` (4 of 4) and `link-claude-home-wiring` (18 of 18). `sandbox-tool-map-drift` had no failures, but its 2 live-settings tests were skipped, so it says nothing about the live allowlist.
4. **No workflow or skill tells a session to push to the default branch, so the new "never the default branch" limit conflicts with none of them.** Evidence: a push search over `workflows/` and `skills/`. The hits push a feature branch, `dev` or `dev-refresh-*`, and force-pushes stay behind approval. The search output was capped at 90 lines, but it ended below that.
5. **No script or test reads the removed health-check line.** Evidence: a search for `only_sibling`, "semantic divergence" and "gate 13". Not run: the new gate 13 test (Claim 24). A direct call to the check function was refused by the Bash guard, and I did not retry it.
6. **`workflows/research-plan-implement.md:368` is still true.** It says plan review gates are listed under /active only. Evidence: "passing a plan review gate (RPI step 4)" appears only in the global file's /active list.

## Goal-Alignment Note
- **Success criterion:** a report in the skill's format whose findings have evidence, severity, consumer, fix and Legibility-target. It also lists what was searched, and says whether any consumer is broken and whether a rule reads differently in two places.
- **Answered:** yes. No consumer is broken. Two rules read differently in two places (finding 5), and the routing default would conflict with the planned fix (finding 1).
- **Out of scope:** whether the cuts are wise; `docs/reviews/` other than the fact-check; other repos' own files; items the fact-check already reported.
- **Escalate:** finding 1 to the orchestrator, because it changes how the accepted Claim 1b fix should be worded.
