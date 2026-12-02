Commit: c17bcbb8

# Security Review: feat/dev-cycle-one-decision-entries (loop pass 2)

**Scope:** `git diff 5be5d979..c17bcbb8 -- skills/dev-cycle/SKILL.md test/scripts/build-loop-orchestrator.bats docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md` (dcb0cf3b, the fixes for pass 1)
**Date:** 2026-12-01
**Based on:** the pass-2 code-fact-check (k=1), pass 1's critique, and the threat-model lines (H1, S1) from main's `docs/constraints.md`

Saved by the orchestrator from the agent's final message. The findings, evidence and closure table are kept. The trust-boundary table is abridged.

## Trust boundaries

- B1: loop marker body and options → the Rules' column-0 and `<!--` rule, plus `--marker`'s `> ` prefix → questions entry → `--cycle-diff` gate (fails closed).
- B2: owner words on record → the Rules' source allowlist (by file) plus LLM judgment → pick or item applied without an entry.
- B3: `Default DATE: WHAT` on a roadmap line → digest section 5 (parked test before `Signal:`, Q-ID scan of the whole line).
- B4: the answer to the pick entry → step 6 outcomes / step 3 stale agent work.
- B5: changed paths → step 0.1 list-or-count rule, keyed on install.sh.

## Pass-1 findings: closure

| Pass-1 # | Status | Basis |
|---|---|---|
| 1 (release count hides `global-instructions/CLAUDE.md`) | Closed | The rule is keyed on CLAUDE_HOME_SRC (install.sh:146) and pinned |
| 2 (owner words unscoped) | Mostly closed | Source limit and PATH:LINE at :127-130; residual is Finding 1 |
| 3 (loop text at column 0, `<!--`) | Closed | :134-135; the gate still fails closed on a slip |
| 4 (pick entry has no reader) | Partly closed | The reader exists via digest section 5; residual is Finding 2 |
| 5 (Idea's own "closed" text) | Closed | :796-797 require the commit or entry that closed it |

## Findings

#### 1. The source allowlist for owner words is by file, but the allowed questions files and `docs/decisions/` hold agent- and loop-written text in the same shape as quoted owner words

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:125-135`
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
  theirs settles it: one in the default branch's questions files, answers files
  (`docs/human-author/answers-*`) or `docs/decisions/`, never a loop's branch or marker, is
  applied, one line quoting it with its PATH:LINE.
```

Blocked, stopped and merge entries on the default branch quote loop markers and give the loop's options in table cells. Quoted owner words now take the same shape. A citation such as `docs/working/questions.md:LINE` can therefore point at a loop's line, an agent's Interim line or a superseded answer. `docs/decisions/` records and log rows are often agent-written. This is an honest slip, not a gate bypass: it is visible in the final message and reversible.

**Recommendation:** In a questions file, accept only the answer line (the `Q-NNN:` / `**Answer` line `--check-answer` reads). In `docs/decisions/`, accept only a record or row that names the owner's answer or says the owner decided.

#### 2. The `apply Q-NNN, STEM's pick` item is surfaced by step 6, but no step-6 outcome applies an answer that differs from the interim

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:911-916`, `:770-783`, `:621-625`
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
```
  as the interim, and a Now item `- **Agent: apply Q-NNN, STEM's pick**` that step 6 acts on
  once it is answered; else the pick stands, the `7.` line and the final message saying so.
```

Once Q-NNN is answered, step 6 sees the item, but "finished … its hold was answered and nothing follows → Done" fits only if the answer keeps the pick. A different answer matches no outcome, and "Done" is the nearest misreading. It drops the owner's choice.

**Recommendation:** Say what happens in each case: Done if the pick stands, otherwise the answer becomes the item's first step (step 3 agent work), or its own entry if applying it needs the owner.

## Untested bypass candidates

B2 is applied by judgment and has no code path to test: a quoted marker line cited as owner words, a superseded archived answer, or an agent-written log row. B1: a multi-line option collapsed badly fails closed at `--cycle-diff`. B3 was traced through `scripts/dev-cycle.sh`: a Default placed before `Signal:` with "parked" would park the item, which the prose forbids. A stray open Q-ID in a Default would hold the item.

## Endorsement Claims (pending execution verification on a loop pass)

- The new bats case passes on c17bcbb8 (executed by the critic: `ok 1`). route: code-fact-check
- The release-entry rule lists every path install.sh stages (read-static; not verified: `assemble`'s extra path arguments at install.sh:330-357). route: code-fact-check

## Primitive sweep

No dangerous primitives in scope. The diff is prose, a string-pin bats case and a research doc.

## Overall Assessment

Pass 1's findings 1, 3 and 5 are closed. Finding 2 is mostly closed and finding 4 partly closed. Nothing new opens on the gate side. Each of the two residuals is a one-clause prose fix.

## Goal-Alignment Note
- Success criterion (restated verbatim): a security critique in the security-reviewer skill's format, returned in full as your final message.
- Answered: yes. Pass 1's findings were checked for closure, and two residuals were found.
- Out of scope: a hostile loop planting owner-looking text (S1), the unchanged interim merge of a pick, and the release paste's shell body.
- Escalate: Finding 2 duplicates the fact-check escalation.
