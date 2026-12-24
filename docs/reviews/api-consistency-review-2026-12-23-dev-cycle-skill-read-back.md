Commit: 0bd28392

# API Consistency Review: feat/dev-cycle-skill-read-back

**Scope:** `main...HEAD`: `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, and the research doc
**Date:** 2026-12-23
**Based on:** the merged code fact-check summary (k=3, at 0bd28392) in shared3.md

**Verdict: consistent with the skill's conventions, and nothing breaks. No Breaking or Inconsistent findings; one Minor and one Informational. Neither needs to hold the merge.**

### Baseline Conventions

- **Step names.** Steps are cited as "step N" or "step 9's land"; headings are `### N. Title`. Scripts and tests match some headings exactly.
- **Stops.** Text says "that is a stop" or "a stop (the Rules)". The Rules define what a stop does: end the iteration, file it once, repeat it in the final message.
- **Image copies.** Gate scripts are named by absolute `/opt/claude-workflows/...` path, with the look-alike sources ruled out by "Never ...".
- **Paragraph labels.** Bold lead-in at column 0 (`**Project settings.**`, `**The check's result.**`).
- **Tests.** Names start "SKILL.md ..." and end with "(brief DATE-slug)". Tests define `K`, `q=$'\x60'` and a local `want()`, join wrapped prose to one line, and print "missing: ..." on failure.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `**Is this text whole?**` | paragraph label | `**Project settings.**`, `**Constraints.**`, `**The check's result.**` | `skills/dev-cycle/SKILL.md` | Consistent in form. It is the only label phrased as a question; that costs a reader nothing |
| `/opt/claude-workflows/skills/dev-cycle/SKILL.md` | path | `/opt/claude-workflows/scripts/d6.sh`, `/opt/claude-workflows/.manifest` | `skills/dev-cycle/SKILL.md:74`, `:309` | Consistent |
| "Every wakeup's prompt is `/loop /dev-cycle`" | command | `/loop /dev-cycle` in the description and the closing words | `skills/dev-cycle/SKILL.md:4`, `:1604` | Consistent |
| "SKILL.md says how to notice that a summary cut it, ..." | test name | "SKILL.md says where the release paste runs, ...", "SKILL.md step 9 says what the land does ..." | `test/scripts/build-loop-orchestrator.bats:781`, `:1633` | Consistent |
| "SKILL.md's Wait paragraph gives every wakeup ..." | test name | "SKILL.md's identity check asks ...", "SKILL.md's merge-entry slug rule quotes ..." | `test/scripts/build-loop-orchestrator.bats:646`, `:931` | Consistent |

### Findings

#### 1. The new stop does not fit two details of the Rules' stop contract that it points to

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:30-31`, against `:89-95`
**Move:** Verify error consistency (4)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
- `:30-31`: "If the file cannot be read, or a gap stays, that is a / stop (the Rules), and the final message says that the skill's text was cut."
- `:89-95`: "Each stop / ends the iteration there (one before step 9's land lands no record, so the next starts / from the same `Main at:`; one in step 10's lands comes after it), and is filed once: in the `you: judgment` entry the step names, if it names one (step 0's / `--state` refusals and its lost `Main at:` line), else the line and stderr go in / one agent work item (below), each line as `> Output: LINE` ..."

The pointer to the Rules is the right form, but the Rules' text was written for script calls:
- **What to file.** This stop names no entry, so it falls to the agent work item. That item carries "the line and stderr", and a gap that stays has neither.
- **Where it lands.** The Rules place a stop "before step 9's land" or "in step 10's lands". Two of the new check's occasions, "before step 10" and "after step 10's wait for the health check", fall between those.

A session can still infer the sensible reading: file one work item saying the text was cut, with the record already landed. The effect is some improvisation on a rare path. The fact-check's escalation, that step 10 calls the result's land "never skipped", is a separate question about the same stop. I leave it to the security reviewer.

**Recommendation:** Optional, and it can ride with any later edit here. For example: "that is a stop (the Rules; its work item says which lines are missing)".

#### 2. The wakeup test pins the prompt but not its reason, and the first test leaves out "all in one message"

**Severity:** Informational
**Location:** `test/scripts/build-loop-orchestrator.bats:1841`, `:1857`
**Move:** Trace the consumer contract (3)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
- `:1841`: `"Read ${q}/opt/claude-workflows/skills/dev-cycle/SKILL.md${q} now, from the last heading you can see in the copy to the end of the file, as line ranges with no gap between them" \`
- `:1857`: `[[ "$w" == *"Every wakeup's prompt is ${q}/loop /dev-cycle${q}, never bare ${q}/dev-cycle${q}"* ]] || { echo "missing in: $w"; return 1; }`
- The skill continues the first with ", all in one message." (`:28`) and the second with ", which adds this whole skill to the conversation / again each time." (`:1595-1596`).

This matches the file's practice: neighbouring tests pin the operative clause, not every word around it. It confirms the fact-check's caveat.

**Recommendation:** None needed.

### What Looks Good

- **References resolve.** Steps 7, 9 and 10, step 9's land, step 10's wait and the Wait paragraph all exist under the names used, and the test checks each.
- **Source rule matches the d6 rule.** "Only that file counts: never a worktree's copy, a diff or `git show`" parallels "Never `~/.claude/scripts/`, a working-tree copy, or a `source`" (`:75`).
- **The wakeup sentence agrees with the rest.** The other wakeup mentions (`:1296`, `:1548`) only say "never by a wakeup" and name no prompt. Outside `archive/`, `docs/reviews/`, `docs/working/` and `runs/`, my search for `/loop /dev-cycle` found no conflicting text.
- **Text that scripts parse is intact.** `scripts/lib/migrations.sh` reads steps 6, 8 and 9 by heading, and the diff touches none of them. The new paragraph sits before `## Rules`, outside every `sect` range.
- **The new tests fit their neighbours.** They use the same `K`, `q` and `want()` idiom. Where `sect` stops short of "Then land WT's branch", a comment says why.

**Tests run, all passing:**

| Suite | Passed |
|---|---|
| `build-loop-orchestrator.bats`, filtered to "SKILL.md" (both new tests included) | 27 |
| `convention-migrations.bats` | 15 |
| `build-loop-health-prep.bats` | 9 |
| `build-loop-free.bats` | 19 |
| `questions-doc.bats`, the one gloss-rule test | 1 |

I did not run the full suite or `git-exec-state.bats`, which also reads a paragraph of the skill ("Section 7c") that the diff leaves alone.

### Summary Table

| # | Finding | Severity | Location | Confidence | Legibility-target |
|---|---|---|---|---|---|
| 1 | The new stop does not fit two details of the Rules' stop contract | Minor | `skills/dev-cycle/SKILL.md:30-31` | Medium | for-author |
| 2 | Two trailing clauses are not pinned by the tests | Informational | `test/scripts/build-loop-orchestrator.bats:1841`, `:1857` | High | for-orchestrator-synthesis |

### Overall Assessment

The change follows the skill's conventions for naming steps, stops, image paths and the loop command, and the tests follow their file's idiom. It is additive for sessions that run the skill, and it breaks no script or test I found that reads the text. Finding 1 is a small wording gap on a rare path and can be fixed in place at any time.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report structured per the api-consistency-reviewer skill, returned as your final message.
- Answered: yes; the rule, the wakeup sentence, the text's parsers and both tests were checked
- Out of scope: whether a model will follow the rule, and the research doc's figures (covered by the fact-check)
- Escalate: nothing new; the conflict between this stop and step 10's "never skipped" land is already with the security reviewer
- Decisions I made: rated finding 1 Minor, not Inconsistent, because the pointer to the Rules is the established form and only two details do not fit
