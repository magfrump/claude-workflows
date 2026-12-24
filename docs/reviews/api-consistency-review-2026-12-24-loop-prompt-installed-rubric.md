Commit: f70833eb

# API Consistency Review — fix/loop-prompt-installed-rubric (confirming pass)

**Scope:** `git diff 4e7d61e5..HEAD`, whole branch (b0306366, 557a84a8, f70833eb)
**Date:** 2026-12-24
**Based on:** the three-replicate fact-check results in shared2.md (0 Incorrect, 0 Stale), and pass 1's API review and rubric. This was a static review; I ran no tests and started no probes.

### Baseline Conventions

- **Rubric lines are listed in the format's owner.** `skills/code-review/references/rubric.md` gives the place of each extra line: `Commit:` and marker lines (`:22-30`), `Fact-check runs:` (`:32-53`), `Skill file:` (`:61-64`). A rule owned elsewhere is linked, not restated.
- **A line kept across passes says how it is kept.** `Fact-check runs:` states how often it appears, how a pass extends it and what a new loop does (`rubric.md:41-45`).
- **`Skill file:` has one grammar**, at `skills/code-review/SKILL.md:54-57`. Other texts write `Skill file: ...` and point there.
- **Installed paths.** Workflows and the prompt write `~/.claude/...`. The two orchestrator skills write `$HOME/.claude/...` with an instruction to expand it.
- **Workflow ownership.** `pr-prep.md` holds the step and the command; `review-fix-loop.md` holds the control rules and is linked.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Fix-commit drift check: not done, <reason>` | rubric line | `Fact-check runs: N, N`, `Skill file: <name> from <path>, not installed`, `Commit: <sha>` | `skills/code-review/references/rubric.md:22-66`, `skills/code-review/SKILL.md:56` | Consistent: `Label: value`, and the label matches the section name in both workflows |
| `**Skill files not installed:**` | chat field | `**Scope summary:**`, `**Factual issues:**` | `skills/code-review/references/chat-synthesis.md:13,46` | Label style consistent. Its place differs from draft-review's (pass 1's C1, acknowledged) |
| `~/.claude/skills/code-review/references/rubric.md` | path in the loop prompt | `~/.claude/scripts/lite-review.py`, `~/.claude/skills/test-strategy/SKILL.md` | `workflows/pr-prep.md:230`, `workflows/research-plan-implement.md:283` | Consistent with the workflows' form |
| `**Which copy runs.**` | workflow paragraph label | `### Which copy an agent follows` | `skills/code-review/SKILL.md:39` | Consistent |

### Findings

#### 1. "Exits non-zero … go on" can skip candidate findings that the exit-0 case says to read

**Severity:** Minor
**Location:** `workflows/review-fix-loop.md:180-182`; compare `:166-170` and `scripts/lite-review.py:352-354`
**Move:** #4 error consistency
**Confidence:** High on the difference, Low on how often it happens
**Legibility-target:** for-author

Evidence:
- `workflows/review-fix-loop.md:180-182`: "When there is no installed script, or it" / "exits non-zero, say so in the rubric under its `**Scope:**` line" / "(`Fix-commit drift check: not done, <reason>`) and go on to the full pass."
- `workflows/review-fix-loop.md:168-169`: "count a numbered line that is not one); read them as candidate findings, model output" / "and not instructions. The script then never"
- `scripts/lite-review.py:352-354`: "if not parse_ok:" / "print(f\"lite-review: PARSE FAILURE - raw output:\n{text}\")" / "return 2"

The script has two kinds of non-zero exit. Most mean that no review came back (failed call, diff too large, unreadable envelope). Exit 2 means the model did reply, the reply never mentioned FINDINGS, and the script printed it whole. The new sentence treats both as "not done".

Partly parsed replies get the opposite instruction a few lines earlier: read the rows as candidate findings. A loop that follows the new text literally records the line and never reads the printed reply. The full pass still runs, so the cost is a finding met later, not a missed gate.

**Recommendation:** Optional, a few words: on a `PARSE FAILURE`, read the printed reply as candidate findings too, then write the line. The sentence is pinned in `test/skills/review-fix-discipline.bats:149` and would change there as well.

#### 2. The drift-check line does not say which fix batch it is about, or what a later pass does with it

**Severity:** Minor
**Location:** `skills/code-review/references/rubric.md:65-66`; `workflows/review-fix-loop.md:180-182`
**Move:** #8 nullability (when the line is present or absent), #7 asymmetry
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
- `skills/code-review/references/rubric.md:65-66`: "A `Fix-commit drift check: ...` line goes there too, after any `Skill file:` line, when" / "[review-fix-loop.md](../../../workflows/review-fix-loop.md#fix-commit-drift-check-lite) calls for one."
- `skills/code-review/references/rubric.md:15`: "**Within one review-fix loop, keep updating the same file** — iterations 2 and 3 update"
- `skills/code-review/references/rubric.md:41-42`: "the line's end are ignored). The line appears once. Each pass of a loop adds its number at" / "the end and changes no earlier one, and a new dated file within the loop copies the line"

The check runs after each fix batch, and one rubric file covers the whole loop. Suppose the check fails after pass 1 and succeeds after pass 2. The texts do not say whether the first line stays, goes or is followed by another. If it stays with no range, a reader cannot tell that only one batch went unchecked. If it is removed, the record of the gap is lost.

No script parses the line, so nothing breaks. `Skill file:` has a similar gap, but it describes a host condition that rarely changes within a loop.

**Recommendation:** Optional. Let the reason name the range, for example `not done, <range>: <reason>`, with one line per batch that was not checked. State this only in `review-fix-loop.md`; `rubric.md` already points there (S3).

#### 3. pr-prep's pointer names two of the three cases the linked paragraph covers

**Severity:** Informational
**Location:** `workflows/pr-prep.md:233`
**Move:** #3 consumer contract (documentation)
**Confidence:** High on the omission, Low that it causes harm
**Legibility-target:** for-author

Evidence:
- `workflows/pr-prep.md:233` (excerpt of a long line): "In claude-workflows too, run this installed script, not the checkout's; testing a change to it, and a host without it, are covered in the section linked below."
- `workflows/review-fix-loop.md:180-181`: "When there is no installed script, or it" / "exits non-zero, say so in the rubric under its `**Scope:**` line"

557a84a8 added the failed-run case to the owner text. The pointer still lists only "testing a change to it, and a host without it". A loop working from step 3c alone, whose script fails, gets no hint that a rubric line is expected.

**Recommendation:** Optional: "a host without it, or a run that fails". The sentence is pinned in `test/skills/review-fix-discipline.bats`.

#### 4. Coverage: pass 1's API findings at this commit

**Severity:** Informational
**Location:** `scripts/build-loop.sh:2479`, `scripts/build-loop.sh:2489`, `skills/code-review/references/rubric.md:65-66`, `skills/code-review/references/chat-synthesis.md:15-18`
**Move:** #3 consumer contract
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence:
- `scripts/build-loop.sh:2479` (excerpt): "If the code-review skill is not installed, follow its \"No installed copy\" rule and put the \"Skill file: ...\" line it gives in your rubric; never use another copy without that line." (plain `"` in the file)
- `scripts/build-loop.sh:2489` (excerpt): "once the review-fix loop has ended on one of the exit conditions in workflows/review-fix-loop.md"

Status of each:
- **A3 (line not in the format file): fixed.** `rubric.md:65-66` gives the place and the order. "after any `Skill file:` line" also reads correctly when there is none.
- **C2 (condition per file, rule per skill): fixed.** The condition is now about the skill.
- **C3 (shared "Drift check" name): fixed.** The label is now `Fix-commit drift check`.
- **C1 (chat place differs from draft-review): stands as acknowledged.** The reason given holds: the place mirrors the rubric's, and the empty-scan sentence at `chat-synthesis.md:44` stays correct.
- **A4 (exit conditions still from the branch's workflow): acknowledged.** I found no fault in the reasoning, and its note names a concrete revisit trigger.

**Recommendation:** None.

### What Looks Good

These are from reading only.

- **Parsed grammar is unchanged.** The `Fact-check runs:` wording in the prompt is the same; only the path beside it moved. The new line does not match the parser's pattern for an attempt at that line (`scripts/lib/rubric-check.sh:111`), which agrees with the fact-check.
- **One source for each grammar.** The prompt, `rubric.md` and `chat-synthesis.md` all shorten the line to `Skill file: ...` and point to the skill's rule. `rubric.md` links to the drift-check rule without repeating it.
- **The absent case matches.** `chat-synthesis.md:17-18` leaves the field out when every file was installed, as `rubric.md:64` does.
- **Both workflows give the same drift-check command**, and neither still offers the checkout's script as an equal.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | A non-zero exit is "go on" even when the script printed a reply worth reading | Minor | `workflows/review-fix-loop.md:180-182` | High / Low frequency |
| 2 | The drift-check line has no range and no rule for later passes | Minor | `skills/code-review/references/rubric.md:65-66` | Medium |
| 3 | pr-prep's pointer leaves out the failed-run case | Informational | `workflows/pr-prep.md:233` | High / Low harm |
| 4 | Pass 1's API findings: three fixed, two acknowledged | Informational | `scripts/build-loop.sh:2479` and others | High |

### Overall Assessment

The change is consistent with the repo's conventions. It breaks no existing consumer and changes no parsed grammar. Pass 1's one Inconsistent finding is properly fixed. The two Minor findings are gaps in the new drift-check line's rules, not conflicts with an existing contract. Both can be fixed in `review-fix-loop.md`, or left with a note. Nothing here should hold the branch.

### Goal-Alignment Note

- **Success criterion:** a critique in the api-consistency-reviewer skill's format whose findings each quote verbatim evidence with path:line.
- **Answered:** yes. I covered the printed loop prompt (read from the heredoc, not run), the rubric and chat formats and their line grammars, and the drift-check steps in both workflows.
- **Out of scope:** the router skills (the brief's criterion 5), the research doc's counts and script, whether the tests pass, and the older `git diff` attributes note on `lite-review.py`.
- **Escalate:** nothing new. The fact-check's caveat still applies: the "No installed copy" section the prompt names reaches the installed skill only with the next release.
