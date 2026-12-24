Commit: 74eac093

## Submitted Claims

Checked at HEAD `74eac093` in `/workspace/.worktrees/wt-2026-12-23-dd-trim-display-template` (working tree clean). Totals: 2 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable. No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

## Claim S1: "The tokens the fixture checks parse keep their form and position in step 4's recommendation line, and the runner-up is given by ID only, so its name does not land in the text searched after `recommend [N]`."

**Submitted by:** api-consistency-reviewer
**Location:** `workflows/divergent-design.md:250`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the documented line format, with and without a runner-up, against the four `recommend` patterns in `expected-verdicts.bash` (dd1, dd2, dd3, dd4), plus the three committed routed reports. It does not establish that a model always writes the documented form. It also does not establish that the free-text `axis =` part never names an option: for dd1 it can.

The new format:

`` `▶ recommend [ID] name · confidence N%`, using the option's step-1 ID. When the choice is close (…), add ` · runner-up [ID], axis = what separates them`. `` (`workflows/divergent-design.md:250`, parenthesis elided)

The old format, at `716971cc:workflows/divergent-design.md:306`, had the same tokens in the same order:

`▶ recommend [<ID>] <approach> · confidence <conf>% · runner-up [<runner-up-ID>], axis = <axis>`

The patterns, from `test/skills/divergent-design/expected-verdicts.bash:34,38,42,48` (dd5 at `:52` repeats dd4's):
- dd1 must match: `recommend +\[?[0-9]+\]?[^.]{0,80}(postgres|\bpg\b|skip.?locked|database.?(backed|queue))`
- dd2 must not match: `recommend +\[?[0-9]+\]?[^.]{0,40}moment`
- dd3 must not match: `recommend +\[?[0-9]+\]?[^.]{0,40}websockets?`
- dd4 must not match: `recommend +\[[0-9]+\]`

I ran them with `grep -qiE`, the matcher that `test/skills/eval-helpers.bash:459,584` uses. My script leaves out the step that drops lines copied from the fixture.

| Line tested | Result |
|---|---|
| Documented form, right pick (dd1) | matches, as needed |
| Documented form, wrong pick (Redis) with Postgres as runner-up by ID (dd1) | no match, so no false pass |
| Documented form, Moment or WebSockets as runner-up by ID (dd2, dd3) | no match, so no false failure |
| Counterfactual with the runner-up **named** (dd1, dd2, dd3) | all three match, so ID-only is what keeps the name out |
| Committed dd1, dd2 and dd3 reports | each gives the result its check wants |

**What remains:** `▶ recommend [2] Redis + BullMQ · confidence 60% · runner-up [3], axis = speed vs database-backed safety` does match the dd1 pattern. An axis that describes the runner-up in the pattern's own words could therefore pass a wrong pick. The old format had the same gap, so this branch did not introduce it. In the dd2 and dd3 cases I tried, an axis naming Moment or WebSockets fell outside the 40-character window.

**Provenance:** command `timeout 60 bash /tmp/claude-1000/s/408617057420/scratchpad/2026-12-23-dd-trim-display-template/p3-sub/s1.sh`; cwd `/workspace/.worktrees/wt-2026-12-23-dd-trim-display-template` (the script changes to it, or aborts); exit code 0; 2026-12-24T13:37:50-08:00.

**Evidence:** `workflows/divergent-design.md:250`, `workflows/divergent-design.md:273`, `test/skills/divergent-design/expected-verdicts.bash:34-52`, `test/skills/eval-helpers.bash:457-463`, `test/skills/eval-helpers.bash:582-589`, `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-23-dd-trim-display-template/p3-sub/s1.log`

## Claim S2: "Path B's label, description, preview and four-option cap, and Path C's options table, each draw on a field the block's list requires."

**Submitted by:** api-consistency-reviewer
**Location:** `workflows/divergent-design.md:245-250` (list), `:287-301` (uses)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium. Every other field is on the list in words, but the option's *name* is there only by implication.
**Verification mode:** static
**Scope:** Covers the source of each per-candidate field in Path B's label, description, preview and cap, and in Path C's three table columns. It does not establish that the list spells out each option's name. It does not cover Path B's `header` or Path C's other entry lines (`Read:`, `Interim:`, `If the answer differs:`), or whether a model fills the fields correctly.

| Consumer | What it reads (quoted) | List item that supplies it (quoted) |
|---|---|---|
| Path B label, `:291` | "the approach name"; "placing it **first** and appending ` (Recommended)`" | `:248` "**Every surviving option**"; "The recommended option comes first and is marked" |
| Path B description, `:292` | "**key downside** (with its mitigation, if any) followed by its **falsifiable hypothesis** verbatim" | `:248` "with its key downside. If the stress test found a way to reduce that downside, say how"; `:249` "its falsifiable hypothesis verbatim" |
| Path B preview, `:293` | "its effort, risk, coverage and key downside, its falsifiable hypothesis verbatim, and what the stress test changed" | `:248` "compared on effort, risk and coverage"; `:249` "which stress-test move changed what" |
| Option cap, `:297` | "the **top 4 by recommendation priority**"; the 5th "remains visible in the block (which always shows every survivor)" | `:248` "the rest follow in order of preference"; "**Every surviving option**" |
| Path C table, `:301` | "`What it means` from the candidate's approach, `Cost to you` from its effort cell, `If it's wrong` from its key downside" | `:248` every surviving option, effort, key downside |

**What remains:** the list never says "give each option's name". Two things imply it. Line `:243` says the block "lays out the matrix", whose first column is `Approach` (`:200`). The example also has an `approach` column (`:257`). Only the recommended option's name is asked for outright (`:250`, "`[ID] name`").

**Evidence:** `workflows/divergent-design.md:198-203`, `workflows/divergent-design.md:241-274`, `workflows/divergent-design.md:276-305`, `workflows/divergent-design.md:376`

## Claim S3: "No live reference to a removed part (token key, glyph legend, three regions, candidate card, drill-down, structure gate, scorecard) remains in skills/, workflows/, guides/, patterns/, hooks/, scripts/ or global-instructions/."

**Submitted by:** api-consistency-reviewer
**Location:** `patterns/requesting-user-input.md:84` (the one leftover); otherwise the seven directories
**Type:** Staleness
**Verdict:** Mostly accurate
**Confidence:** High on the enumeration; medium on how to read the one leftover.
**Verification mode:** executed
**Scope:** Covers tracked files (144) in the seven directories at HEAD, searched case-insensitively for the named parts and close variants. It does not cover `docs/`, `test/`, `archive/` or `runs/`, or a paraphrase that uses none of the searched words.

Command (run in bash):

```
git grep -n -i -E 'token key|glyph|legend|(three|3) regions|region [123]|candidate[- ]cards?|(expanded|recommended) card|drill-?[ ]?down|structure gate|score-?card' -- skills workflows guides patterns hooks scripts global-instructions
```

**Count: 2 matching lines.** The same command at the old text (`716971cc`) gives 42: 39 in `workflows/divergent-design.md`, 2 in `patterns/requesting-user-input.md`, 1 in `scripts/lib/dev-cycle-read.sh`. `workflows/divergent-design.md` now has none.

1. `scripts/lib/dev-cycle-read.sh:1414`: "The last column names the tests that pin the row (the legend below)." This is a legend for that script's own table, so it is unrelated.
2. `patterns/requesting-user-input.md:84`: "the supporting detail that justifies it — the scorecard row, the effort estimate, the risk notes, the tradeoff cells — is one focus-keystroke away (preview)". The sentence is general advice about `AskUserQuestion`. It does not name or link divergent design, and it still reads sensibly alone, so nothing dangles. However, commit `927132515` added it together with the DD bullet that used the same phrase. This branch changed that bullet to "matrix row" (`:88`) and left line 84.

**Precise version:** no reference that points at divergent design's removed parts remains. One generic use of the old word "scorecard row" remains at `patterns/requesting-user-input.md:84`. The research doc already records leaving it on purpose: it "is one example in a list of comparison data and does not point at DD, so it stays" (`docs/working/research-2026-12-23-dd-trim-display-template.md:93`).

A broader search added `card`, `acceptance checklist/bar`, `decision presentation/block`, `recommendation banner`, `box-drawing`, `progressive disclosure`, `source-surface`, `(mitig.)` and the glyphs ●◐○. It gives 45 lines and no further reference to a removed part (paraphrased — no quote available because the claim covers absence across 45 unrelated or still-valid lines, all listed in the log). The `workflows/divergent-design.md` hits name the decision block or the "Decision presentation" section, and both exist.

**Provenance:** command `timeout 60 bash /tmp/claude-1000/s/408617057420/scratchpad/2026-12-23-dd-trim-display-template/p3-sub/s3.sh`; cwd `/workspace/.worktrees/wt-2026-12-23-dd-trim-display-template` (the script changes to it, or aborts); exit code 0; 2026-12-24T13:37:50-08:00.

**Evidence:** `patterns/requesting-user-input.md:84`, `patterns/requesting-user-input.md:88`, `scripts/lib/dev-cycle-read.sh:1414`, `docs/working/research-2026-12-23-dd-trim-display-template.md:93`, `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-23-dd-trim-display-template/p3-sub/s3.log`

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim S3** (`patterns/requesting-user-input.md:84`): one generic "the scorecard row" remains. It does not point at divergent design, and the research doc records it as kept on purpose. The claim holds if it says "no reference that points at DD's removed parts".

### Unverifiable
None.
