Commit: a6be1214

# API Consistency Review — fix/loop-prompt-installed-rubric

**Scope:** `git diff 4e7d61e5..a6be1214` (whole branch, confirming pass)
**Date:** 2026-12-24
**Based on:** the three-replicate fact-check results in shared3.md (0 Incorrect, 0 Stale, 2 Mostly Accurate)

### Baseline Conventions

- **Which copy judges a change:** agents follow the installed skill file and its own files, "never the copy in the repo or worktree under review" (`skills/code-review/SKILL.md:41-42`).
- **Installed-path spelling:** the `code-review` and `draft-review` skills write `$HOME/.claude/skills/…`. Workflows write `~/.claude/…` (`workflows/research-plan-implement.md:283`, `workflows/review-fix-loop.md:135`).
- **Rubric lines:** `Label: value`, not bold and with no list mark, with a stated place. Examples are `Fact-check runs:`, `Skill file:` and `Scan:`. A line with an owner elsewhere is pointed to from `rubric.md`, not restated.
- **Lines about a gap:** written only when there is a gap. `Skill file:` works this way ("needs no line" otherwise).
- **Carry-over to a new dated file:** a line that must survive is named in `rubric.md` and in SKILL.md's "Once per loop" rule.
- **Chat format:** bold `**Label:**` paragraphs, several with a stated omit condition.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Fix-commit drift check: not done for <range>, <reason>` | rubric line | `Skill file: <name> from <path>, not installed`; `Fact-check runs: N, N, ...`; `Scan: full read (...)` | `skills/code-review/SKILL.md:56`, `skills/code-review/references/rubric.md:33` | Consistent: same shape, and the label is the section's own name |
| `**Skill files not installed:**` | chat label | `**Scope summary:**`, `**Factual issues:**`, `**Contextual critic findings:**` | `skills/code-review/references/chat-synthesis.md:13,46,52` | Consistent: bold noun-phrase label with an omit condition |
| `**Which copy runs.**` | workflow paragraph label | SKILL.md heading `Which copy an agent follows` | `skills/code-review/SKILL.md:39` | Consistent: parallel wording for the parallel rule |
| `~/.claude/skills/code-review/references/rubric.md` | path in the printed prompt | `~/.claude/skills/test-strategy/SKILL.md`; `~/.claude/scripts/lite-review.py` | `workflows/research-plan-implement.md:283`, `workflows/review-fix-loop.md:135` | Consistent with the workflow spelling |

No new flags, subcommands, exit codes or marker words.

### Findings

#### The drift-check line is not on the list of lines a new dated rubric copies

**Severity:** Informational
**Location:** `skills/code-review/references/rubric.md:65-66`, against `skills/code-review/references/rubric.md:19` and `skills/code-review/SKILL.md:783-784`
**Move:** #7, asymmetry
**Confidence:** Medium (the texts are clear; how often the case arises was not measured)
**Legibility-target:** for-author

**Evidence:**
- `skills/code-review/references/rubric.md:65` — "A `Fix-commit drift check: ...` line goes there too, after any `Skill file:` line, when"
- `skills/code-review/references/rubric.md:19` — "the new file copies the `Commit:` stamp and any marker line from the previous one."
- `skills/code-review/SKILL.md:784` — "creates it copies any marker line, and the [`Fact-check runs:` line](references/rubric.md#deliverable-2-code-review-rubric), from the previous dated file, so both carry forward,"

The new line records something about the loop: a fix range no drift check read. The drift check runs between passes, so the line goes into the rubric that exists then. When a loop outside a build loop crosses midnight, the next pass opens a new dated file, and the copy rules do not name this line. The newest rubric then does not show the unchecked range.

The effect is small:
- A build loop's key never changes, so its file is updated in place and the line stays. Build loops are this branch's subject.
- The previous dated file keeps the line.
- The next pass, and the confirming pass over the whole diff, still read that range.

`Skill file:` has no such gap, because each pass states it afresh for its own agents.

**Recommendation:** No change is needed on this branch. If `rubric.md` is next opened for another reason, add "and any `Fix-commit drift check:` line" to the copy sentence. It does not justify another fix round.

### What Looks Good

Read against the text only, not executed. The fact-check results already cover the behavior, so nothing is routed.

- **3ff3624f closes pass 2's three API findings.**
  - Unparsed reply: `workflows/review-fix-loop.md:183-184` — "A reply it prints after `PARSE FAILURE` may still hold findings: / read it as candidate findings first, as with rows not parsed." This matches the existing rows-not-parsed rule in the same section.
  - Range: `workflows/review-fix-loop.md:182` — "one line for each range left unchecked (`Fix-commit drift check: not done for <range>, <reason>`),".
  - Pointer: `workflows/pr-prep.md:233` — "testing a change to it, a host without it and a run that fails are covered in the section linked below". The linked section covers all three.
- **The failure cases match the script's exits.** `scripts/lite-review.py:305-306` prints "lite-review: empty diff, nothing to review" and returns 0. That is why the workflow names the empty diff separately from a non-zero exit.
- **One owner per rule.** The prompt names the skill's "No installed copy" rule and does not restate its fallback order. `rubric.md` gives the drift-check line's place and links to its owner.
- **Compatible for consumers.** The `Fact-check runs:` grammar is unchanged. Both new rubric and chat lines are optional and go below the lines the gate parses.

**A4 (exit conditions still read from the branch's workflow).** The recorded reasoning holds. `scripts/build-loop.sh:2489` still reads "the exit conditions in workflows/review-fix-loop.md", a relative path. The prompt's new sentence limits itself to "severity, the words that close a row", so it does not contradict that line. Fixing the ready line alone would leave the routers pointing the other way.

### Summary Table

| # | Finding | Severity | Location | Confidence | Legibility-target |
|---|---|---|---|---|---|
| 1 | The drift-check line is not on the list of lines a new dated rubric copies | Informational | `skills/code-review/references/rubric.md:65` | Medium | for-author |

### Overall Assessment

The change is consistent with the repo's conventions. The new line, label and path each follow a close existing neighbor, and nothing breaks an existing reader of the prompt, the rubric or the chat format. The one finding is informational, does not affect build loops, and needs no fix before hand-back.

### Goal-Alignment Note

- **Success criterion restated:** a critique in the api-consistency-reviewer format, with verbatim, located evidence for each finding, over the whole branch at a6be1214.
- **Answered:** yes. I checked the printed prompt, both line grammars, the chat label, both workflow texts and how 3ff3624f closed the pass 2 findings.
- **Out of scope:** the two Mostly Accurate research-doc claims (already reported by the fact-check), the uncommitted review records, and A4 beyond confirming its reasoning. I ran no tests.
- **Escalate:** nothing new. A4 still goes to the cycle, as the rubric records.
