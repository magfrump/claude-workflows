Commit: ea65edaf

# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-text-only-review`)
**Scope:** `git diff main...HEAD`, full branch feat/text-only-review (`docs/reviews/` is context only)
**Checked:** 2026-12-28 (runs stamped 2026-12-29 UTC)
**Total claims checked:** 21
**Summary:** 12 verified, 8 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

`S` = `/tmp/claude-1000/s/972619912921/scratchpad/fc2r3`. Executed runs, all with cwd `S`:
- **Scope probe:** `timeout 120 bash probe.sh > probe.log`, 05:07:14Z, exit 0 (`S/probe.log`)
- **Flag probe:** `timeout 30 bash p2.sh | tee p2.log`, 05:08:39Z (exit code not captured separately; it ran to its last line) (`S/p2.log`)
- **Mutations:** `bash mut.sh > mut.log`, 05:07:37Z, exit 0, on a `git archive` copy in `S/t`, baseline green (`S/mut.log`)

No claim matches a logged hallucination pattern. No qualifying fabrication was found, so nothing was added to the pattern log. The worktree is unchanged.

**Main finding (claim 12).** Condition 2 of the new rule names `docs/dev-cycle.md` as a file whose change means the full review. `feat/loop-spend-approval`, one of the five replayed "text-only" branches, changed that file in all three reviewed passes. The rule as written would send it to the full review. That branch holds 15 of the 36 faults, one of the two reds, and all the evidence for the count trigger.

---

## Claim 1: "a third pass that waits on a red alone would hang on one run's rating: only one of three runs called one of the two a red"; "none of the replayed branches had a clean first pass"

**Location:** `docs/decisions/log.md:123`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers those two statements, the restated pass rule and the narrowing of rows 63 and 90; does not cover "five text-only branches" and "49%", which are claim 12.
**Legibility-target:** for-orchestrator-synthesis

- The pass-2 replicates at 2f16eca3 rate R1's claim differently. r3 claim 14b is "Incorrect"; r1 19b and r2 13b are "Mostly accurate".
- Every rubric has at least one pass-1 amber.
- Row 100's third-pass rule matches `workflows/review-fix-loop.md:82` in all three triggers (paraphrased — no quote available because it compares two long passages).

**Evidence:** `docs/decisions/log.md:123`, `workflows/review-fix-loop.md:82`, `git show 2f16eca3:docs/reviews/code-fact-check-report-r{1,2,3}-2026-12-28-_feat..loop-spend-approval.md`

---

## Claim 2: "None of (a), (b) and (c) was enough: (a) and (b) come out the same, since no first pass found a red, and miss both reds, and (c) found none of the known faults. The rule is …"

**Location:** `docs/roadmap.md:102`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the workflow, row 100 and the research doc, and the saved lite outputs; does not cover the 49% as the built rule's cost (claim 12).
**Legibility-target:** for-orchestrator-synthesis

- Both reds are pass-2 rows: "fact-check 14b (pass 2)" and "Fact-check pass 2, r1 18b and r3 24a".
- The five saved lite runs report 3, 1, 1, 2 and 0 findings. None is one of the 36.

**Evidence:** `docs/roadmap.md:99-102`, `/tmp/claude-1000/s/972619912921/scratchpad/lite/U1.txt` to `U5.txt`

---

## Claim 3: findings table: 36 faults, 20 / 10 / 6 by pass, with these row IDs

**Location:** `docs/working/research-2026-12-28-text-only-review.md:31-38`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every red and amber row of the five rubrics against the doc's inclusion rule; does not establish that another reader would draw the same line on "changed the merged text".
**Legibility-target:** for-orchestrator-synthesis

| Pass | Per branch, in table order | Total |
|---|---|---|
| 1 | 7+2+3+1+7 | 20 |
| 2 | 4+1+2+0+3 | 10 |
| 3 | 4+0+0+0+2 | 6 |

The rows left out are about research docs, commit messages, tests or watch entries, or were closed without a change (paraphrased — no quote available because it covers some 60 rubric rows).

**Evidence:** the five `docs/reviews/code-review-rubric-*.md` files

---

## Claim 4: "With one fact-check run, pass 2 keeps about 9 of its 10 … Pass 3 keeps about 4 of its 6"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:43-47`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which replicate raised each named row; does not establish that a fresh single run would hit at the same rate.
**Legibility-target:** for-orchestrator-synthesis

- **Pass 2:** the last branch's A13 is r1 18c only and A14 is r3 25 only, so 8 + ½ + ½ = 9. r2 of that pass is absent at 97b402c0.
- **Pass 3:** A18 is r2 13 (r1 14 is Unverifiable, a green), A19 is r2 25, and the last branch's A16 is r2 14. So 3 + 3 × ⅓ = 4.

**Evidence:** `git show c4baf0bd:…-r{1,2,3}-…loop-spend-approval.md`, `git show 97b402c0:…-r{1,3}-2026-12-22-merge-entry-open-points.md`, `git show eb43ae3b:…-r{1,2,3}-…`

---

## Claim 5: the count-trigger paragraph: "that pass raised four faults in the text whichever run is used (R1 and A14 were raised by all three, A12 and A13 by critics), and the three branches that needed no third pass raised one, two and none"; "about 31 of 36 faults at 46%"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:65-70`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four counts, the per-run attribution and the arithmetic; does not establish the threshold on any other branch (it rests on this one), nor that the new severity rule would leave the other three branches without a red.
**Legibility-target:** for-orchestrator-synthesis

- **R1:** r1 19b, r2 13b, r3 14b.
- **A14:** r1 17, r2 12 and 22, r3 15b and 26b.
- **A12 and A13:** their sources are "api 1, security 2 (pass 2)" and "security 1 (pass 2)".
- **Other branches in pass 2:** A10 (one); A9 and A10 (two); none.
- **Arithmetic:** 20 + 9 + 1⅓ + 2⅔ × ⅓ = 31.2. Cost: (12.87 − ⅔ × 1.34) / 26.01 = 46.0%.

Provenance: inline `python3 -c`, cwd the worktree, exit 0, about 05:07Z. It printed `red-only 11.976666666666668 0.46046392413174425 31.22222222222222 full 33.0`. This output was not saved to a file.

**Evidence:** as claim 4, plus `git show 2f16eca3:…-r{1,2,3}-…loop-spend-approval.md`

---

## Claim 6: the cost table's arithmetic: 26.0; 5.3 (20%); 12.9 (49%); "about 33"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:50-56`, `:81-85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers sums and shares only, from the per-pass figures as printed; the logs were not re-read, and which branches the rule covers is claim 12.
**Legibility-target:** for-orchestrator-synthesis

The sums are 26.01, 12.87 (49.5%, printed as 49%) and 5.27 (20.3%). Faults kept: 20 + 9 + 4 = 33. Same command and provenance as claim 5.

**Evidence:** `docs/working/research-2026-12-28-text-only-review.md:81-85`

---

## Claim 7: "One … was in text that the first pass's fix had added"; "In the three without, pass 3 found only green rows and faults in the records"; "it alone raised 78 of 391 findings"; "by the roadmap's reading of that count, dropping it would lose 1"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:58-73`, `:104-106`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these source statements; does not re-derive the 391-row count.
**Legibility-target:** for-orchestrator-synthesis

- R1's text, "session, replaces any answer line the entry holds", is added by 1a25e7b6 and absent from 391df3ad.
- The earlier count reads "Security alone raised 78 of the docs loops' 391 rows; performance alone raised 1".

**Evidence:** `git show 1a25e7b6 -- skills/dev-cycle/SKILL.md`, `docs/working/research-2026-12-22-fix-discipline-passes.md:223`, `docs/roadmap.md:143`

---

## Claim 8: the loop prompt: "When the skill's "Text-only scope" section covers your branch, follow "Text-only branches" … instead: no --loop-pass, one fact-check run a pass, fewer passes."

**Location:** `scripts/build-loop.sh:2485`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that `--start` and `--prompt` print it and that it agrees with the skill and workflow; "fewer" is the usual case, since a text-only loop can also make three passes.
**Legibility-target:** for-orchestrator-synthesis

The named test passed on this tree. Command: `timeout 280 bats test/scripts/build-loop-dispatch.bats -f 'review'`, cwd the worktree, 3 of 3 ok, about 05:07Z. Its output was not saved to a file, and its exit code was not captured because it was piped.

**Evidence:** `scripts/build-loop.sh:2485`, `test/scripts/build-loop-dispatch.bats:97`

---

## Claim 9a: "Every changed file is a plain `.md` file outside a test or fixture folder, or a test file that still exists, with at least one of the former. This prints `text-only`"

**Location:** `skills/code-review/SKILL.md:166-175`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers about 50 scratch repos on git 2.39.5 with mawk, and one under zsh; does not cover gawk or BSD awk.
**Legibility-target:** for-author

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

## Claim 9b: "a `.md` file that a script reads for settings or rules (in claude-workflows, `docs/dev-cycle.md` and `docs/constraints.md`)"

**Location:** `skills/code-review/SKILL.md:179-180`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that scripts read both files; does not establish that the list is complete. `scripts/build-loop.sh` also reads a brief's `Policy:` and `Paths:` lines, and four of the five replayed branches edit their own brief.
**Legibility-target:** for-orchestrator-synthesis

`timeout 30 bash scripts/build-loop.sh --settings` (cwd the worktree, 05:08:39Z, exit code not captured, output not saved) prints "slots 1 set: line 9 of docs/dev-cycle.md on the default branch" and "constraints ok 4-hard 10-soft: docs/constraints.md on the default branch".

**Evidence:** `scripts/lib/dev-cycle-read.sh:618-661`, `scripts/build-loop.sh:1672`

---

## Claim 10: Stage 1 runs one agent; both critics always; the performance skip row; "`--include` still adds one"; "`--loop-pass` skips the Fact-Check Gate's pause and does nothing else … runs Stage 2.5"; "a pass that finds a `Loop closed at` line starts a new loop, as Step 1 says"; "`--all-critics` turns this section off"; the `text-only at <sha>` Scope line

**Location:** `skills/code-review/SKILL.md:187-203`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the header list, Steps 1, 4, 6 and 7, Stages 1, 1.5 and 2.5, the reminders, rubric.md, pr-prep and the loop prompt; does not establish that a session follows it. The severity bullet is claim 11.
**Legibility-target:** for-orchestrator-synthesis

- Stage 1: "but one on a [text-only scope](#text-only-scope), which is k=1 too".
- Stage 2.5: "On a `--loop-pass` (but not on a [text-only scope](#text-only-scope)), skip it too".
- Step 6 carries both exceptions.
- rubric.md: "1 on a `--loop-pass` or a text-only scope", and "or left out on a text-only scope".
- Step 1's own text starts a new loop only for a loop pass. "With or without the flag" extends it, and nothing contradicts that.

**Evidence:** `skills/code-review/SKILL.md:20`, `:27`, `:524-526`, `:1119`, `:1423`, `skills/code-review/references/rubric.md:35-37`, `:176`

---

## Claim 11: "An Incorrect about what an instruction has an agent do, or about a command it quotes, is about behavior: 🔴, not the 🟡 of a doc-only Incorrect."

**Location:** `skills/code-review/SKILL.md:194-195`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with rubric.md's severity mapping and the loop prompt; does not judge the choice of tier.
**Legibility-target:** for-author

Two differences from the file that owns severity:
1. The confidence condition is missing. rubric.md makes 🔴 "Incorrect (high confidence), **behavioral**" and puts "Incorrect (medium confidence)" at 🟡.
2. rubric.md does not mention this reading. It says 🔴 "only when the *code behaves wrong*" or for a contract a future change would bind to. The loop prompt sends each loop there for severity: "Take the rules that judge your work (severity, …) from that installed file" (`scripts/build-loop.sh:2485`). A loop that tiers from rubric.md alone could file a wrong instruction at 🟡, which weakens the third-pass trigger.

Precise version: "a high-confidence Incorrect …", with a pointer in rubric.md's "Fact-check red is scoped by subject" paragraph.

**Evidence:** `skills/code-review/references/rubric.md`, "Unified Severity Mapping"; `scripts/build-loop.sh:2485`

---

## Claim 12: "in a replay of five such branches" [text-only ones]; "Replayed on the saved reports of five text-only branches: it keeps about 33 of the 36 … for 49% of the review tokens"

**Location:** `workflows/review-fix-loop.md:88`, `docs/decisions/log.md:123`, `docs/working/research-2026-12-28-text-only-review.md:12`, `:56`, `docs/roadmap.md:102`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers whether the five branches meet the rule as now written; does not dispute the counts for the five as a set (claims 3 to 6) or that the rule saves tokens.
**Legibility-target:** for-author

Documentation only; no code behaves wrongly. All five pass the path command (`S/replay.txt`). One fails condition 2. A changed "`.md` file that a script reads for settings or rules (in claude-workflows, `docs/dev-cycle.md` …)" means the full review, and `feat/loop-spend-approval` changed it at each reviewed tip:

```
$ git diff --stat 8551227f...391df3ad   →  docs/dev-cycle.md | 6 ++-   (pass 1)
$ git diff --stat 8551227f...2db38759   →  docs/dev-cycle.md | 6 ++-   (pass 2)
$ git diff --stat 8551227f...2f16eca3   →  docs/dev-cycle.md | 6 ++-   (pass 3)
```

The change is in the "Slots" bullet and the "Idea sources" text. The condition was added in ee0dfcd5, after the replay, and the replay was not redone. What follows:

| | Faults kept | Reds kept | Cost |
|---|---|---|---|
| As stated (smaller review on all five) | about 33 of 36 | 2 of 2 | 12.9 of 26.0M (49%) |
| Rule as written (that branch reviewed in full) | about 34 of 36 | 2 of 2 | 15.5 of 26.0M (60%) |
| The other four alone | about 19 of 21 | 1 of 1 | 8.9 of 19.4M (46%) |

- The count trigger's only supporting case is that branch. On the other four it never decides anything.
- A second branch is arguable. `docs/push-rule-in-workflows` changes the `gh pr list` filter that picks which PRs a refresh merges, and the branch has no test. That may be "a changed command block that decides a gate or a merge and that no test runs".

Precise version: either say that one of the five would now get the full review and give the figures without it, or narrow the condition to a change in the settings lines that a script reads.

Provenance: the scope block with `main...HEAD` replaced by `M^1...M^2` for each merge, cwd the worktree, 05:06:39Z, output in `S/replay.txt`. The percentages come from inline `python3` on the doc's own table.

**Evidence:** `skills/code-review/SKILL.md:177-182`, `S/replay.txt`, `git diff 8551227f...2f16eca3 -- docs/dev-cycle.md`

---

## Claim 13: test title: "its command prints text-only for .md files and tests alone, full for anything else, and nothing when git fails"

**Location:** `test/skills/code-review-factcheck-replication.bats:239-293`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 12 single edits to the command; does not cover combinations of edits.
**Legibility-target:** for-author

**Fails, as it should,** when any of these is removed: `--no-relative`, the deleted-test guard, the mode check, the folder check, the need for one text file.

**Stays green when:**
- `--no-renames` is dropped. The comment "A script renamed to .md still counts as a script" holds with or without the flag, because git's raw line lists the old name first. The flag matters in the other direction: without it, `x.md` renamed to `x.sh` prints `text-only` (`S/p2.log`). No case covers that.
- `&&` becomes `;`. The command then prints `full` after git's error. The final check compares the merged stdout and stderr with exactly `full`, so "nothing when git fails" is not what is tested. "Never `text-only`" is.
- `--ignore-submodules=none`, `core.quotePath=false`, `testdata` or the third dot of `main...HEAD` is dropped. The rubric's C1 row already admits the submodule gap.

Precise fix: add a `.md`→`.sh` rename case, and check stdout alone for the failing git.

**Evidence:** `S/mut.log`, `S/p2.log`, `test/skills/code-review-factcheck-replication.bats:268-292`

---

## Claim 14: test title: "one fact-check run, security and API consistency always, no performance critic, and the loop's pass count in the workflow (decision log 100)"

**Location:** `test/skills/code-review-factcheck-replication.bats:295-331`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the title names, by 18 text mutations. It does not protect: condition 2's first, fourth and fifth items (a test that does more than pin, `.md` read by scripts, gate commands), the `--include` sentence, the Stage 2.5 and Step 6 exceptions outside the section, "the pass just made was not the last", the pointer above the cap paragraph, pr-prep 3a's link, or rubric.md's `text-only at <sha>`.
**Legibility-target:** for-orchestrator-synthesis

Changing the pass count, "left one open", the scope re-run, the cap sentence, the severity rule, the `--all-critics` rule, pr-prep 3d or the quick-reference link each fails it.

**Evidence:** `S/mut.log`

---

## Claim 15: "A text-only branch is the exception: fewer passes, none with `--loop-pass`, one fact-check run each"; "item 1 and the short-circuit paragraph below the list do not apply"

**Location:** `workflows/pr-prep.md:159`, `:235`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers steps 3a and 3d and the quick reference; step 3e still says "hard cap: 3 iterations" without the exception, and leaves the exit rules to review-fix-loop.md, which has it.
**Legibility-target:** for-orchestrator-synthesis

Item 1 is the `--loop-pass --range` instruction, and the paragraph is the one that tells every pass but the last to use the flag. Both are now excepted.

**Evidence:** `workflows/pr-prep.md:235-247`, `guides/pr-prep-quick-ref.md:23`

---

## Claim 16: "The last pass is the second. It is the third only when …"; "A first or second pass is also the last when its fixes touch only the branch's own records … and it raised no Must Fix finding"

**Location:** `workflows/review-fix-loop.md:82-83`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the two bullets walked through exits 1 to 3; does not establish how often the overlap occurs.
**Legibility-target:** for-author

**What holds:**
- A clean first pass ends by exit 1.
- One or two fixed ambers in pass 2 end by exit 3.
- Ambers kept with a note end by exit 2.
- A red in pass 2 gives a third pass.
- A first pass with only record fixes ends by exit 3.

**The overlap.** Take a second pass that raises no red but leaves an earlier one open, with fixes only to records. The first bullet says the last pass is the third ("left one open"). The next says this second pass "is also the last". By the second reading no exit holds (exits 1 to 3 all need no open red), so the loop goes to the cap decision instead of a third pass. The same clash arises when pass 2 raises three or more ambers in the delivered text and all are closed without a fix.

Precise version: end the second bullet with "and none of the third pass's triggers holds".

**Evidence:** `workflows/review-fix-loop.md:63-83`

---

## Claim 17: "Before the loop ends, run the scope command again on the tip. If the branch is no longer text-only … the pass just made was not the last: the next pass and the rest of the loop run under the full rules, with the same counter."

**Location:** `workflows/review-fix-loop.md:84`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the switch after passes 1, 2 and 3; does not cover a branch that becomes text-only later.
**Legibility-target:** for-author

It works after pass 1 or 2: the full rules leave at least one pass, and the third runs as a confirming pass with three fact-check runs. Two gaps:
1. **After the third pass** there is no "next pass" under the full rules with the same counter. "Iteration 4 cannot begin until an explicit `escalate | split | abandon` decision has been recorded" (`:28` area, "Hard cap"). So a script added by the third pass's fix leads to the cap decision, which the bullet does not say.
2. **The command tests condition 1 only.** A late fix that changes a test's `setup`, loosens a pin or edits `docs/dev-cycle.md` still prints `text-only`. "No longer text-only" needs condition 2 read again as well.

**Evidence:** `workflows/review-fix-loop.md:24-30`, `:63`, `:84`, `skills/code-review/SKILL.md:177-182`

---

## Claim 18: "The last pass is this loop's cap: where this document counts three iterations, for the cap decision or a send-back, count to it instead … So one clean pass ends the loop, after one fact-check run and two critics."

**Location:** `workflows/review-fix-loop.md:86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the cap gate, the carried counter, the send-back block and exit 1; does not settle what the `Iteration N of 3` header should read, nor a send-back after a first pass that was "also the last", which then counts as at its cap.
**Legibility-target:** for-orchestrator-synthesis

- The gate opens "When iteration 3 ends without an exit condition met"; with the substitution, that is pass 2 or 3.
- The send-back block reads only the rubric's `Loop closed at` and `Commit:` lines and the tree, not a pass count, so it works unchanged.
- Exit 1 says "One such pass is enough".

**Evidence:** `workflows/review-fix-loop.md:30-47`, `:67`, `:86`, `:104`

---

## Claim 19: "one pass found 20 of the 36 … neither of the two red ones, which the second pass found … both red ones among them, for about half the review tokens … none of the five had a clean first pass, so ending after one is untested"

**Location:** `workflows/review-fix-loop.md:88`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the figures for the five branches as a set; "five such branches" is claim 12.
**Legibility-target:** for-author

The counts match claims 3 to 6. "This rule keeps … for about half the review tokens" is the figure when all five get the smaller review. With `feat/loop-spend-approval` reviewed in full, as condition 2 requires, it is about 60%. Fixing claim 12 fixes this.

**Evidence:** claims 3 to 6 and 12

---

## Claim 20: commit ee0dfcd5: "The third pass also runs when the second raised three or more faults, so it no longer hangs on one run calling a fault red"; "The command reads file modes, so a symlink, an executable or a deleted test means the full review"

**Location:** commit ee0dfcd5 (message)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these two sentences; 8746af78's older "a third only when the second finds a red" is superseded by this commit and was not verdicted.
**Legibility-target:** for-author

The first sentence holds (claim 5). The second is true for `.md` names and for deleted tests. A symlink named `.bats` still prints `text-only` (claim 9a). The branch is unmerged; fixing the command would make the message true.

**Evidence:** `S/probe.log`, rows ".md + symlink named .bats" and ".md + bats becomes symlink"

---

## Claims Requiring Attention

### Incorrect
- **Claim 12** (`workflows/review-fix-loop.md:88`, `docs/decisions/log.md:123`, research doc `:12`, `:56`, `docs/roadmap.md:102`): one of the five "text-only" branches changed `docs/dev-cycle.md`, which condition 2 sends to the full review. The rule as written costs about 60% on the five, not 49%. Say so, or narrow the condition. Documentation only.

### Stale
None.

### Mostly Accurate
- **Claim 9a** (`skills/code-review/SKILL.md:166-175`): the mode check does not cover test-named files, so a symlink named `.bats` passes; "test or fixture folder" is five names.
- **Claim 11** (`skills/code-review/SKILL.md:194-195`): drops "high confidence", and rubric.md, where the loop prompt sends loops for severity, does not carry the rule.
- **Claim 13** (`test/skills/code-review-factcheck-replication.bats:239-293`): no `.md`→`.sh` rename case, so `--no-renames` can be dropped unseen; "nothing when git fails" is not what the check tests.
- **Claim 16** (`workflows/review-fix-loop.md:82-83`): the two last-pass bullets conflict when pass 2 meets a third-pass trigger but its fixes touch only records.
- **Claim 17** (`workflows/review-fix-loop.md:84`): after a third pass the switch leads to the cap decision, and the command rechecks condition 1 only.
- **Claim 19** (`workflows/review-fix-loop.md:88`): "about half" follows claim 12.
- **Claim 20** (commit ee0dfcd5): "a symlink … means the full review" is true of `.md` names only.

### Unverifiable
None.

The summary line's eighth "mostly accurate" is an over-count. The correct tally by claim block is 13 verified, 7 mostly accurate, 1 incorrect (21 blocks: claims 1 to 8, 9a, 9b, 10 to 20). Use these numbers.

## Goal-Alignment Note

- **Success criterion restated:** a fact-check report on `git diff main...HEAD` at ea65edaf, structured per the code-fact-check skill and returned in full.
- **Answered:** yes. All six items in the brief were checked: item 1 in claims 9a and 9b; item 2 in 8, 10, 11 and 15; item 3 in 16 to 18; item 4 in 3 to 7 and 12; item 5 in 1, 2 and 12; item 6 in 13 and 14.
- **Out of scope:** the cost figures were not re-read from the logs, as briefed. Whether a session follows the new text was not tested. Three inline command outputs (claims 5/6, 8 and 9b) were not saved to files.
- **Escalate:** to the security critic: claims 9a and 17, the two ways a non-text change can keep the smaller review. To the API-consistency critic: claim 11, one severity rule stated in SKILL.md but not in rubric.md. To the orchestrator: claim 12 needs a choice, correct the figures or narrow condition 2.
