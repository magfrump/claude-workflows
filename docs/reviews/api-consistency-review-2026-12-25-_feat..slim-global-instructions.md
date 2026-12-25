Commit: 4c6fcff7

# API Consistency Review: feat/slim-global-instructions, pass 1

**Scope:** `git diff main...HEAD` (11 files), plus every consumer of the global instructions in skills/, workflows/, guides/, patterns/, hooks/, scripts/, test/, templates/, profiles/, devcontainer-config/, AGENTS.md, GEMINI.md, README.md, CLAUDE.md and top-level docs/ (including docs/audiences/)
**Date:** 2026-12-25
**Based on:** the fact-check report of the same commit (`slim-review/fc-report.md`), cited as "FC". HEAD is 4c6fcff73cda; the tree is clean.

"Global file" means `global-instructions/CLAUDE.md`.

## Baseline Conventions

- **Pointers** name a section or a bolded rule in quotes, e.g. `the global instructions' "Running questions document"`. A test pins only one rule name, "Gloss every reference" (`test/questions-doc.bats:1058-1064`).
- **Row numbers** 2, 6, 7 and 11 are used outside the global file, in `workflows/parallel-worktrees.md`, a hook and README.md.
- **Guides that restate a rule** open with a "Canonical source" note saying CLAUDE.md wins (`guides/workflow-selection.md:5`, `guides/skill-trigger-guide.md:5`).
- **S3** (`docs/constraints.md:17`): "one source of truth per rule or grammar, never restated".

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `guides/owner-questions.md` | guide file | `harness-feedback.md`, `skill-recovery.md`, `debugging-examples.md` | `guides/*.md` | Consistent: kebab-case noun phrase, indexed in `guides/README.md:35` |
| "Owner Questions Guide" | guide title | "Skill Trigger Guide", "Workflow Selection Guide", "Skill Recovery Guide" | `guides/{skill-trigger-guide,workflow-selection,skill-recovery}.md:1` | Consistent |
| `## How workflows compose` | guide heading | the same heading in the old global file | `main:global-instructions/CLAUDE.md` | Consistent: name kept through the move |
| `### Plugin-shipped skills` | guide heading | the same heading in the old global file; siblings "Utility", "Meta-Skill" | `guides/skill-trigger-guide.md` | Consistent |
| `Diff touches` / `Skill` columns | routing-table shape | old `Trigger` / `Skill` / `When` | `guides/skill-creation.md:46` | Consistent: the template was updated to match. AGENTS.md and GEMINI.md keep the old shape, which is harmless |

## Consumers checked

| Consumer | Relies on | Verdict |
|---|---|---|
| `workflows/parallel-worktrees.md:2,7,10,12,18` | rows 2, 6, 7, 11 | Resolves; all 12 rows keep number and meaning |
| `hooks/batch-feedback-routing-reminder.sh:10,54`; `README.md:158` | row 2, "Batch fan-out" | Resolves |
| `hooks/dd-routing-reminder.sh:7` | DD ahead of brainstorming | Resolves (row 3) |
| `AGENTS.md:17`, `GEMINI.md:17`; `README.md:90` | "Debugging defaults", 3-hypothesis escape hatch, RPI handoff | Resolves (global:28-37) |
| `workflows/divergent-design.md:27`; `workflows/research-plan-implement.md:22-23`; `guides/debugging-examples.md:3`; `guides/workflow-selection.md:59,113` | "Debugging defaults", handoff doc | Resolves |
| `workflows/research-plan-implement.md:368` | plan gate only under /active | Resolves (global:92) |
| `workflows/research-plan-implement.md:452`; `workflows/pr-prep.md:212`; `workflows/parallel-worktrees.md:37` | autonomous commit format, `Notes:` line | Resolves. The heading is gone, but these name /away or the format, and global:104-107 has it |
| `workflows/branch-strategy.md:120,187,366,376,416`; `workflows/parallel-worktrees.md:62`; `skills/dev-cycle/SKILL.md:54,564` | Operating Modes approvals, `git branch -d` exemption | Resolves (global:85) |
| `workflows/pr-prep.md:26` | /active asks before merging | Resolves by implication, as before (global:91) |
| `skills/pr-prep/SKILL.md:15` | Operating Modes rule for pushing | Partly silent: finding 5 |
| `workflows/codebase-onboarding.md:360`; `workflows/divergent-design.md:301` | composition note; entry grammar | Resolves (updated in this diff) |
| `skills/dev-cycle/SKILL.md:126`; `scripts/build-loop.sh:2489`; `test/questions-doc.bats:1060` | "Gloss every reference" | Resolves; still defined once (global:117) |
| `skills/dev-cycle/SKILL.md:124,134,608` | entry grammar, "One judgment per entry", terminal paste | Moved: finding 1 |
| `skills/code-review/references/chat-synthesis.md:79-80` | route names | Moved: finding 1 |
| `docs/audiences/owner.md:38,52,266` | three rules and "this venue's style guide" | Moved: finding 1 (not in FC) |
| `workflows/review-fix-loop.md:107`; `skills/constraints-builder/SKILL.md:95,344`; `skills/audience-profiles/SKILL.md:158`; `skills/reader-testing/SKILL.md:188` | questions doc and routes, no pointer to the global file | Unaffected |
| `scripts/questions.sh:91` | the global file uses the installed script path | Resolves (global:115) |
| `guides/convention-changes.md:16` | grammar source is the `questions.sh` header | Unaffected; no migration needed |
| `guides/skill-trigger-guide.md:5`; `guides/skill-creation.md:43-49` | "Skill routing" table with three skills | Resolves |
| `guides/cross-project-setup.md:7,38` | "Workflow & Skill Activation", "Review Artifacts", "Shared Thoughts" | Resolves; it now also says to copy `guides/` |
| `guides/workflow-selection.md:5-52` | the decision tree is authoritative | Trigger wording differs: finding 2 |
| `scripts/health-check.sh` checks 2 and 3 | workflow references | Pass, run on scratch copies |
| `scripts/health-check.sh` check 13 | same skills named in all three entry files | New permanent warnings: finding 3 |
| `test/sandbox-tool-map-drift.bats`; `guides/sandbox-tool-map.md` | tool list | No dependency on global-file headings; lists agree (FC claim 25) |
| `profiles/interview/README.md:10` | size of the default instructions | Stale: finding 4 |
| `README.md:132,177`; `CLAUDE.md:3`; `skills/constraints-builder/references/reader-brief.md:50` | the file's existence and role | Resolves |
| patterns/, templates/ | nothing | No named pointer found |

**AGENTS.md and GEMINI.md against the global file:** no contradiction. Context Packing, commit triggers, harness feedback and debugging agree in substance. Two differences remain: the narrower PR-only trigger (finding 2), and the full-review check at AGENTS.md:40 and GEMINI.md:40, which the global file dropped (FC U2).

## Findings

#### 1. Pointers to the question-entry rules still name their old home

**Severity:** Inconsistent
**Location:** `docs/audiences/owner.md:38`, `:52`, `:266`; `skills/dev-cycle/SKILL.md:124`, `:134`, `:608`; `skills/code-review/references/chat-synthesis.md:79-80`
**Move:** Trace the consumer contract
**Confidence:** High
**Legibility-target:** for-author

The diff updated `workflows/divergent-design.md:301` but not these. What each finds now:

- `owner.md:52` calls the global "Running questions document" section "this venue's style guide" for the entry shape, options table and terminal paste, and ends "Don't restate those rules here". Of the rules it lists, only "gloss every reference" is still there in full.
- `owner.md:38` cites "Answering costs one line" and `owner.md:266` cites "Never close an entry by inference". Neither name is in the global file. They are at `guides/owner-questions.md:42` and `:51`.
- `dev-cycle/SKILL.md:124` and `:134` find a heading and a rule name, then one more hop to the guide. `:608` cites a rule the global file no longer has (`guides/owner-questions.md:39`).
- `chat-synthesis.md:79` finds "the four `Needs:` routes" without their names (`guides/owner-questions.md:47`). It lists its own names, so its output is unaffected.

Nothing breaks outright, because global:115 sends the reader to the guide. The fact-check covers the two skill files. The `owner.md` pointers are new: its search did not include docs/. That profile is what the dev cycle's reader tests run against (`skills/dev-cycle/SKILL.md:1276`).

**Recommendation:** Point all of them at `guides/owner-questions.md`. Take care at `dev-cycle/SKILL.md:124-127`: the next sentence says "that section's 'Gloss every reference' rule", and that rule stays in the global file, so name the global file there. The phrase `"Gloss every reference" rule` must stay on one line for the test.

#### 2. Row 9's wider trigger was not carried to the copies

**Severity:** Minor
**Location:** `global-instructions/CLAUDE.md:23`, `:57` against `guides/workflow-selection.md:45`; `AGENTS.md:13`, `:30`; `GEMINI.md:13`, `:30`
**Move:** Look for the asymmetry (S3)
**Confidence:** High
**Legibility-target:** for-author

The global file now says "Work is ready to land or to open as a PR", and its code-review row covers "a branch about to merge or become a PR". The guide still asks "Is the work ready to open a PR?", and AGENTS.md and GEMINI.md say "Use before opening any PR" and "Opening or preparing a PR". The new wording matches `skills/pr-prep/SKILL.md:15`, so the copies are what lag. This matters more now because global:11 sends readers to that guide "for close calls". A session about to merge locally would find a "no" there. The guide's "CLAUDE.md wins" note limits the harm.

**Recommendation:** Change the guide's question to "ready to land or open a PR?", and make the same edit in AGENTS.md and GEMINI.md together. Separately, and older than this branch, the guide's tree has no `dev-cycle` row.

#### 3. The health check now warns on every run about a deliberate difference

**Severity:** Minor
**Location:** `scripts/health-check.sh:1227-1243` (check 13)
**Move:** Trace the consumer contract
**Confidence:** High
**Legibility-target:** for-author

I ran checks 2, 3 and 13 on scratch copies of both versions' entry files. On `main`: "✓ No semantic divergence detected across MD files". At HEAD: "2 divergence signal(s) detected", one each for AGENTS.md and GEMINI.md. Both list the same 13 skills, including `draft-review`, `matrix-analysis` and `test-strategy`. It is a soft warning (`FAIL=0`), so it does not block the merge. But the check exists to surface unexpected drift, and a permanent warning hides the next real one. `docs/roadmap.md` already has an item to clear three other warnings that print on every run. The section comparison in the same function has a list of expected differences; the skill comparison has none.

**Recommendation:** Add an expected-difference list for skills in the sibling files, like `expected_sibling_only`, or record the new warning as accepted in decision-log row 98.

#### 4. The interview profile still gives the old size

**Severity:** Minor
**Location:** `profiles/interview/README.md:10`
**Move:** Trace the consumer contract (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

Its comparison table describes the default harness's instructions as "36 KB: decision tree, /away mode, questions.md, commit cadence". The file is now about 12.6 KB, so the contrast that row draws is overstated.

**Recommendation:** Update the number, or drop it so it can't go stale again.

#### 5. `pr-prep` defers to a pushing rule that /away does not state

**Severity:** Minor
**Location:** `skills/pr-prep/SKILL.md:15`, against `global-instructions/CLAUDE.md:91` and `:101`
**Move:** Trace the consumer contract
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

The skill says pushing follows "the Operating Modes approval rules in the global instructions". A reader finds pushing only in the /active approval list. The /away list allows commits and draft PRs and does not mention pushing. The old /away list had the same gap, but the old acknowledgment example said "I will commit and push autonomously" (FC U4), and that is gone. The likely reading is still that pushing is allowed, since opening a draft PR needs it.

**Recommendation:** If the owner confirms the intent, name pushing in global:101. Otherwise say there that it needs approval.

#### 6. The moved plugin list uses different bullet punctuation

**Severity:** Informational
**Location:** `guides/skill-trigger-guide.md:123-126`
**Move:** Establish the baseline conventions
**Confidence:** High
**Legibility-target:** for-author

Every other skill entry in this guide reads `` **`name`** — text ``. The four new ones read `` **`name`**: text ``. Nothing parses it.

**Recommendation:** Optional; match the neighbours if the file is edited again.

## What Looks Good

- Row numbers and order are unchanged, so every external row reference still means the same thing.
- Every heading that a live pointer names is still present. `docs/audiences/owner.md:18` names the dropped "Returning to /active", but only in a list of evidence read at the time.
- "Gloss every reference" is still defined exactly once, and the new guide points to it instead of copying it.
- `guides/owner-questions.md` is indexed, and the whole `guides/` directory is installed, so the new pointers resolve in other repos.
- `guides/skill-creation.md`'s template and the real table changed together.
- **S3:** apart from finding 2, I found no diverging copy. The overlaps that remain agree today: what belongs in the questions doc (global:113 and guide:7), running `check` before committing (global:115 and the guide), and the "files or an order?" test (global:43, `workflow-selection.md:99`, `parallel-worktrees.md:18`).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Pointers to question-entry rules name the old home | Inconsistent | `docs/audiences/owner.md:38,52,266`; `skills/dev-cycle/SKILL.md:124,134,608`; `chat-synthesis.md:79` | High |
| 2 | Row 9's wider trigger not carried to copies | Minor | `guides/workflow-selection.md:45`; `AGENTS.md:13,30`; `GEMINI.md:13,30` | High |
| 3 | Check 13 now warns on every run | Minor | `scripts/health-check.sh:1227-1243` | High |
| 4 | Old size in the interview profile | Minor | `profiles/interview/README.md:10` | High |
| 5 | Pushing in /away is unstated | Minor | `skills/pr-prep/SKILL.md:15`; global:91,101 | Medium |
| 6 | Bullet punctuation | Informational | `guides/skill-trigger-guide.md:123-126` | High |

## Overall Assessment

The interface held up: no breaking change, no dead heading or row pointer, and no contradiction between the entry files. The main gap is that the question-entry rules moved and only one of their consumers was updated. That is a set of one-line pointer edits. The other findings are also fixable in place. Other repos' sessions are unaffected beyond one extra hop to a guide that is installed with the file.

## Goal-Alignment Note

- **Success criterion:** "a list of consumers checked with a verdict for each, and each finding names the consumer's file:line and what it would find now."
- **Answered:** yes, in the consumer table and the findings. I also checked the guides against their neighbours, S3 copies, and AGENTS.md and GEMINI.md.
- **Out of scope:**
  - Whether the cuts are wise, and the rule map's completeness (FC covers it).
  - Pointers inside dated docs/working/ records, archive/ and recorded test transcripts, which describe the past.
  - Two roadmap items this branch appears to address, for the dev cycle to close: `docs/roadmap.md:132` (trim the file) and `:516` (the "until clean" wording).
- **Escalate:**
  - The owner should confirm whether /away may push (finding 5, same as FC).
  - I ran only health checks 2, 3 and 13, on scratch copies. The full health check is still unconfirmed at this commit.
- **Decisions I made:**
  - Graded finding 1 Inconsistent, not Breaking, because global:115 redirects the reader.
  - Merged its seven pointers into one finding, since one edit pass fixes them all.
  - Searched docs/audiences/ and profiles/, which the task did not list; findings 1 and 4 partly come from there.
