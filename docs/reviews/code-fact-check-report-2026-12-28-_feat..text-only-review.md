Commit: ea65edaf

# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-text-only-review`)
**Scope:** `git diff main...HEAD` on feat/text-only-review, full branch (review pass 2, the confirming pass)
**Checked:** 2026-12-28
**Total claims checked:** 20
**Summary:** 11 verified, 7 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable
**Commit:** ea65edaf
**Replication:** k=3

Merged from the r1, r2 and r3 reports of this name, most severe verdict first. `S` and SCRATCH are the scratch folders those reports name.

---

## Claim 1: "one fact-check run, the security critic and the API-consistency critic on each pass, and at most two passes, or three when the second finds a red, leaves one open, or finds three or more red and amber faults in the delivered text"

**Location:** `docs/decisions/log.md:123`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement of row 100's rule, its "one clean pass" sentence, the row 90 note and the owner quote with the two rule files; does not establish the replay figures (Claim 2) or that a session follows the text.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

- The workflow says the same: "It is the third only when the second raised a Must Fix finding, left one open, or raised three or more Must Fix and Must Address findings in the text the branch delivers" (`workflows/review-fix-loop.md:82`).
- It also says "So one clean pass ends the loop, after one fact-check run and two critics" (`:86`).
- Row 90 carries "(Narrowed by row 100 for text-only changes.)", and the owner's words match `docs/roadmap.md` item 3.

**Evidence:** `docs/decisions/log.md:123`, `workflows/review-fix-loop.md:81-86`, `skills/code-review/SKILL.md:188-193`

---

## Claim 2: "This rule keeps about 33 of the 36, both red ones among them, for about half the review tokens" (from "a replay of five such branches")

**Location:** `workflows/review-fix-loop.md:88`; also `docs/decisions/log.md:123` ("it keeps about 33 of the 36 ... for 49% of the review tokens", "five text-only branches") and `docs/roadmap.md:102` ("The rule is ... about 33 of 36 faults kept")
**Type:** Behavioral / Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the rule as now written applies to the five replayed branches; does not dispute the arithmetic for candidate (d) if it were applied to all five (Claims 4 to 6 verify that).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r3: "docs/push-rule-in-workflows" is arguable too, it changed command blocks no test runs · r2: "feat/merge-entry-open-points" is arguable, its test does more than pin

The mechanism fails for one branch of the five. Condition 2 says each of these "means the full review", and lists "a `.md` file that a script reads for settings or rules (in claude-workflows, `docs/dev-cycle.md` and `docs/constraints.md`)" (`skills/code-review/SKILL.md:178-182`).

`feat/loop-spend-approval` (ecd983c8) changes `docs/dev-cycle.md`. Its first commit, 391df3ad, already did, so the file was in the diff at all three reviewed tips (391df3ad, 2db38759, 2f16eca3). The scope command prints `text-only` for this branch, but condition 2 overrides it.

That branch holds 15 of the 36 faults and one of the two reds. It is also the branch that motivated the count trigger. Recomputed from the research doc's own tables:

| Reading | Faults kept | Reds | Cost |
|---|---|---|---|
| As stated: (d) on all five | about 33 of 36 | 2 of 2 | 12.87 of 26.01 (49%) |
| Rule as written: full review for that branch, (d) for the other four | about 34 of 36 | 2 of 2 | 15.54 of 26.01 (60%) |
| (d) on the four branches the rule covers | about 19 of 21 | 1 of 1 | 8.89 of 19.36 (46%) |

- The direction holds: most faults are kept at a lower cost. The figures and the phrase "five such branches" do not hold for the shipped rule.
- The research doc's row for (d) is right as a candidate's figure. The doc does not say that condition 2 would exclude the branch. It says only that changes "outside `docs/`" are Markdown and tests (`docs/working/research-2026-12-28-text-only-review.md:12`).
- **Smaller doubt, not carrying the verdict.** Condition 2 also excludes "a test that does more than pin the changed text or run a command it quotes".
  - `feat/loop-spend-approval`'s new test drives `build-loop.sh --cycle-diff` and `dev-cycle.sh --check-answer` over fixtures.
  - `feat/merge-entry-open-points`, the other red-bearing branch, has a test that runs the quoted git command and also `--check-answer` on specimen entries.
  - Under "a doubt about either means the full review", that second branch is arguable too.
- **Fix:** say that one of the five would now get the full review, and give the figures for the shipped rule. Or narrow condition 2 to the lines the scripts read, if that was the intent.

Provenance:
- `git diff --name-only ecd983c8^1...ecd983c8^2` and the same against each reviewed tip, plus the scope command with each merge's range.
- cwd: the worktree. Exit 0. 2026-12-29 05:06 to 05:07 UTC.
- Output was seen on the terminal and not saved to a file: `ecd983c8 text-only` / `docs/dev-cycle.md`; the other four merges list neither file.

**Evidence:** `skills/code-review/SKILL.md:178-182`, `workflows/review-fix-loop.md:88`, `docs/decisions/log.md:123`, `docs/roadmap.md:102`, commit 391df3ad, `docs/working/research-2026-12-28-text-only-review.md:50-56`, `:79-85`

---

## Claim 3: "(a) and (b) come out the same, since no first pass found a red, and miss both reds, and (c) found none of the known faults"

**Location:** `docs/roadmap.md:102`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rest of the roadmap entry against the rubrics, the research doc and the item's own definitions of (a) to (c); does not cover its 33 of 36 and 49% (Claim 2).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

The only R rows in the five rubrics are both from pass 2: "fact-check 14b (pass 2)" (loop-spend-approval) and "Fact-check pass 2, r1 18b and r3 24a" (merge-entry-open-points). The path definition matches the item's text ("a script, hook or test helper in the diff means the full review").

**Evidence:** `docs/roadmap.md:99-102`, `docs/reviews/code-review-rubric-2026-12-28-_feat..loop-spend-approval.md`, `docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md`

---

## Claim 4: "Findings by pass" table: 20, 10 and 6, "Total, 36"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:31-41`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed row ID, its pass and its tier in the five rubrics; does not establish that another reader would draw the "merged text" line in the same place, which the doc's Limits say.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

- Pass 1: 7+2+3+1+7 = 20. Pass 2: 4+1+2+0+3 = 10. Pass 3: 4+0+0+0+2 = 6.
- The rows left out fit the stated exclusions, for example A7 "Deferred" and A9 "Won't-Fix" in the first rubric, and A15 to A18 "(research doc ...)" in review-briefs.
- "No branch had a clean first pass" holds: every pass 1 has an amber.
- The stopped pass is recorded: "two of three fact-check runs reported, one hung, and no critic ran".
- The two later test fixes on the first branch are c1595c8d and 1ff33c9f, both after its pass 3.

**Evidence:** the five `docs/reviews/code-review-rubric-*` files; `git log` of the five merges

---

## Claim 5: "that pass raised four faults in the text whichever run is used (R1 and A14 were raised by all three, A12 and A13 by critics), and the three branches that needed no third pass raised one, two and none"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:65-70`; also the shares at `:43-48`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which replicate raised which row, read from the reports in git at 2f16eca3, 95abf87e and HEAD; does not establish that the count trigger fires on branches outside these five.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "does not establish the threshold on any other branch (it rests on this one)"

- **R1:** r1 claim 19b and r2 claim 13b (both Mostly accurate), r3 claim 14b (Incorrect). That is three of three, with one Incorrect.
- **A14:** r1 claim 17, r2 claims 12 and 22, r3 claims 15b and 26b. All three.
- **A12, A13:** sourced "api 1, security 2 (pass 2)" and "security 1 (pass 2)".
- **Other branches' pass 2:** A10 (one), A9 and A10 (two), none.
- **One run of two:** A13 only in r1 (18c), A14 only in r3 (25). The last branch's red is in both (18b, 24a).
- **One run of three, pass 3:** A18 and A19 only in r2 (13, 25). The last branch's A16 only in r2 (14).

So pass 2 keeps 9 and pass 3 keeps 4, as stated. R1's text was added by pass 1's fix for A4, as the doc says.

**Evidence:** `git show 2f16eca3:docs/reviews/code-fact-check-report-r{1,2,3}-2026-12-28-_feat..loop-spend-approval.md`, `git show 95abf87e:docs/reviews/code-fact-check-report-r{1,3}-2026-12-22-merge-entry-open-points.md`, the pass 3 replicates at HEAD

---

## Claim 6: "about 31 of 36 faults at 46%"; and the cost table's totals and shares

**Location:** `docs/working/research-2026-12-28-text-only-review.md:50-56`, `:65-67`, `:79-85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic from the doc's own per-pass figures; does not re-derive those figures from agent logs (pass 1 did) or the rule's coverage of the branches (Claim 2).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

- "Now" sums to 26.01. (d) sums to 12.87, or 49.5%. (a) sums to 5.27, or 20.3%.
- Red-only trigger: 20 + 9 + 2.67/3 + 1.33 = 31.2 faults. Cost is (12.87 − 1.34 × 2/3) / 26.01 = 46.0%.

Provenance: inline `python3` over the table's values; cwd the worktree; 2026-12-29 05:06 UTC. The output was printed to the terminal only (`26.01 12.87 5.27 0.4948 0.2026 0.4605 faults 33 31.22`). The command line's overall exit code was not recorded separately.

**Evidence:** `docs/working/research-2026-12-28-text-only-review.md:79-85`

---

## Claim 7: "(c) was run … 3, 1, 1, 2 and 0 findings, none of them one of the 36"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:61-62`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only that I found no saved output to check in the diff; does not suggest the figures are wrong.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: the five saved outputs hold 3, 1, 1, 2 and 0 findings, none of the 36 (r1 did not find those files)

The diff saves no output of those five calls (paraphrased — no quote available because the claim is about absent files). I did not repeat them: each is a paid model call, and another draw would not confirm this one.

**Evidence:** `docs/working/research-2026-12-28-text-only-review.md:61-62`

---

## Claim 8: "When the skill's "Text-only scope" section covers your branch, follow "Text-only branches" ... instead: no --loop-pass, one fact-check run a pass, fewer passes."

**Location:** `scripts/build-loop.sh:2485`; pinned in `test/scripts/build-loop-dispatch.bats`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the prompt prints this sentence on `--start` and `--prompt`, that both section names exist, and that the test catches a changed sentence; does not establish that a loop follows it.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "fewer" is the usual case; a text-only loop can also make three passes

- The headings exist: `#### Text-only scope` (`skills/code-review/SKILL.md:161`) and `### Text-only branches` (`workflows/review-fix-loop.md:77`).
- The test passes at HEAD. It fails in a scratch copy where "fewer passes" became "more passes".

Provenance: `bats test/scripts/build-loop-dispatch.bats -f "every review pass a run"`; cwd the worktree; exit 0; 2026-12-29, about 05:07 UTC.

**Evidence:** `scripts/build-loop.sh:2485`, SCRATCH/disp.out

---

## Claim 9: "Every changed file is a plain `.md` file outside a test or fixture folder, or a test file that still exists, with at least one of the former. This prints `text-only`"

**Location:** `skills/code-review/SKILL.md:166-175`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers about 50 scratch repos on git 2.39.5 with mawk, and one under zsh; does not cover gawk or BSD awk.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r2: "does not establish behavior under other awks, or uncommitted files"

**What holds:**
- These print `full`: a symlinked or executable `.md`, a submodule (even named `.md` with `diff.ignoreSubmodules=all`), a renamed or deleted test, `.sh`→`.md` and `.md`→`.sh` renames, names with a tab, newline, quote or backslash, `.MD`, an empty diff, and a run from a subdirectory with `diff.relative`.
- A failing git prints nothing on stdout (exit 128 or 129).
- `color.ui=always`, `diff.noprefix` and `diff.external` change nothing.
- The command also works with a `--cached` or `-- FILE` scope.

**Two gaps:**
1. The test branch of the awk checks no mode (`$1 !~ /D$/ && $2 ~ /(\.bats|…/ { next }`, `:172`). A symlink named `x.bats` pointing at a script, or a `.bats` turned into a symlink, prints `text-only`. ee0dfcd5's message, "a symlink, an executable or a deleted test means the full review", is true only of `.md` names.
2. "Test or fixture folder" means five names: `test`, `tests`, `__tests__`, `testdata`, `fixtures`. A `.md` in `spec/`, `__fixtures__/` or `test-data/` prints `text-only`.

Precise version: say that the mode check applies to the `.md` files, and name the folders.

**Evidence:** `skills/code-review/SKILL.md:166-175`, `S/probe.log`, `S/p2.log`

---

## Claim 10: "a `.md` file that a script reads for settings or rules (in claude-workflows, `docs/dev-cycle.md` and `docs/constraints.md`)"

**Location:** `skills/code-review/SKILL.md:179-180`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers scripts that read tracked `.md` files here; does not enumerate every reader.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2: docs/failure-patterns.md is read by the gate too

Both named files are read that way (`scripts/build-loop.sh:1204`, `:1265`). The parenthesis reads as a full list, and it is not one. A brief's `Policy:` line is read as a setting too: `"${BRIEF[policy]-}" == "Policy: self-merge"` (`scripts/build-loop.sh:1338`). Every build loop edits its own brief's Status line, so read literally the general rule would exclude them all. Precise version: "here, only `docs/dev-cycle.md` and `docs/constraints.md`", or "such as", with the brief's Status line excepted.

**Evidence:** `scripts/build-loop.sh:1204`, `scripts/build-loop.sh:1265`, `scripts/build-loop.sh:1338`, `scripts/lib/dev-cycle-read.sh:430`

---

## Claim 11: "An Incorrect about what an instruction has an agent do, or about a command it quotes, is about behavior: 🔴, not the 🟡 of a doc-only Incorrect."

**Location:** `skills/code-review/SKILL.md:194-195`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the Unified Severity Mapping; does not establish how a full review should rate the same Incorrect, since the bullet sits under "On a text-only scope".
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r3: rubric.md, where the loop prompt sends loops for severity, does not carry the rule

The classification agrees with the mapping, but the confidence condition is missing. The rubric reference makes only "Incorrect (high confidence), **behavioral**" red, and puts "Incorrect (medium confidence)" under 🟡, behavioral or not. The loop prompt tells loops to take severity from that file. Precise version: "a high-confidence Incorrect ... is about behavior: 🔴".

**Evidence:** `skills/code-review/references/rubric.md` § Unified Severity Mapping, `skills/code-review/SKILL.md:194-195`, `scripts/build-loop.sh:2485`

---

## Claim 12: "`--loop-pass` skips the Fact-Check Gate's pause and does nothing else: the pass reviews the full branch, never short-circuits, and runs Stage 2.5. With or without the flag, a pass that finds a `Loop closed at` line starts a new loop" and "`--all-critics` turns this section off"

**Location:** `skills/code-review/SKILL.md:196-200`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with Steps 1, 4, 6 and 7, Stages 1, 1.5 and 2.5 and the reminders; does not cover the short-circuit section and Step 1's loop-pass range, which carry no text-only exception of their own and rely on this section.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

- Step 6: "On a text-only scope it only skips that pause", and `--all-critics` "also turns off the smaller review".
- Stage 2.5: "On a `--loop-pass` (but not on a text-only scope), skip it too".
- Stage 1: "but one on a text-only scope, which is k=1 too".
- Step 1 states the `Loop closed at` rule for `--loop-pass` runs only. The words "with or without the flag" extend it here on purpose.
- The performance row's reason and signal fit the Skipped Core Critics columns.

**Evidence:** `skills/code-review/SKILL.md:20`, `:132-150`, `:302-317`, `:326`, `:524-527`, `:764`, `:1119`, `:1423`

---

## Claim 13: "1 on a `--loop-pass` or a text-only scope, 3 on any other run" and "A text-only branch's two passes read `Fact-check runs: 1, 1`, and the `**Scope:**` line says `text-only at <sha>`"

**Location:** `skills/code-review/references/rubric.md:35-37`, `:176`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with SKILL.md and with the grammar the gate parses; does not establish that the gate checks the text-only marking (it does not read it).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

`1, 1` fits the parser's pattern: `^Fact-check runs: ((?:0|[1-9][0-9]?)(?:, (?:0|[1-9][0-9]?))*)[ \t]*\z` (`scripts/lib/rubric-check.sh:112`). SKILL.md gives the same Scope wording at `:202-203`.

**Evidence:** `skills/code-review/references/rubric.md:35-37`, `scripts/lib/rubric-check.sh:112`

---

## Claim 14: test title "its command prints text-only for .md files and tests alone, full for anything else, and nothing when git fails"

**Location:** `test/skills/code-review-factcheck-replication.bats:239-293`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether breaking the command makes this test fail; the command itself does all three things (Claim 9).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

The title is true of the command. The test passes at HEAD and catches the loss of `--no-relative`, the deleted-test clause, the mode check or the `text &&` guard. The third part is not tested:

```bash
[[ "$output" != *text-only* && "$output" != full ]] || fail "a failed git diff: printed '$output'"
```
(`:292`)

- `run` merges stderr into `$output`, so git's error text is always there and `!= full` is always true. With `&& printf` changed to `; printf`, stdout is exactly `full` on a failed git, and the test still passes. Checking stdout alone, for example with `run --separate-stderr`, would catch it.
- `--no-renames` is not tested either. Removing it survives, although a `.md` to `.sh` rename then prints `text-only`. The test's rename goes the other way, `.sh` to `.md`, which gives `full` with or without the flag.
- Dropping `--ignore-submodules=none` or `core.quotePath=false` also survives.

Provenance: 21 one-line mutations in a `git archive` copy, each with `bats ... -f "text-only scope"`, cwd SCRATCH/mut, from 2026-12-29 05:06:53 UTC; then `timeout 30 bash SCRATCH/m.sh SCRATCH`, exit 0, 05:07:54 UTC.

**Evidence:** SCRATCH/mut.out, SCRATCH/m.out, `test/skills/code-review-factcheck-replication.bats:289-292`

---

## Claim 15: test title "one fact-check run, security and API consistency always, no performance critic, and the loop's pass count in the workflow (decision log 100)"

**Location:** `test/skills/code-review-factcheck-replication.bats:295-330`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the title's four subjects; does not establish that the section's other clauses are pinned.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1+r3: other clauses have no pin (listed in each report)

- **Caught:** three fact-check agents instead of one, a trigger of five instead of three, and a removed cap sentence.
- **Survived when removed or changed:**
  - condition 2's named files and its gate-command clause
  - `--include` still adding a critic
  - the Stage 2.5 and Step 6 exceptions
  - "count to it instead"
  - "So one clean pass ends the loop"
  - the rubric.md example
  - pr-prep step 3a's exception sentence

Provenance: same mutation run as Claim 14.

**Evidence:** SCRATCH/mut.out

---

## Claim 16: "A text-only branch is the exception: fewer passes, none with `--loop-pass`, one fact-check run each" and "item 1 and the short-circuit paragraph below the list do not apply"

**Location:** `workflows/pr-prep.md:159`, `:235`; `guides/pr-prep-quick-ref.md:23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement of the pr-prep steps and quick reference with the loop rule, and that the anchors resolve; does not cover step 3e, which still names only the 3-iteration cap and leaves the shorter one to its owner.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2+r3: pr-prep step 3e does not carry the exception

Item 1 is the `--loop-pass --range` instruction, and the paragraph after the list is "First-red short-circuit on intermediate passes". Those are the two parts that conflict with "run it without `--loop-pass`" (`workflows/review-fix-loop.md:81`). Items 2 and 3 still apply.

**Evidence:** `workflows/pr-prep.md:159`, `:235-247`, `workflows/review-fix-loop.md:81`

---

## Claim 17: "The last pass is the second. It is the third only when the second raised a Must Fix finding, left one open, or raised three or more ..." with "A first or second pass is also the last when its fixes touch only the branch's own records ... and it raised no Must Fix finding."

**Location:** `workflows/review-fix-loop.md:82-83`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether the two bullets give one answer for each outcome of pass 1 and 2; does not establish how often the conflicting cases occur.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

The ordinary paths work (paraphrased — no quote available because this is a walk through several rules):
- Pass 1 with only record fixes ends by exit 3.
- Pass 1 with a delivered-text fix goes to pass 2.
- Pass 2 with one or two ambers fixed ends by exit 3.
- Pass 2 with a red goes to pass 3.

The bullets disagree in two corner cases:
- Pass 2 raises no red but leaves pass 1's red open, and its fixes touch only records. Bullet 2 says the third is the last; bullet 3 says the second is.
- Pass 2 raises three or more ambers in the delivered text, all closed without a fix, and fixes only records. Same disagreement.

In the first case bullet 3 leads to the cap decision, since no exit allows an open 🔴. Precise version: bullet 3 should also require that no Must Fix is open and that bullet 2 does not ask for a third pass.

**Evidence:** `workflows/review-fix-loop.md:62-73`, `:82-83`

---

## Claim 18: "If the branch is no longer text-only ... the pass just made was not the last: the next pass and the rest of the loop run under the full rules, with the same counter."

**Location:** `workflows/review-fix-loop.md:84`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the sentence against the hard cap for a branch that turns non-text-only after pass 1, 2 or 3; does not cover condition 2, which the re-run command cannot see (a changed `setup`, for example).
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r3: only condition 1 is checked again

It works after pass 1 or 2. After pass 3 the counter is used up, so "the next pass" is iteration 4. The full rules forbid that without a decision: "iteration 4 cannot begin until an explicit `escalate | split | abandon` decision has been recorded in writing". "With the same counter" implies this but does not say it, and "was not the last" reads as permission to go on. Precise version: add "after a third pass, that needs the cap decision".

**Evidence:** `workflows/review-fix-loop.md:84`, § Hard cap (3 iterations), § Iteration 4

---

## Claim 19: "The last pass is this loop's cap: where this document counts three iterations, for the cap decision or a send-back, count to it instead. Everything else here holds"

**Location:** `workflows/review-fix-loop.md:86`, `:73`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers exits 1 to 3, the cap decision and the send-back block with a two-pass cap; does not run the send-back block or cover the corner cases of Claims 17 and 18.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified · r3=Verified
**Replicate annotations:** r1: reads the cap sentence as correct, inside its claim 21 · r3: does not settle what the iteration header should read

- **Exit conditions:** "Only a confirming pass ... can end the loop" is met because every text-only pass is one. Exit 1 needs one clean pass, exit 2 an author note in every open 🟡 row, and exit 3 speaks of "the last pass" without a number.
- **Cap decision:** pass 2 with an amber left open and no note meets no exit, so the decision is due at two.
- **Send-back:** the block reads `Loop closed at` and `Commit:` from the rubric, not a pass count. As in an ordinary loop, a loop that ended by exit 3 has no such line and falls to the block's exit 1.

**Evidence:** `workflows/review-fix-loop.md:62-86` and the send-back block above § Per-iteration header

---

## Claim 20: "The command reads file modes, so a symlink, an executable or a deleted test means the full review."

**Location:** commit ee0dfcd5 (message)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three cases for `.md` files and for test files; does not bear on SKILL.md's wording, which says "plain" only of the `.md` file.
**Legibility-target:** for-author
**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** none

True of a symlinked or executable `.md` and of a deleted test. Not true of a test file: a new symlink `test/l.bats`, a new executable `.bats` and a `chmod +x` on one each still print `text-only`, because the test-file line checks only for deletion. Deletion is read from the status letter (`$1 !~ /D$/`), not the mode. Precise version: "a symlinked or executable `.md`, or a deleted test".

Provenance: the Claim 9 run.

**Evidence:** SCRATCH/probe.out, `skills/code-review/SKILL.md:171-173`

---

## Claims Requiring Attention

Incorrect: claim 2. Mostly accurate: 9, 10, 11, 14, 17, 18, 20. Unverifiable: claim 7.

## Escalations

- `skills/code-review/SKILL.md:166`, `workflows/review-fix-loop.md:84`: a test-named symlink, and a last fix that breaks condition 2, keep the smaller review (r3, to security-reviewer; routed)
- `skills/code-review/SKILL.md:194`: the severity rule is not in rubric.md (r3, to api-consistency-reviewer; routed)
- `workflows/review-fix-loop.md:88`: correct the figures or narrow condition 2 (r1, r2, r3, to the orchestrator; the figures were corrected)

## Verdict stability

20 clusters; 16 where all reporting runs agreed (80%). Disagreed:

- Claim 2: r1=Mostly accurate · r2=Incorrect · r3=Incorrect
- Claim 7: r1=Unverifiable · r2=Verified · r3=Verified
- Claim 9: r1=Mostly accurate · r2=Verified · r3=Mostly accurate
- Claim 10: r1=Mostly accurate · r2=Verified · r3=Verified
