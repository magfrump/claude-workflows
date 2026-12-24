Commit: b0306366

# API Consistency Review — fix/loop-prompt-installed-rubric

**Scope:** `git diff 4e7d61e5..HEAD` (whole branch, one commit, b0306366)
**Date:** 2026-12-24
**Based on:** the pass 1 fact-check results quoted in shared.md (0 Incorrect, 0 Stale, 3 Mostly Accurate). I did not re-verify them. This was a static review; I ran no tests.

### Baseline Conventions

- **Rubric lines have one owner.** `skills/code-review/references/rubric.md` states every extra line a rubric may carry, with its place: `Commit:`, marker lines, `Fact-check runs:` (`:32-53`) and `Skill file:` (`:61-64`). It then says "**Use this exact format.**" (`:66`).
- **`Skill file:` grammar has one owner.** It is `skills/code-review/SKILL.md:50-57`. Other texts write `Skill file: ...` and link there.
- **Chat formats mirror each other.** `code-review` and `draft-review` both have a "Coverage and Escalations" section with the same bullets and the same empty-scan sentence.
- **Paths to installed files.** Workflows, router skills and script calls use `~/.claude/...`. The two orchestrator skills use `$HOME/.claude/...` when they brief agents.
- **The loop prompt states a rule in brief and names its owner** (a skill, workflow or decision-log row).

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Drift check: not run, no installed lite-review.py` | rubric line | `Fact-check runs: N, N`, `Skill file: ...`, `Commit: <sha>` | `skills/code-review/references/rubric.md:22-64` | The `Label: value` shape is consistent. It is not registered in the format's owner (Finding 1), and the label is shared with another check (Finding 4). |
| `**Skill files not installed:**` | chat field | `**Scope summary:**`, `**Factual issues:**`; sibling: a bullet under Coverage and Escalations | `skills/code-review/references/chat-synthesis.md:13,46`; `skills/draft-review/SKILL.md:387` | Label style is consistent. Placement differs from the sibling format (Finding 2). |
| `~/.claude/skills/code-review/references/rubric.md` | path in the loop prompt | `~/.claude/scripts/lite-review.py`, `~/.claude/skills/test-strategy/SKILL.md` | `workflows/*.md` | Consistent with the majority form |
| `**Which copy runs.**` | workflow paragraph label | `### Which copy an agent follows` | `skills/code-review/SKILL.md:39` | Consistent |

### Findings

#### 1. The new `Drift check:` rubric line is missing from the rubric's format file

**Severity:** Inconsistent
**Location:** `workflows/review-fix-loop.md:180-181`; the format's owner is `skills/code-review/references/rubric.md:61-66`
**Move:** #3 consumer contract, #7 asymmetry
**Confidence:** High on the omission, Medium on its impact
**Legibility-target:** for-author

Evidence:
- `workflows/review-fix-loop.md:180-181`: "With no installed script, skip the check, say" / "so in the rubric under its `**Scope:**` line (`Drift check: not run, no installed lite-review.py`),"
- `skills/code-review/references/rubric.md:62-63`: "gives (`Skill file: ...`) goes directly" / "under the template's `**Scope:**` line, above any Carried forward table."
- `skills/code-review/references/rubric.md:66`: "**Use this exact format.**"

Every other non-template rubric line is described in `rubric.md`. This one is defined only in a workflow, so a loop or reader using `rubric.md` as the format will not find it. The prompt now sends loops to the installed `rubric.md` for their rules, so the gap matters more after this change.

Both lines also claim the space under `**Scope:**`, and no order is given. They are likely to occur together, because a host with no installed skills probably has no installed script either. The gate does not read the line, so nothing breaks.

**Recommendation:** Add one sentence to `rubric.md` after `:64`. It should say that a `Drift check:` line may follow any `Skill file:` lines, and link to review-fix-loop.md's drift-check section for when and how. Do not restate the rule there (S3).

#### 2. The chat place for `Skill file:` differs from the sibling chat format

**Severity:** Minor
**Location:** `skills/code-review/references/chat-synthesis.md:15-18`
**Move:** #7 asymmetry (naming-shaped)
**Confidence:** High on the difference, Low that it causes harm
**Legibility-target:** for-author

Precedent: a `Skill file:` bullet inside "Coverage and Escalations" used in `skills/draft-review/SKILL.md:387`

Evidence:
- `skills/code-review/references/chat-synthesis.md:15`: "**Skill files not installed:** Directly under the scope summary, one `Skill file: ...` line for"
- `skills/draft-review/SKILL.md:387`: "- For each skill file that is not the installed one: its `Skill file:` line (see [Which copy an agent follows](#which-copy-an-agent-follows))."
- `skills/draft-review/SKILL.md:389`: "If the scan surfaced nothing and every skill file was the installed one, render this section with a single line:"

The two orchestrators otherwise share this layout. Someone reading both kinds of output must look for the same line in two places. The code-review placement has a merit: it mirrors the rubric's place under Scope, and it leaves the empty-scan sentence at `chat-synthesis.md:44` correct as written.

**Recommendation:** Leaving it is acceptable. If you want the formats aligned, use draft-review's bullet and also carry over its empty-scan condition. The new test in `test/skills/subagent-context-delivery.bats` pins the current wording and would change too.

#### 3. The prompt's missing-file condition does not match the condition of the rule it names

**Severity:** Minor
**Location:** `scripts/build-loop.sh:2479`; the rule is `skills/code-review/SKILL.md:50-57`
**Move:** #3 consumer contract, #8 nullability
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
- `scripts/build-loop.sh:2479` (excerpt of one long line): "If it does not exist, follow the code-review skill's \"No installed copy\" rule and put the \"Skill file: ...\" line it gives in your rubric" (the quotation marks are plain `"` in the file)
- `skills/code-review/SKILL.md:50`: "**No installed copy** (skills not installed on this host, or a skill the branch adds): take the"
- `skills/code-review/SKILL.md:53-54`: "Its own files then come from that same copy, and its" / "line covers them."

In the prompt, "it" is one reference file, `rubric.md`. The rule applies to a whole skill and assigns reference files to the same copy as the skill file.

- **Whole skill missing:** the two agree, and the line's `<name>` is `code-review`.
- **`SKILL.md` installed but `rubric.md` missing** (a partial or older install): the prompt triggers the rule, but the rule has no answer. It says the skill's files come from the installed copy, and it does not say what `<name>` would be.

This case is unlikely.

**Recommendation:** Key the condition to the skill, for example "If the code-review skill is not installed, follow its 'No installed copy' rule…". Update the matching string in `test/scripts/build-loop-dispatch.bats`. If you want the missing-file case covered as well, put it in the skill's rule, not in the prompt.

#### 4. "Drift check" already names a different check in the dev cycle

**Severity:** Informational
**Location:** `workflows/review-fix-loop.md:181`
**Move:** #2 naming
**Confidence:** High on the shared name, Low on harm
**Legibility-target:** for-author

Precedent: "Fix-commit drift check" used in `workflows/pr-prep.md:227` and `workflows/review-fix-loop.md:130`

Evidence:
- `workflows/review-fix-loop.md:181`: "`Drift check: not run, no installed lite-review.py`"
- `skills/dev-cycle/SKILL.md:712`: "**Drift check** (D2). For each sampled merge a build loop made (a `--merge` commit, with a"

The dev cycle's Drift check compares design decisions with the constraints file. It samples the same build-loop merges whose rubrics could carry this line. The line names `lite-review.py`, which removes most of the ambiguity.

**Recommendation:** Optional. `Fix-commit drift check: not run, …` would match the section's own name. If you change it, update the string in `test/skills/review-fix-discipline.bats` and in the research doc's "For the dev cycle" section.

#### 5. The prompt still names one judging text by a relative path (disclosed, out of scope)

**Severity:** Informational
**Location:** `scripts/build-loop.sh:2489`
**Move:** #7 asymmetry
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

Evidence:
- `scripts/build-loop.sh:2489`: "- \"handoff: ready\", once the review-fix loop has ended on one of the exit conditions in workflows/review-fix-loop.md and your final change sets your brief's Status line from open to done;" (plain `"` in the file)
- `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md`, "The router skills (not changed)": "The prompt's `handoff: ready` line also names `workflows/review-fix-loop.md` by a relative path; it was left alone because it belongs to this choice."

Within one prompt, the severity rules come from the installed copy and the exit conditions from the worktree's. The author disclosed this and tied it to the router-skill choice that criterion 5 of the brief excludes.

**Recommendation:** None on this branch. Carry it into the follow-up brief the research doc proposes.

### What Looks Good

- The prompt's new path uses the `~/.claude/...` form that the workflows and router skills already use.
- The prompt and `chat-synthesis.md` abbreviate the line as `Skill file: ...` and point to the skill's rule, as `rubric.md` does. The grammar still has one source.
- The `Fact-check runs:` text the gate parses is unchanged; only the path beside it moved.
- Both workflows give the same drift-check command. The missing-script case and the test route live only in `review-fix-loop.md`, and `pr-prep.md` links there.
- Leaving out the chat field when all files were installed matches `rubric.md:64`: "A review whose agents all followed installed files needs no line."

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `Drift check:` line missing from the rubric's format file; no order against `Skill file:` | Inconsistent | `workflows/review-fix-loop.md:180-181` | High / Medium impact |
| 2 | Chat place for `Skill file:` differs from draft-review's | Minor | `skills/code-review/references/chat-synthesis.md:15-18` | High / Low harm |
| 3 | Prompt's condition is per file, the rule's is per skill | Minor | `scripts/build-loop.sh:2479` | Medium |
| 4 | "Drift check" also names a dev-cycle check | Informational | `workflows/review-fix-loop.md:181` | High / Low harm |
| 5 | Ready line still names a workflow by relative path (disclosed) | Informational | `scripts/build-loop.sh:2489` | High |

### Overall Assessment

The change is consistent with the repo's conventions and breaks no existing consumer. No parsed line changes its grammar. The one finding worth fixing here is Finding 1: a new rubric line should be listed in the file that owns the rubric format, and one sentence does it. Finding 3 is a small wording fix. Findings 2 and 4 can stand as they are.

### Goal-Alignment Note

- **Success criterion:** a critique in the api-consistency-reviewer skill's format whose findings each quote verbatim evidence with path:line.
- **Answered:** yes. I covered the printed loop prompt, the rubric and chat formats and their line grammars, and the drift-check steps in both workflows. Finding 5's second quote is cited by section name, not line number.
- **Out of scope:** the router skills (criterion 5), the research doc's counts and script, and whether the tests pass.
- **Escalate:** the installed `code-review/SKILL.md` on this machine has no "No installed copy" text (grep found none). This agrees with the fact-check's caveat on Claim 14: the prompt's pointer resolves in the installed skill only after the next release. The installed `rubric.md` does exist here, so that branch of the prompt would not trigger on this machine now.
