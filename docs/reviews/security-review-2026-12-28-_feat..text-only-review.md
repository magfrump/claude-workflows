Commit: ea65edaf

# Security Review: feat/text-only-review (confirming pass)

**Scope:** `git diff main...HEAD`, whole branch at ea65edaf (`docs/reviews/` read as context only)
**Date:** 2026-12-28
**Based on:** the pass 2 fact-check summary (k=3, items F1 to F8) and the pass 1 rubric (rows A1 to A12, C1 to C7)

## Trust Boundary Map

```
B1 (new): [branch's paths, modes, diff content] → [scope command + condition 2]   → [one fact-check run, two critics, short loop]
B2 (new): [one pass's findings and their tiers] → [last-pass rule, scope re-run]  → [loop ends, branch goes to merge]
B3:       [the loop's own account of its review] → [rubric, --check's rubric lines] → [orchestrator or owner merges]
```

| Source | Mutability | Trust per sink class |
|---|---|---|
| S1: changed paths, modes, diff content | per commit | UNTRUSTED for choosing review depth (honest slips) |
| S2: checkout git config, working directory | runtime-mutable | UNTRUSTED for choosing review depth; the command now pins `--no-relative`, `--no-renames` and `--ignore-submodules=none` |
| S3: one fact-check run's verdict, and the tier the loop gives it | per pass | UNTRUSTED as the sole trigger for more review |
| S4: installed skill, workflow and `rubric.md` copies | deploy-time | trusted as the source of rules (H1); they must agree with each other |

The loop puts its own branch in the smaller review, and one pass's ratings then decide whether anyone reads the fixes. The entry test now leans well toward `full`. The two remaining Medium findings are where a pass 1 fix was only partly carried through: at the exit re-check, and in the file the loop is told to take severity from.

## Findings

#### 1. The exit re-check repeats only the path test, so a last fix that condition 2 excludes can end the loop unread

**Severity:** Medium
**Location:** `workflows/review-fix-loop.md:84`; `skills/code-review/SKILL.md`, "Text-only scope", condition 2
**Boundary:** B1, B2
**Move:** #4 (check to use), #11
**Confidence:** High on the command's output (executed); Medium that a loop follows the wording this narrowly
**Legibility-target:** for-author
**Evidence:**
> Before the loop ends, run the scope command again on the tip. If the branch is no longer text-only, because a fix added a script say, the pass just made was not the last

> 2. Reading the diff finds none of these, each of which means the full review: […] a changed test helper or `setup`; a `.md` file that a script reads for settings or rules […]; a changed command block that decides a gate or a merge and that no test runs.

This builds on F6, which says that only condition 1 is re-checked. The consequence is that A2's fix closes the "added a script" case but not the rest of the same class. Suppose pass 2 raises one or two ambers. The fix changes a test's `setup`, edits `docs/dev-cycle.md`, or rewrites an untested gate command block in a workflow. The re-run command prints `text-only`: I confirmed this for a `.bats` file with a new `setup`, for `docs/dev-cycle.md` and for a skill file. Exit 3 then holds, and the loop ends with a behavior change that no fact-check run or critic read. Each of those fixes would have required the full review had it been in the branch from the start.

The outcome line will say that the fixes went unread, but not that they took the branch out of the smaller review.

**Recommendation:** Say "judge both conditions of the text-only scope again on the committed tip". Add that after a third pass a failed re-check goes to the cap decision, since there is no next pass (F6's other half). Pin "both conditions" in the bats test, which today pins the command-only wording.

#### 2. The rule that rates a wrong instruction red is missing from the file loops are told to take severity from, so the third pass can still be missed

**Severity:** Medium
**Location:** `skills/code-review/SKILL.md:194`; `skills/code-review/references/rubric.md`, "Unified Severity Mapping"; `scripts/build-loop.sh:2485`
**Boundary:** B2
**Move:** #5 (invert the control)
**Confidence:** High on the text; Medium on how often it decides a loop
**Legibility-target:** for-author
**Evidence:**
> An Incorrect about what an instruction has an agent do, or about a command it quotes, is about behavior: 🔴, not the 🟡 of a doc-only Incorrect.

> 🟡 Must Address | […] **Incorrect (high) on a comment/doc only**

> Take the rules that judge your work (severity, the words that close a row) from that installed file

F4 notes the mismatch. Its consequence is for A1's fix. A build loop that obeys its prompt reads `rubric.md`, where a wrong instruction in a `.md` file is "doc only" and amber. If pass 2 raises that fault and at most one other amber, neither trigger fires: there is no Must Fix, and fewer than three in the text. The loop fixes the wrong instruction and ends, and no pass reads the fix. The count-of-three trigger does not cover this small case. By F1, its only supporting case is a branch that the rule now excludes. The replay's remaining red (`feat/merge-entry-open-points`) had two ambers beside it, each raised by one of two runs, so a single draw can fall short of three there too.

**Recommendation:** Put the rule in `rubric.md`'s Fact-Check mapping, with the "high confidence" condition, and have `SKILL.md` point to it.

#### 3. The rubric does not record the closing re-check, or that condition 2 was judged

**Severity:** Low (the `text-only at <sha>` line does show which review was made; what is missing is evidence that it still applied)
**Location:** `skills/code-review/SKILL.md:203-204`; `workflows/review-fix-loop.md:84`
**Boundary:** B3
**Move:** #3, #11
**Confidence:** High
**Legibility-target:** for-automated-gate
**Evidence:**
> so does the rubric's `**Scope:**` line, with the commit judged: `text-only at <sha>`.

The sha is the commit the pass reviewed. The re-check runs later, on the tip after the last fixes, and no rule asks for its result to be written down. A forgotten re-check and a passed one leave the same record. The skipped-critic row carries the command's output, which speaks only for condition 1. A merger cannot tell whether the "reading the diff" half was done. A9, which is deferred and not raised again here, is the related gap in the owner's merge entry.

**Recommendation:** After the closing re-check, rewrite the sha on the `**Scope:**` line to the tip judged. One added phrase, such as "both conditions", would cover condition 2.

#### 4. The path test still passes files that are neither text nor tests

**Severity:** Low (condition 2's reading must also slip, and the affected names are rare)
**Location:** `skills/code-review/SKILL.md:166-175`
**Boundary:** B1
**Move:** #11
**Confidence:** High (executed)
**Legibility-target:** for-author
**Evidence:**
> `$1 !~ /D$/ && $2 ~ /(\.bats|[._](test|spec)\.([cm]?[jt]sx?|py|go|rb)|(^|\/)test_[^\/]*\.py)$/ { next }`

F2 covers symlinks and submodules with test names, and the unlisted fixture folders. Beyond F2, these also print `text-only` beside an `a.md`: `hooks/test_gate.py`, `src/test_utils.py` and `scripts/smoke_test.py` (product code with a test-like name), and an executable `.bats`. Condition 2 lists things a *test* may not do. It never says that a file matched as a test must be one, so a reader has no prompt to catch product code here.

In this repo today, no tracked `.bats` or `test_*.py` file is a symlink or executable. The matching names outside `test/` are archived tests and saved probes, so the exposure is mostly in other projects that use the skill.

**Recommendation:** Apply the mode check to both branches of the awk. Open condition 2's list with "a file the command took for a test that is not one".

#### 5. Uncommitted work is invisible to the command, and the exit re-check does not say to commit first

**Severity:** Low
**Location:** `workflows/review-fix-loop.md:84`; `skills/code-review/SKILL.md:167`
**Boundary:** B1, B2
**Move:** #4
**Confidence:** High (executed) on the output; Low on likelihood
**Legibility-target:** for-author
**Evidence:**
> git […] diff --raw --no-renames --no-relative --ignore-submodules=none main...HEAD

With a staged or untracked `run.sh` in the worktree, the command prints `text-only`. A loop that writes its last fix, runs the re-check and only then commits gets a stale pass. "On the tip" implies committed work but does not say so. The cap-exemption block in the same document guards this exact slip with a `git status --porcelain` check.

**Recommendation:** Say "after the last fix is committed" in the bullet. Finding 1's wording can carry it.

#### 6. Condition 2 names Markdown that a script reads, but not Markdown whose frontmatter the harness reads

**Severity:** Low (the security critic still reads the change; what is lost is the performance critic, the extra fact-check runs and possibly a pass)
**Location:** `skills/code-review/SKILL.md`, condition 2
**Boundary:** B1
**Move:** #1
**Confidence:** Medium (the frontmatter's effect is from general knowledge of Claude Code, not tested here)
**Legibility-target:** for-author
**Evidence:**
> a `.md` file that a script reads for settings or rules (in claude-workflows, `docs/dev-cycle.md` and `docs/constraints.md`)

A skill, agent or command file can carry `allowed-tools`, `tools` or `hooks` in its frontmatter. Those lines grant tools or run commands, so they are settings rather than instructions. Claude Code reads them, not "a script", so an honest reader can pass them. A skill file with such lines prints `text-only`. A search of this repo's live Markdown found none of these keys at the start of a line, so the gap is for other projects and later changes. F3's narrower point, a brief's `Policy:` and `Paths:` lines, errs toward the full review if read strictly.

**Recommendation:** Add "or frontmatter that grants tools or runs hooks" to that clause.

#### 7. A branch that becomes text-only after its second pass has no fitting last pass

**Severity:** Informational (it fails toward stopping)
**Location:** `workflows/review-fix-loop.md:81-86`
**Boundary:** B2
**Move:** #3
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:**
> The last pass is the second.

> Only a confirming pass […] can end the loop

If a split removes the only script after pass 2, the branch keeps its counter. Its second pass was a `--loop-pass` over part of the diff. The text-only rule calls that pass the last, while the exit rule says it cannot end the loop. "Only a confirming pass" should hold, so the likely cost is an unneeded cap decision and not an unread fault.

**Recommendation:** One clause: a branch that becomes text-only mid-loop still needs one confirming pass within the three.

### Pass 1 fixes checked

| Row | Holds? |
|---|---|
| A1 (third pass hung on one rating) | Partly: finding 2 |
| A2 (script added after the last pass) | Yes for a committed script; partly for the rest of the class: findings 1 and 5 |
| A3 (a single pass can be the whole review) | Yes: stated in row 100, the workflow and the research doc |
| A4 (no way on after the last pass) | Yes for the normal case; F6 and finding 7 are the edges |
| A5, A6, A7 (`--loop-pass`, pr-prep 3d, `Loop closed at`) | Yes, by reading |
| A8 (rubric shows the smaller review) | Yes for the pass; not for the closing re-check: finding 3 |
| A9 (merge entry) | Deferred, unchanged |
| C1 (path command) | Yes for `.md` names, deleted tests and `diff.relative`; not for test names: F2, finding 4 |
| C2 (script-read Markdown) | Yes for the two files named; finding 6 widens it |

F5 (the two last-pass bullets disagree) has no unsafe outcome that I could construct. An open red still meets no exit condition, and with three ambers closed without a text change there is no text fix left unread.

## Untested bypass candidates

- A submodule named `x.bats`: taken from F2, not re-run here.
- A local `main` behind the remote: a three-dot diff should only add files and so lean toward `full`; not run.

## Endorsement Claims

- **Claim:** The bats file that covers this change passes at ea65edaf.
  **Location:** `test/skills/code-review-factcheck-replication.bats`
  **Evidence:** executed
  **Verified:** all 21 tests passed, both text-only ones included.
  **Not verified:** `test/scripts/build-loop-dispatch.bats`, which pins the loop prompt's new sentence, was not run. F7 says what the git-failure case does not prove.
- **Claim:** On this branch itself the command prints `full`, so this branch gets the full review.
  **Location:** `skills/code-review/SKILL.md:166-175`
  **Evidence:** executed
  **Verified:** the extracted block, run in the worktree.
  **Not verified:** the installed copy of the skill, which does not carry the section until a release.
- **Claim:** The text-only section states that both critics are dispatched on each pass, with no Stage 1.5 skip and no short-circuit.
  **Location:** `skills/code-review/SKILL.md`, "Text-only scope"
  **Evidence:** read-static
  **Verified:** the wording there, and in Steps 4 and 6 and pr-prep 3d.
  **Not verified:** `--exclude` or `--only` on a text-only scope.
  **route: code-fact-check**
- **Claim:** The loop prompt sends the loop to the installed workflow for the text-only rule, in line with H1.
  **Location:** `scripts/build-loop.sh:2485`
  **Evidence:** read-static
  **Verified:** the added sentence names `~/.claude/workflows/review-fix-loop.md`. The script's diff is that sentence and one comment line.
  **Not verified:** the prompt as rendered by a real dispatch.

The scope command gets no endorsement, because it has untested candidates and known bypasses.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The new shell block passes paths to awk as data. The added prompt sentence interpolates no variable.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Exit re-check covers condition 1 only | Medium | B1, B2 | `workflows/review-fix-loop.md:84` | High / Medium |
| 2 | Red rule missing from `rubric.md` | Medium | B2 | `skills/code-review/SKILL.md:194`, `rubric.md` mapping | High / Medium |
| 3 | Closing re-check leaves no record | Low | B3 | `skills/code-review/SKILL.md:203` | High |
| 4 | Product code with a test-like name passes | Low | B1 | `skills/code-review/SKILL.md:166` | High |
| 5 | Uncommitted work not seen | Low | B1, B2 | `workflows/review-fix-loop.md:84` | High / Low |
| 6 | Frontmatter grants not named | Low | B1 | `skills/code-review/SKILL.md`, condition 2 | Medium |
| 7 | Branch turning text-only mid-loop | Informational | B2 | `workflows/review-fix-loop.md:81` | Medium |

## Overall Assessment

There are no Critical or High findings and no HALT pattern. The design is sound, and the pass 1 fixes mostly hold; none of them opened a new hole that I found. Two are only partly carried through, and both can be fixed in place with a sentence or two. **Finding 1 matters most**: the entry test has two conditions and the exit test has one, so a fix that would have required the full review can be the last thing in the branch, unread. No findings beyond these within the code paths read; endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion restated:** a critique structured per the security-reviewer skill, returned in full, with a complete inventory of findings.
- **Answered:** yes. A change that should get the full review but does not: findings 1, 4 and 6. A loop that ends with something unread: findings 1, 2 and 5. A record that hides something: finding 3. Both items escalated to me are covered: F2 in finding 4, F6 in finding 1.
- **Out of scope:** a deliberately hostile author (S1); the replay's figures (F1), beyond their bearing on finding 2; the full test suite.
- **Escalate:** to the API-consistency critic or the synthesis, finding 2 and F4 are one defect and need one fix. To the orchestrator, F1's choice affects finding 2: if condition 2 stays as it is, the count-of-three trigger has no supporting case left in the replay, and the text should say so.
