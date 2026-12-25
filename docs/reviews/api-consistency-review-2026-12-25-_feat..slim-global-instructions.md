Commit: 80541c27

# API Consistency Review — feat/slim-global-instructions, pass 3

**Scope:** `git diff main...HEAD` without `docs/reviews/`. `git diff 6fd504cc 80541c27` was read closest.
**Date:** 2026-12-25
**Based on:** `docs/reviews/code-fact-check-report-2026-12-25-_feat..slim-global-instructions.md`
**Tree:** HEAD is 80541c27. The only uncommitted changes are four fact-check reports in `docs/reviews/`.

**Answer: no consumer is broken.** There are five Minor findings and one Informational. Three concern text the newest fixes wrote or that the planned fixes will write (F1, F2, F3). The other three are neighbouring guides or missing context. None needs a structural change.

### Baseline Conventions

- **Order of authority.** The global file wins over the guides (`guides/workflow-selection.md:5`, `guides/skill-trigger-guide.md:5`).
- **How consumers name rules.** They use a heading, a bold rule name or "decision-tree row N". Examples: `hooks/batch-feedback-routing-reminder.sh:54`, `workflows/parallel-worktrees.md:7` and `:18`, and `scripts/build-loop.sh:2489`.
- **Sibling files.** AGENTS.md and GEMINI.md have identical bodies and a three-column skill table. The global file may be shorter, but may not name a skill they lack.
- **Approvals.** Workflows and skills defer to "Operating Modes" for merging, pushing and PRs (`skills/pr-prep/SKILL.md:15`, `workflows/pr-prep.md:26`).

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `guides/owner-questions.md` | guide file | `harness-feedback.md`, `sandbox-tool-map.md`, `skill-creation.md` | `guides/*.md` | Consistent, and indexed in `guides/README.md` |
| `## How workflows compose` | heading | the old global H3 of the same name | b73ac8a7 `global-instructions/CLAUDE.md:115` | Consistent: name kept |
| `### Plugin-shipped skills` | heading | the old global H3 of the same name | b73ac8a7 `global-instructions/CLAUDE.md:77` | Consistent: name kept |
| `check_size` | test helper | `check_no_imports` | `test/agents-gemini-sync.bats` | Consistent: `check_<what>` |
| `gate 13: …` | test name | `gate 14: a duplicated question id fails the gate` | `test/scripts/health-check.bats` | Consistent |

### Findings

#### F1. "Unless a row matches it" sends a quick question in a new project to onboarding

**Severity:** Minor
**Location:** `global-instructions/CLAUDE.md:7`, with `:15`
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-author
**Consumer affected:** any session in a project with no `docs/thoughts/` and no onboarding doc.

- **New text:** "Answer a question directly unless a row matches it".
- **Row 1:** "Unfamiliar codebase, or first session in a project with neither `docs/thoughts/` nor `docs/working/onboarding-*.md`". This describes the session, not the request. In such a project it matches every question, even "what does this flag do?".
- **The skill it routes to says the opposite:** "not for answering one 'where is X' question" (`skills/codebase-onboarding/SKILL.md`, "When to use").
- **The map says what is meant:** questions "still go to their rows (3, 4 and 8)".

**Recommendation:** name the rows. For example: "Answer a question directly, unless it is the kind row 3, 4 or 8 describes". Quote the new sentence in the map's point 2.

#### F2. The planned push sentence will collide with the force-push rule after a rebase

**Severity:** Minor
**Location:** `global-instructions/CLAUDE.md:103` and `:87`; `workflows/pr-prep.md:281` and `:314`
**Move:** 7 (asymmetry)
**Confidence:** High on the texts, Medium on the effect
**Legibility-target:** for-author
**Consumer affected:** an /away session on the GitHub PR path of `pr-prep`.

- The accepted fix will say that later updates to the same draft PR's branch need no approval.
- `pr-prep` rebases that branch (`git rebase -i origin/main`, `:281`), then says "push the rebased branch to trigger CI remotely" (`:314`). If the rebase rewrote pushed commits, that push has to be a force-push.
- Line 87 requires approval for a force-push in either mode. A reader could take "later updates are included" as permission.

**Recommendation:** write "later ordinary pushes to that branch are included; a force-push, for example after a rebase, still needs approval".

#### F3. The setup guide now says to copy a section that needs scripts it says to skip

**Severity:** Minor
**Location:** `guides/cross-project-setup.md:7`, against `:44`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author
**Consumer affected:** a project that adopts the workflow section by copying it.

- The newest fix adds: "The section refers to the approval rules in **Operating Modes**, so copy that section too, or remove the reference."
- Operating Modes includes "Running questions document", which says to run `~/.claude/scripts/questions.sh check` before committing an entry (`global-instructions/CLAUDE.md:117`).
- The same guide lists `scripts/` under "What to skip" (`:44`).

**Recommendation:** say to copy Operating Modes without its "Running questions document" part, unless the project also has `scripts/questions.sh`.

#### F4. Whether a skill needs a routing entry still reads differently in the guide index

**Severity:** Minor
**Location:** `guides/README.md:45`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author
**Consumer affected:** someone writing a skill who starts from the index.

- `guides/skill-creation.md:43` now says "most need no entry".
- The index describes that guide as covering "required frontmatter, prompt structure conventions, CLAUDE.md routing entry, and optional test fixtures". Only the fixtures are marked optional.
- The accepted fix for Claim 13 covers `guides/cross-project-setup.md:19`, but not this line.

**Recommendation:** change it to "when a CLAUDE.md routing entry is needed". In `cross-project-setup.md:19`, point to `skill-creation.md` section 3 instead of restating the rule.

#### F5. `branch-strategy` pushes a branch without the condition the global file now sets

**Severity:** Minor
**Location:** `workflows/branch-strategy.md:327-331` and `:398`, against `global-instructions/CLAUDE.md:103`
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis
**Consumer affected:** an /away session running an integration-branch refresh.

- **Workflow:** "Push the fresh branch as its **own ref** and open it for inspection", followed by `git push -u origin dev-refresh-<YYYY-MM-DD>`. It asks for approval only for the force-push over `dev`.
- **Global file:** ask before any push that isn't for a draft PR. The workflow doesn't say that "open it" means a draft PR.
- The old file was unclear about pushing, so this mismatch is new. The global file wins, so nothing breaks.

**Recommendation:** don't edit it now, because the owner's choice 1 decides the wording. Add it to the roadmap item's merge steps (`docs/roadmap.md:48-51`). Under [1], say "open it as a draft PR". Under [2], no edit is needed. Under [3], say to ask first.

#### F6. The planned note on two-option questions should say that two other nudges remain

**Severity:** Informational
**Location:** `docs/working/rule-map-2026-12-25-slim-global-instructions.md:24`
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-author
**Consumer affected:** the owner, reading the map.

The accepted fix will say that a two-option "X or Y?" question no longer matches row 3. That is true of the row, but two consumers still react to such a question:
- `hooks/dd-routing-reminder.sh` prints a divergent-design reminder on "vs" and on "should we use … or …", whatever the number of options.
- The skill's description lists "X vs Y" and "should we use X or Y" as triggers. Its own test then asks for 3+ options.

Without this, the note overstates how much routing is lost.

**Recommendation:** add one clause: "the reminder hook and the skill's description still react to that wording".

### Does the same rule read differently in two places?

| Rule | Result |
|---|---|
| Default row | **Consistent.** `global-instructions/CLAUDE.md:11`, `guides/workflow-selection.md:9` and `:58`, `AGENTS.md` ("any non-trivial feature or bug fix") and `workflows/research-plan-implement.md` ("Default workflow for non-trivial development work") agree. |
| Direct answers | Stated only in the global file. Its wording disagrees with the onboarding skill's exclusion (F1). |
| Pushing | The global file and `skills/pr-prep/SKILL.md:15` agree. `branch-strategy` is looser (F5), and the planned sentence needs a force-push limit (F2). |
| Skill routing entry | `skill-creation.md:43`, the health-check comment and the trigger guide agree. `cross-project-setup.md:19` (already accepted) and `guides/README.md:45` (F4) don't. |

### What Looks Good

- Row numbers 1 to 12 keep their order, so the hook, `parallel-worktrees.md` and the README still cite the right row.
- The wider `pr-prep` and `code-review` triggers changed in AGENTS.md, GEMINI.md and the workflow guide together.
- The skill-table example in `skill-creation.md` has the same two-column shape as the real table.
- `chat-synthesis.md` now says that `agent` is an addition to the guide's routes. That matches the guide, which refuses `agent` in the questions file.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| F1 | Quick questions in a new project match row 1 | Minor | `global-instructions/CLAUDE.md:7` | Medium |
| F2 | Planned push sentence against the force-push rule | Minor | `global-instructions/CLAUDE.md:103` | High / Medium |
| F3 | Copied section needs scripts the guide says to skip | Minor | `guides/cross-project-setup.md:7` | High |
| F4 | Index implies every skill needs a routing entry | Minor | `guides/README.md:45` | High |
| F5 | `branch-strategy` push has no condition | Minor | `workflows/branch-strategy.md:327` | Medium |
| F6 | Two-option note should name the remaining nudges | Informational | rule map `:24` | High |

### Overall Assessment

The branch keeps the names other files depend on, and the moved rules can be reached from the pointers I followed. The remaining issues are single sentences that can be fixed in place. F1 and F2 matter most, because every session that loads the file will read that wording. F5 should wait for the owner's answer on pushing.

## Endorsement claims

- **No live pointer to a heading or rule name leads nowhere.**
  - Evidence: I searched skills, workflows, guides, hooks, scripts, AGENTS.md, GEMINI.md, README.md and `docs/audiences/` for the old section and rule names.
  - The one leftover is `docs/audiences/owner.md:18`, "Returning to /active", in a list of evidence read. The fact-check already has it (Claim 5).
  - Not covered: dated records, and other repos' own files.
- **"Gloss every reference" still works for its three consumers.** Evidence: its test in `test/questions-doc.bats` passes. I ran that one test by name. I also started the whole file under a time limit and can't confirm that it finished.
- **The moved entry grammar triggers no convention migration.** Evidence: `test/scripts/convention-migrations.bats` passes, 15 of 15.
- **Cross-references, the guide index and the workflows' required sections hold.** Evidence: `cross-reference-integrity.bats` (1), `guide-index-sync.bats` (1) and `workflow-required-sections.bats` (4) all pass.
- **The size limit and the AGENTS/GEMINI sync hold.** Evidence: `test/agents-gemini-sync.bats` passes, 6 of 6. The global file is 13,176 bytes against a limit of 15,000, which leaves room for the planned edits.
- **The health-check change removes one warning and keeps the reverse one.** Evidence: I read the whole function's section and H2 comparison and the skill comparison. I did not run it; the fact-check did (Claim 22).

## Goal-Alignment Note

- **Success criterion:** a report in the skill's format on the full branch and the newest fixes, saying whether any consumer is broken and whether a rule reads differently in two places, with the default row, direct-answer, push and routing-entry rules checked in particular.
- **Answered:** yes. No consumer is broken. The default row is consistent; the other three rules have the small mismatches in F1, F2, F4 and F5.
- **Out of scope:** whether the cuts are wise, the two open owner choices, `docs/reviews/`, and the full health check and test suite.
- **Escalate:** F2, to the orchestrator, because it changes the wording of a fix already accepted. F5 depends on the owner's choice 1.
