# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-29-text-only-review-edge-cases`)
**Scope:** full branch diff, `git diff main...HEAD` (merge base 01a51b2e)
**Commit:** b3000950
**Replication:** k=1 (text-only scope, decision log 100)
**Checked:** 2026-12-29
**Total claims checked:** 12
**Summary:** 10 verified, 1 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

No changed instruction in the skill or the workflow is wrong. The two faults are in the commit message (a line count) and the research doc (an incomplete list).

**Provenance for every `executed` claim.** Working directory: the checkout above. Time: 2026-12-30T00:57:45Z to about 00:58Z (sandbox clock, UTC). Scripts and output are in `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-text-only-review-edge-cases/fc/`. Except for the bats run, output is quoted inline, as the brief asked, and not saved to a file.

- **P1:** `python3 <fc>/probe.py`, exit 0. It takes the scope command out of HEAD's skill file and runs it in a scratch repo, on `a.md` plus one other file. It also compares the old and new text.
  ```
  command identical: True | condition 2 identical: True
  [False, False, True, False] Raw output that an agent saves for the branch to c
  [False, False, True, False] **Skip neither the security nor the API-consistenc
  [False, False, False, True] In that case, first remove the `Loop closed at` li
  [False, False, False, True] On a send-back leave that line
  docs/reviews/execution-logs/run.md -> text-only exit 0
  docs/reviews/execution-logs/run.log -> full exit 0
  docs/reviews/execution-logs/run.txt -> full exit 0
  docs/reviews/screenshots/a.png -> full exit 0
  docs/reviews/execution-logs/p.sh -> full exit 0
  ```
  List order: old skill, old workflow, new skill, new workflow. Whitespace is flattened, so line wraps cannot hide a match.
- **P2:** the size command of `workflows/pr-prep.md:91` with `BASE=main`. Output: `19`.
- **P3:** `timeout 60 scripts/confine-tests.sh --probe`, exit 3. First line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`
- **P4:** `timeout 110 bats test/skills/code-review-factcheck-replication.bats`, exit 0: 21 `ok`, no `not ok`. Output in `<fc>/bats.txt`.

---

## Claim 1: "Size: 18 code lines against main"

**Location:** commit message of `b3000950`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at b3000950 under the project's own size rule; does not establish which earlier state gave 18.
**Legibility-target:** for-author

The count is 19. `git diff --numstat main...HEAD`, without `docs/`, gives:

```
7	2	skills/code-review/SKILL.md
8	0	test/skills/code-review-factcheck-replication.bats
1	1	workflows/review-fix-loop.md
```

The rule adds insertions and deletions, `awk '{ n += $1 + $2 } END { print n+0 }'` (`workflows/pr-prep.md:91`), and prints 19 (P2).

**In practice:** nothing goes wrong. The limits are about 400 and 800 lines, so no gate decision changes. The record is off by one. The next commit's `Size:` line can carry the right count.

**Evidence:** `workflows/pr-prep.md:88-92`, `workflows/review-fix-loop.md:99`, P2

---

## Claim 2: "Saved raw output goes in a .md file, so it no longer turns a text-only branch into a full one. A late fix to an optional item removes the 'Loop closed at' line, so the fact-check count goes on. The rule that keeps two critics when only condition 2 fails now stands in Stage 1.5." and "the orchestrator briefs the agents from the skill"

**Location:** commit message of `b3000950`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each sentence matches the diff and that the skill holds the briefing steps; does not establish that agents will follow the new rule.
**Legibility-target:** for-orchestrator-synthesis

The three sentences match Claims 9 to 12. The skill does hold the briefing steps: "For each critic agent, you MUST:" (`skills/code-review/SKILL.md:973`) and "For each of the three replicate agents:" in Stage 1.

**Evidence:** `skills/code-review/SKILL.md:200-202`, `skills/code-review/SKILL.md:871-872`, `skills/code-review/SKILL.md:973`, `workflows/review-fix-loop.md:87`

---

## Claim 3: the departure table (report's proposal, what was done, why)

**Location:** `docs/working/research-2026-12-29-text-only-review-edge-cases.md:19-23`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three "Report's proposal" cells and the described placement; does not establish that the chosen places are the best ones. The last clause of row 3 is Claim 7.
**Legibility-target:** for-orchestrator-synthesis

The proposals are given correctly (all in `docs/working/research-2026-12-29-post-hoc-review-four-merges.md`):

- F3: "**Add to "Text-only branches" in `workflows/review-fix-loop.md:77`:**".
- F6: "first remove the `Loop closed at` line the last pass wrote. On a send-back leave it: the exemption above reads it."
- F9: "Move it to the start of Stage 1.5", with "on each pass that reaches Stage 2".

The new sentence stands directly after the two gating signals (`skills/code-review/SKILL.md:862-872`), as the table says. The old one is gone from the scope section.

**Evidence:** `docs/working/research-2026-12-29-post-hoc-review-four-merges.md:66-75`, `docs/working/research-2026-12-29-post-hoc-review-four-merges.md:91-95`, `docs/working/research-2026-12-29-post-hoc-review-four-merges.md:113-120`, `skills/code-review/SKILL.md:862-872`

---

## Claim 4: "Other places that say how to save output." (names code-fact-check, `rubric.md` and dependency-upgrade)

**Location:** `docs/working/research-2026-12-29-text-only-review-edge-cases.md:27`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a search of `skills/`, `workflows/`, `guides/` and `patterns/` for save-output instructions; does not cover wording that names no output, capture, log or screenshot.
**Legibility-target:** for-author

What it says of the three places is right:

- `skills/code-fact-check/SKILL.md:237`: "captured to a file (e.g., under `docs/reviews/execution-logs/`)", no file type.
- `skills/code-review/references/rubric.md:629`: "output captured under `docs/reviews/execution-logs/`", no file type.
- `skills/dependency-upgrade/SKILL.md:60`: "captured to `docs/reviews/{branch}/evidence/{n}-{cmd-slug}.txt`". The new rule overrides this, and Step 5 "selects no critic" on a text-only scope (`skills/code-review/SKILL.md:196`), so it runs only with `--include`.

The list misses a fourth place, `skills/ui-visual-review/references/runtime-verification.md:33-34`:

> 4. Save screenshots to `docs/reviews/screenshots/` with naming convention:
>    `{component}-{viewport}-{state}.png`

A PNG cannot go "in a `.md` file, in a code block", and a committed one prints `full` (P1).

**In practice:** this arises only when someone adds `--include ui-visual-review` on a text-only branch and commits the screenshots. The agent then has an instruction it cannot follow, or the branch gets the full review, which errs toward more review. The precise version adds ui-visual-review to the list and says that images are not covered.

**Evidence:** `skills/code-fact-check/SKILL.md:235-239`, `skills/code-review/references/rubric.md:622-631`, `skills/dependency-upgrade/SKILL.md:55-60`, `skills/ui-visual-review/references/runtime-verification.md:26-34`, P1

---

## Claim 5: "The command is unchanged byte for byte, and so is condition 2, so no branch newly qualifies." (and the rest of the walk-through table)

**Location:** `docs/working/research-2026-12-29-text-only-review-edge-cases.md:35-41`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers identity of the command block and of condition 2 between 01a51b2e and HEAD, and the "Not edited" rows; does not establish how a reader judges condition 2 on a real branch. The Stage 1.5 row is Claim 10.
**Legibility-target:** for-orchestrator-synthesis

P1 prints `command identical: True | condition 2 identical: True`. The diff has no line in `workflows/pr-prep.md`, `scripts/` or the dev-cycle skill (paraphrased — no quote available because the claim covers absence of changes; `git diff` on those paths is empty).

The pass-count cell is right too: "a `Loop closed at` line resets the review range, not this counter" (`workflows/review-fix-loop.md:30`).

**Evidence:** `skills/code-review/SKILL.md:166-184`, `workflows/review-fix-loop.md:30`, P1

---

## Claim 6: the four F6 cases, and "The send-back block … needs a `Loop closed at` line equal to `Commit:`, or it exits 1"

**Location:** `docs/working/research-2026-12-29-text-only-review-edge-cases.md:43-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four cases and the block's two checks on the line, by reading; does not establish that the block exits 0 on any given send-back, since it has further checks.
**Legibility-target:** for-orchestrator-synthesis

- **Late fix:** gives `1, 1`; see Claim 11.
- **No fix, or records only:** the first pass is the last when "its fixes, if any, touch only the branch's own records" (`workflows/review-fix-loop.md:83`). The line stays.
- **Sent back:** the line stays, and the next review pass "writes the line afresh with its own number" (`skills/code-review/references/rubric.md`, the `Fact-check runs:` paragraph). When the block exits 0, no review pass follows and the count does not move.
- **Full rules:** "No pass reads a fix … that comes after the pass that ends the loop" (`workflows/review-fix-loop.md:63`), so no late-fix pass exists there.
- **The block:** `case $REVIEWED in ''|*[!0-9a-f]*) exit 1 ;; esac` and the comparison with `$STAMP` that ends `|| exit 1` (`workflows/review-fix-loop.md:39-40`; excerpt ends :40; the block continues to :44 — read).

**Evidence:** `workflows/review-fix-loop.md:34-47`, `workflows/review-fix-loop.md:63`, `workflows/review-fix-loop.md:83`, `skills/code-review/references/rubric.md:24-46`

---

## Claim 7: "Stage 1.5 is not reached on a pass that skips the critics"

**Location:** `docs/working/research-2026-12-29-text-only-review-edge-cases.md:23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fact-check trigger of the first-red short-circuit; does not cover the critic-stage trigger, which fires after Stage 1.5 and skips only a second wave.
**Legibility-target:** for-orchestrator-synthesis

"If Stage 1 already yields a behavioral 🔴, skip the Stage-1.5/Stage-2 critic panel for this pass (all of it, except the security critic when mechanic 7 applies)" (`skills/code-review/SKILL.md:791-793`). Under mechanic 7, security runs "whatever Stage 1.5 would decide" (`:846`), so that exception does not depend on Stage 1.5 either.

**Evidence:** `skills/code-review/SKILL.md:791-793`, `skills/code-review/SKILL.md:802-806`, `skills/code-review/SKILL.md:841-848`

---

## Claim 8: the "Tests" section (new assertion text absent at 01a51b2e; two fixture cases; probe exits 3)

**Location:** `docs/working/research-2026-12-29-text-only-review-edge-cases.md:63-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers absence of the four new strings from both old files, the two fixture results, the probe's exit code and first line, and a green run of the one changed test file; does not establish the full suite or the hermeticity lint, which I did not run.
**Legibility-target:** for-orchestrator-synthesis

P1 shows all four strings absent from both files at 01a51b2e and present in the right file at HEAD. "Both pass on the old text too" follows from the command being identical. P3 matches the quoted line and exit code. P4 is green.

**Evidence:** `test/skills/code-review-factcheck-replication.bats:251-252`, `test/skills/code-review-factcheck-replication.bats:329-352`, P1, P3, P4

---

## Claim 9: "Raw output that an agent saves for the branch to commit goes in a `.md` file, in a code block, whatever file type its own skill names: a `.log` or `.txt` file makes the scope `full`."

**Location:** `skills/code-review/SKILL.md:200-202`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `.md`, `.log` and `.txt` under `docs/reviews/execution-logs/`; does not establish that every kind of saved output fits in a `.md` file (images do not, Claim 4), and every other non-test file type also prints `full`.
**Legibility-target:** for-orchestrator-synthesis

P1: `run.md -> text-only`, `run.log -> full`, `run.txt -> full`. No instruction found contradicts the rule for text output. The fact-check skill asks only that "the reader must be able to open the captured output" (`skills/code-fact-check/SKILL.md:238-239`), which a `.md` file meets. The one skill that names a text file type, dependency-upgrade, is overridden by "whatever file type its own skill names".

**Evidence:** `skills/code-review/SKILL.md:170-176`, `skills/code-review/SKILL.md:189-207`, `skills/code-fact-check/SKILL.md:235-241`, P1

---

## Claim 10: "**Skip neither the security nor the API-consistency critic** on a change that passes the command of the text-only scope but gets the full review because of its condition 2."

**Location:** `skills/code-review/SKILL.md:871-872`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers equivalence with the removed parenthesis in the five cases below; does not establish that the later skip table repeats the exception (it does not, so the reader must carry this sentence forward).
**Legibility-target:** for-orchestrator-synthesis

The removed text was "one that fails only condition 2 still gets the security and API-consistency critics, whatever Stage 1.5 says".

| Case | Old text | New text | Review lost? |
|---|---|---|---|
| Condition 2 fails | Both critics kept | Both critics kept | No |
| Doubt about condition 2 | Full review; "fails" left the critics unclear | "gets the full review because of its condition 2" covers a doubt | No, clearer |
| `--exclude`, `--only` | Overrode Stage 1.5 only | Bars a Stage 1.5 skip only. The set entering is "whatever survived Step 5 selection + user overrides", and the stage "never *promotes* a critic" (`:876`) | No |
| `--all-critics` | Stage 1.5 skipped, all core critics run | Same (`:920`) | No |
| Short-circuited loop pass | Overrode "Stage 1.5", not the short-circuit | Stage 1.5 not reached (Claim 7) | No. At most one such pass per loop, and the final pass runs the panel |

**Evidence:** `skills/code-review/SKILL.md:163-164`, `skills/code-review/SKILL.md:306-311`, `skills/code-review/SKILL.md:791-815`, `skills/code-review/SKILL.md:858-920`

---

## Claim 11: "In that case, first remove the `Loop closed at` line the clean pass wrote, so that the next pass adds to the rubric's `Fact-check runs:` line and does not start it again."

**Location:** `workflows/review-fix-loop.md:87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a clean first pass followed by a fix to delivered text, and other readers of the line; does not settle a Consider fix made after a clean second pass, where no further pass is due and "the clean pass" could be misread as that one.
**Legibility-target:** for-orchestrator-synthesis

The walk:

1. **Pass 1 is clean.** It "adds `Loop closed at <reviewed HEAD sha>` under the rubric's `Commit:` line" (`skills/code-review/SKILL.md:149-150`) and writes `Fact-check runs: 1`.
2. **A Consider fix changes delivered text.** The agent removes the line.
3. **Pass 2 finds no line,** so Step 1's new-loop branch, "If that file carries a `Loop closed at <sha>` line" (`:143`), does not apply. The pass "adds its number at the end and changes no earlier one" (`skills/code-review/references/rubric.md`). Result: `1, 1`, the value rubric.md gives for a text-only branch's two passes.

Nothing else breaks:

- **Review range:** a text-only pass always reviews the full branch (`skills/code-review/SKILL.md:203-204`), so removing the line does not narrow it.
- **Short-circuit marker:** a text-only pass "never short-circuits". Keeping a marker from earlier full-rules passes is right, since the loop is the same one.
- **Send-back block:** the old text had pass 2 remove the line as well, as a new loop. In both versions the line is back after pass 2 only if pass 2 is clean.
- **Scripts:** nothing under `scripts/` or `hooks/` reads `Loop closed at` (paraphrased — no quote available because the claim covers absence of matches). `scripts/lib/rubric-check.sh` reads only the `Fact-check runs:` line.

**In practice, for the residue:** an agent that wrongly removes the line after a clean second pass loses the send-back exemption and must record a cap decision. That is extra work, not lost review. The paragraph's context, a clean pass that would have ended the loop until the fix made another due, makes the misreading unlikely.

**Evidence:** `skills/code-review/SKILL.md:132-151`, `skills/code-review/SKILL.md:203-206`, `skills/code-review/SKILL.md:831-840`, `skills/code-review/references/rubric.md:15-46`, `workflows/review-fix-loop.md:81-87`

---

## Claim 12: "On a send-back leave that line: the exemption above reads it."

**Location:** `workflows/review-fix-loop.md:87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the block reads the line and fails without it; does not establish that the exemption applies to every send-back (it is for a branch "at its review cap").
**Legibility-target:** for-orchestrator-synthesis

The block has `REVIEWED=$(grep '^Loop closed at ' "$RUBRIC" | cut -d' ' -f4)` (`workflows/review-fix-loop.md:38`), and "a missing `Loop closed at` line's included" is a non-zero exit that leads to the cap decision (`:47`).

It is unambiguous enough to act on. "Send-back" is the term used at `:32`, the file has only one send-back exemption, and "that line" is the `Loop closed at` line of the sentence before.

A branch sent back after a single clean pass is below its cap, so the stated reason does not apply to it. The instruction is still right there: leaving the line makes the next pass start a new count, as today.

**Evidence:** `workflows/review-fix-loop.md:30-47`, `workflows/review-fix-loop.md:87`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (commit message of `b3000950`): says 18 code lines; the size rule's command prints 19. No effect on any gate. Put the right count in the next commit's `Size:` line.

### Stale
- None.

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-29-text-only-review-edge-cases.md:27`): the list of places that say how to save output misses `skills/ui-visual-review/references/runtime-verification.md:33-34`, which names `.png`. Add it, and say that images are not covered.

### Unverifiable
- None.

The hallucination log needs no new entry: Claim 1 is a miscount, not a fabricated symbol or behaviour. I edited no tracked file, and no probe is left running.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report in the code-fact-check format, returned complete as your final message (do NOT write a report file; the orchestrator saves it).
- Answered: yes, all six listed points checked
- Out of scope: the full test suite and the hermeticity lint (not run); whether agents will follow the new rules
- Escalate: nothing
