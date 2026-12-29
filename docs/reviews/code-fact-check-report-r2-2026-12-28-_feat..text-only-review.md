Commit: a34ad03a
**Replication:** single run (loop's third pass)

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-text-only-review
**Scope:** `git diff main...HEAD` (whole branch, `docs/reviews/` as context only), HEAD a34ad03a
**Checked:** 2026-12-28 (probe clock 2026-12-29 05:20-05:23 UTC)
**Total claims checked:** 19 (16 harvested, 3 submitted)
**Summary:** 17 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`.

**Executed runs.** All used cwd and output under `/tmp/claude-1000/s/972619912921/scratchpad/fc3r2/`, which is not in the repo.
- **P (probe):** `timeout 100 bash probe.sh`, exit 0, 05:20:54 UTC, output `probe.log`. It extracts the SKILL.md block and runs it in a scratch repo.
- **T (tests):** cwd the worktree, 05:20:55 UTC, both exit 0.
  - `bats test/skills/code-review-factcheck-replication.bats test/skills/code-review-format-contract.bats`: 43 of 43 ok, `bats.log`.
  - `bats -f review test/scripts/build-loop-dispatch.bats`: 3 of 3 ok, `bats2.log`.
- **M (mutations):** `timeout 400 bash mut.sh`, exit 0, 05:22:01 UTC, output `mut.log`. It made 23 one-line mutations in a `git archive` copy.
- The arithmetic and the runs on the five merged branches were inline. Their output is quoted in the claims, not saved to a file.

---

## Claim 1: "at most two passes, or three when the second finds a red, leaves one open, or finds three or more red and amber faults in the delivered text … One clean pass ends the loop"

**Location:** `docs/decisions/log.md:123`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers row 100's rule, its figures and the notes added to rows 63 and 90, against the workflow and the research doc; does not establish that the rule performs this way on new branches.
**Legibility-target:** for-orchestrator-synthesis

The workflow says the same: "It is the third only when the second raised a Must Fix finding, left one open, or raised three or more Must Fix and Must Address findings in the text the branch delivers" (`workflows/review-fix-loop.md:82`) and "So one clean pass ends the loop, after one fact-check run and two critics" (`:87`). The row's "20 of 36 and neither of the two reds" matches the candidate table.

**Evidence:** `docs/decisions/log.md:123`, `workflows/review-fix-loop.md:79-89`, `docs/working/research-2026-12-28-text-only-review.md:50-57`

---

## Claim 2: "The rule is (a)'s three agents, at most two passes, and a third when … on the other four, about 19 of 21 faults are kept, the one red among them, for 46% of the review tokens"

**Location:** `docs/roadmap.md:102`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement of the roadmap note with row 100, the workflow and the research doc; the figures themselves are claim 3.
**Legibility-target:** for-orchestrator-synthesis

The trigger wording is the same as `workflows/review-fix-loop.md:82`, quoted in claim 1.

**Evidence:** `docs/roadmap.md:102`, `workflows/review-fix-loop.md:82`

---

## Claim 3: "On the four it covers, (d) keeps about 19 of 21 faults and the one red, for 8.9 of 19.4M (46%); (a) keeps 13 and no red, for 20%. Over all five … about 34 of 36 are kept for 15.5M (60%)"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:58-63`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic from the doc's own per-branch tables and each repetition of the figures (row 100, roadmap, workflow); does not recount the 36 rows or re-measure costs, per the brief.
**Legibility-target:** for-orchestrator-synthesis

Recomputed with inline `python3 -`, exit 0, about 05:21 UTC:
- **Faults on the four branches:** 13 + 6 + 2 = 21. Kept: 13 + 5 + 1.33 = 19.33. Pass 2 loses half each of A13 and A14. Pass 3 keeps the critic's A15 and a third of A16.
- **Cost on the four:** 8.89 / 19.36 = 45.9%. Candidate (a) costs 3.96 / 19.36 = 20.5%.
- **All five, with the excluded branch in full:** 34.33 of 36, and 15.54 / 26.01 = 59.7%.
- **The other line I checked:** "about 31 of 36 faults at 46%" also holds (31.2, 46%).

**Evidence:** `docs/working/research-2026-12-28-text-only-review.md:31-93` (tables as input)

---

## Claim 4: "The rule as built covers four of the five … `feat/loop-spend-approval` changed `docs/dev-cycle.md`" and "`docs/push-rule-in-workflows` is arguable too"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:58-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers condition 1 on the five merged ranges, and a reading of the non-`docs/` changes against condition 2; condition 2 is a judgment, so another reader could exclude a further branch.
**Legibility-target:** for-orchestrator-synthesis

The command, with its range set to `MERGE^1...MERGE^2`, printed `text-only` for all five (about 05:22 UTC). So only condition 2 excludes the first. Its merge does change `docs/dev-cycle.md`, which `scripts/lib/dev-cycle-read.sh:618` describes as "One pass over docs/dev-cycle.md (read_settings, reader_settings)".

`feat/merge-entry-open-points` also added a git command block, but its test runs that command over a fixture: `bash -c "$g" _ "$R" "$S" loop` in `test/scripts/build-loop-orchestrator.bats` (read from the merge diff). The "no test runs" clause therefore does not exclude it.

**Evidence:** `scripts/lib/dev-cycle-read.sh:618`, `test/scripts/build-loop-orchestrator.bats` (diff `a541fadf^1...a541fadf^2`)

---

## Claim 5: "What is text-only is decided by path, with a command …, and then by reading the changed tests" / "Where it is stated: the scope and the agents in SKILL.md, the number of passes in review-fix-loop.md …"

**Location:** `docs/working/research-2026-12-28-text-only-review.md`, "Design" (first and third bullets)
**Type:** Behavioral / Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Design section's description of the test and its list of places; the rest of that section agrees with the code.
**Legibility-target:** for-author

The description predates the fixes. Condition 2 now reads more than the tests. It also lists "a `.md` file that a script reads for settings or rules", "frontmatter that grants tools or runs hooks" and "a changed command block that decides a gate or a merge and that no test runs" (`skills/code-review/SKILL.md:180-185`).

The list of places leaves out two that the branch changed:
- the severity rule, "An instruction that an agent follows … is behavior, not a doc" (`skills/code-review/references/rubric.md:437-439`)
- the merge-entry words ", a text-only review" (`skills/dev-cycle/SKILL.md:1043-1045`)

Precise version: "and then by reading the diff". Add `rubric.md` (severity) and dev-cycle step 7 (the merge entry) to the places. No agent follows this text, so the only effect is a misinformed reader.

**Evidence:** `docs/working/research-2026-12-28-text-only-review.md` "Design", `skills/code-review/SKILL.md:180-185`, `skills/code-review/references/rubric.md:437-439`, `skills/dev-cycle/SKILL.md:1043-1045`

---

## Claim 6: "When the skill's "Text-only scope" section covers your branch, follow "Text-only branches" … no --loop-pass, one fact-check run a pass, fewer passes"

**Location:** `scripts/build-loop.sh:2485`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed prompt on `--start` and `--prompt` and its agreement with the workflow; does not establish that a loop obeys it, or that the installed copy already has the section (it does not until a release).
**Legibility-target:** for-orchestrator-synthesis

Run T passes the test that pins this sentence. The workflow agrees: "run it without `--loop-pass`, and with `--no-gate`… It makes one fact-check run" (`workflows/review-fix-loop.md:81`). The prompt omits `--no-gate`, which does no harm: with no user the gate says "do not ask: take **Continue**" (`skills/code-review/SKILL.md:764`).

**Evidence:** `scripts/build-loop.sh:2485`, `test/scripts/build-loop-dispatch.bats:97`, `bats2.log`

---

## Claim 7: "Every changed file is a plain `.md` file outside a test or fixture folder …, or a test file that still exists, with at least one of the former. No symlink or submodule counts as either. This prints `text-only`"

**Location:** `skills/code-review/SKILL.md:166-178`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers modes, renames, deletions, submodules, odd names, git config and git failure in the bash probe; does not establish that a file named like a test is one (condition 2 has that), and odd names or renamed tests can fall to `full`, the safe side.
**Legibility-target:** for-orchestrator-synthesis

Run P found no input that wrongly printed `text-only`.
- **`text-only`:** `.md` edited, deleted or renamed to `.md`; a name with a space and non-ASCII letters; `.bats` edited, new and executable, or chmod-ed; `foo_test.go`, `x.spec.mts`, `test_x.py`.
- **`full`, modes and types:** executable `.md`, or a chmod either way; symlink to or from `.md`, or a deleted one; submodule named `sub.md`, or a plain one with `diff.ignoreSubmodules=all`.
- **`full`, renames and deletions:** `.sh` to `.md` and the reverse; a deleted test.
- **`full`, names and the rest:** tab or newline in a name; `README.MD`, `.mdx`, `conftest.py`, `helper.bash`; tests only; empty diff; `diff.relative` from a subdirectory.
- **Unchanged by config:** `color.ui`, `color.diff`, `core.abbrev`, `diff.renames`, `diff.noprefix`, `diff.external`.
- **Failing git:** empty stdout and exit 128 (no `main`) or 129 (no repo).

Two cases are stricter than the prose. `a"b.md` (git quotes the name) and a renamed test (its old path is a deletion) both print `full`.

**Evidence:** `skills/code-review/SKILL.md:166-178`, `probe.log`

---

## Claim 8: "a `.md` file that a script reads for settings or rules (in claude-workflows, `docs/dev-cycle.md` and `docs/constraints.md`; a build loop's own brief does not count)"

**Location:** `skills/code-review/SKILL.md:182-184`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that both named files are read by scripts as settings or constraints; does not establish that no other `.md` file is read by some script for data (question files, rubrics and the failure-pattern library are).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:997-998` classes them as "settings (docs/dev-cycle.md), user (docs/constraints.md, the user's: plan D2)". The build loop's prompt quotes constraints from `docs/constraints.md at $MAIN_SHA` (`scripts/build-loop.sh`, prompt text).

**Evidence:** `scripts/lib/dev-cycle-read.sh:618`, `scripts/lib/dev-cycle-read.sh:997-998`

---

## Claim 9: "`--loop-pass` skips the Fact-Check Gate's pause and does nothing else: the pass reviews the full branch, never short-circuits, and runs Stage 2.5. With or without the flag, a pass that finds a `Loop closed at` line starts a new loop, as Step 1 says"

**Location:** `skills/code-review/SKILL.md:200-203`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Steps 1, 4, 6 and 7, Stage 1, Stage 2.5 and `rubric.md`; the Stage 1.5 and short-circuit sections carry no text-only exception of their own, so an agent must have read this section.
**Legibility-target:** for-orchestrator-synthesis

- **Step 6:** "On a text-only scope it only skips that pause" (`:321`).
- **Stage 2.5:** "On a `--loop-pass` (but not on a text-only scope), skip it too" (`:1123`).
- **Stage 1:** "but one on a text-only scope, which is k=1 too" (`:528`).
- **`Loop closed at`:** Step 1 words the rule for a loop pass. This bullet extends it, and `rubric.md:27` agrees: "a later pass of a loop that finds it".

**Evidence:** `skills/code-review/SKILL.md:132-153`, `:315-321`, `:528-531`, `:1122-1125`, `skills/code-review/references/rubric.md:26-30`

---

## Claim 10: "`--all-critics` turns this section off", "Step 5 selects no critic, `architecture-review` included. `--include` still adds one", and the skipped-critic row and `text-only at <sha>` line

**Location:** `skills/code-review/SKILL.md:194-208`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Step 6 and the rubric template; does not establish how `--only` or `--exclude` combine with a text-only scope, which no text states.
**Legibility-target:** for-orchestrator-synthesis

Step 6: "It also turns off the smaller review of a text-only scope" (`:307-308`). Template: "`**Scope:** [branch/range][, text-only at <sha>]`" (`rubric.md:77`) and "or left out on a text-only scope" (`rubric.md:176`).

The worked example mirrors the second line. Its Scope line has no optional part, and it needs none: the contract tests pass (run T).

**Evidence:** `skills/code-review/SKILL.md:300-308`, `skills/code-review/references/rubric.md:35-37`, `:77`, `:173-181`, `bats.log`

---

## Claim 11: "An instruction that an agent follows … is behavior, not a doc: a high-confidence Incorrect about what it has the agent do, or about a command it quotes, is 🔴"

**Location:** `skills/code-review/references/rubric.md:437-439`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the mapping table, the rest of its paragraph, SKILL.md's link and the short-circuit's definition; it applies to every review, not only text-only ones, and row 100 does not say so.
**Legibility-target:** for-orchestrator-synthesis

The table has "Incorrect (high confidence), **behavioral**" at 🔴 and "Incorrect (high) on a comment/doc only" at 🟡 (`rubric.md:397-398`). The new sentence only says which side an instruction falls on. SKILL.md defines the short-circuit red as Incorrect on "**behavioral/contract** code" against "comment/doc-only" (`:782-784`), which does not conflict. The linked heading and phrase exist (`rubric.md:391`, `:429`).

**Evidence:** `skills/code-review/references/rubric.md:391-449`, `skills/code-review/SKILL.md:198-199`, `:782-784`

---

## Claim 12: "WHAT being the gate's `rubric` lines in plain words and nothing else" beside "then ", a text-only review" when that rubric's `**Scope:**` line says `text-only at` (… the gate prints no such line)"

**Location:** `skills/dev-cycle/SKILL.md`, step 7 "How it was reviewed" (`:1043-1045` for the new text)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the paragraph's internal consistency and "the gate prints no such line"; does not establish how a cycle resolves the tension.
**Legibility-target:** for-author

The added instruction is right about the gate: `scripts/lib/rubric-check.sh` never mentions `Scope` (paraphrased — no quote available because the claim is an absence; `grep -n Scope` gave no match). But the paragraph still opens with "WHAT being the gate's `rubric` lines in plain words and nothing else". The new words come from the rubric itself, not from a gate line.

The exception is explicit and local, so the likely effect is small. Precise version: "…and nothing else but the text-only note below".

**Evidence:** `skills/dev-cycle/SKILL.md` step 7 "How it was reviewed", `scripts/lib/rubric-check.sh`

---

## Claim 13: The text-only tests: "its command prints text-only for .md files and tests alone, full for anything else, and nothing when git fails" and the wording test after it

**Location:** `test/skills/code-review-factcheck-replication.bats:253`, `:324`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both tests pass and fail when the main guards are broken; does not establish coverage of the surviving mutations listed below.
**Legibility-target:** for-orchestrator-synthesis

Run M broke the rule 23 ways.
- **Caught (10):** dropping `--no-renames`, `--no-relative`, the test-mode check, the `.md`-mode check or the `\.` in `\.md`; allowing deleted tests; `&&` to `;` after git; one fact-check to three; dropping `--no-gate`; cap two to three.
- **Survived, command (5):** `--ignore-submodules=none`, `core.quotePath=false`, singular `fixture/`, singular `test/` and `testdata/`. The test's `test/fixtures/case.md` is caught by either folder name.
- **Survived, wording (8):**
  - in SKILL.md: the own-brief exception, "a file the command took for a test that is not one", "names the critics that will run", Step 6's loop-pass line and the Stage 2.5 exception
  - in the workflow: "still needs one confirming pass" and "`Iteration N of 2`"
  - in dev-cycle: `text-only at`

**Evidence:** `test/skills/code-review-factcheck-replication.bats:227-348`, `bats.log`, `mut.log`

---

## Claim 14: pr-prep 3a, 3d and 3e and the quick reference: "fewer passes, none with `--loop-pass`, one fact-check run each"; "item 1 and the short-circuit paragraph below the list do not apply"; "usually 2"

**Location:** `workflows/pr-prep.md:159`, `:235`, `:255`; `guides/pr-prep-quick-ref.md:23`, `:53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with "Text-only branches" and that each link's anchor exists; 3e's last sentence still names only a "fourth iteration", and the text-only gate comes from the linked section.
**Legibility-target:** for-orchestrator-synthesis

"Usually 2" matches "The cap is two passes, or three once a third is due" (`workflows/review-fix-loop.md:87`). 3d's exception covers both the range item (`pr-prep.md:237`) and the paragraph "Pass `--loop-pass` to `/code-review` on any pass you expect to be followed by a fix" (`:243-244`).

**Evidence:** `workflows/pr-prep.md:159`, `:235-247`, `:255`, `guides/pr-prep-quick-ref.md:23`, `:53`, `workflows/review-fix-loop.md:77-87`

---

## Claim 15: "The last pass is the second. It is the third only when … The first pass is the last when … judge both conditions … again on the tip … The cap is two passes, or three once a third is due … Everything else here holds, the exit conditions … included"

**Location:** `workflows/review-fix-loop.md:81-87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a walk of the outcomes below through exits 1 to 3, the gate and the send-back block; does not cover a red waived by the owner in pass 2, where exit 2 and "the third only when" both read as applying.
**Legibility-target:** for-orchestrator-synthesis

- **Pass 1 clean, or only record fixes:** it is the last pass and exit 1, 2 or 3 fits. The general rule, "is followed by another pass, unless it was the last" (`:63`), allows it.
- **Pass 1 with ambers fixed in delivered text:** pass 2 follows.
- **Pass 2 with one or two ambers fixed:** last pass, exit 3 ("Last pass's findings fixed", `:69`).
- **Pass 2 with a red, or three or more findings:** pass 3 follows, then exit 3 or the cap gate.
- **The re-check fails after pass 1 or 2:** the next pass runs under the full rules on the same counter. After pass 3 the text says "that takes a cap decision first", as `:75` and `:109` do.
- **Send-back:** at the cap, the block needs a `Loop closed at` line. A loop that ended by exit 3 has none, so it takes the cap decision, the same as a full-review loop (`:47`). A loop that ended after pass 1 "has not used it up", so it may make its second pass.

**Evidence:** `workflows/review-fix-loop.md:24-89`, `:107-127`

---

## Claim 16: Commit messages ee89fd60 and a34ad03a ("The scope command checks modes on test files too", "both conditions are judged again on the committed tip", "A wrong instruction is red in rubric.md", "two findings, both wording")

**Location:** commits `ee89fd60`, `a34ad03a`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers each listed change against `git diff ea65edaf..HEAD`; does not establish the drift check's own finding counts, whose output is not in the repo (the rubric's total of five fits 3 + 2).
**Legibility-target:** for-orchestrator-synthesis

Each bullet has its change, for example `substr($1, 2, 13) ~ /^(000000|100(644|755)) 100(644|755)$/` on the test line (`skills/code-review/SKILL.md:172`). "The third-pass count of three rests on the one branch the rule now excludes… said so in the text" is at `workflows/review-fix-loop.md:89`: "the count of three rests on the fifth branch alone".

Apart from claims 5 and 12, I found no pass 2 fix that contradicts text elsewhere.

**Evidence:** `skills/code-review/SKILL.md:172`, `workflows/review-fix-loop.md:84-89`, `skills/code-review/references/rubric.md:437-439`

---

## Submitted Claims

## Claim 17: "The security and API-consistency critics are dispatched on each text-only pass, with no Stage 1.5 skip and no short-circuit"

**Submitted by:** security-reviewer
**Location:** `skills/code-review/SKILL.md:194`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the instructions say; does not establish that an agent obeys them, nor cover a user's `--only` or `--exclude`, the interactive "Skip critics" answer, or a missing skill file, each of which can still drop a critic.
**Legibility-target:** for-orchestrator-synthesis

"Stage 2 runs the security and API-consistency critics, both always: Stage 1.5 skips neither" (`:194`), and the pass "never short-circuits" (`:201`). Step 4 lists both without an exception. Step 6 limits `--loop-pass` to the pause (`:321`). pr-prep 3d switches off the short-circuit paragraph (`workflows/pr-prep.md:235`).

**Evidence:** `skills/code-review/SKILL.md:194-203`, `:264-267`, `:315-321`, `workflows/pr-prep.md:235`

---

## Claim 18: "For .md files beside requirements.txt, amd or no main branch, the scope command does not print text-only"

**Submitted by:** security-reviewer
**Location:** `skills/code-review/SKILL.md:170-177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exactly these three cases in a scratch repo; claim 7 has the wider probe.
**Legibility-target:** for-orchestrator-synthesis

Run P: `requirements.txt => [full]`, `amd => [full]`, and `no main rc=128 out=[]` with git's error on stderr.

**Evidence:** `skills/code-review/SKILL.md:170-177`, `probe.log`

---

## Claim 19: "The loop prompt sends the loop to the installed workflow copy for the text-only rule"

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:2485`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the path the prompt prints; the prompt's stated fallback, the default branch's copy when none is installed, still applies, and the scope test itself is in the code-review skill, which the prompt names without a path.
**Legibility-target:** for-orchestrator-synthesis

The sentence names "~/.claude/workflows/review-fix-loop.md", and run T checks it in the printed prompt. The same prompt says "Follow the installed copy of every workflow… never your worktree's".

**Evidence:** `scripts/build-loop.sh:2481`, `scripts/build-loop.sh:2485`, `bats2.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-28-text-only-review.md`, "Design"): says the second half of the test is "reading the changed tests", but condition 2 now also covers settings files, frontmatter and command blocks. The list of places leaves out `rubric.md` and dev-cycle step 7.
- **Claim 12** (`skills/dev-cycle/SKILL.md`, step 7 "How it was reviewed"): "the gate's `rubric` lines … and nothing else" now sits beside an instruction to add words read from the rubric itself. Name the exception in the first sentence.

### Unverifiable
None.

---

## Goal-Alignment Note

- **Success criterion restated:** a report structured per the code-fact-check skill, returned in full in the final message.
- **Answered:** all seven listed checks and the three submitted claims. The command ran on about 45 cases and never wrongly printed `text-only`. The four-branch figures recompute, and the loop walk found no dead end. The two amber-class findings are wording: one in a record, one in a dev-cycle instruction.
- **Out of scope:** the 36 rows, their passes and the cost table (verified in passes 1 and 2), and the accuracy of `docs/reviews/`.
- **Escalate:** to the orchestrator, no blocker. Three things to know, since no pass reads later fixes:
  - Five guards in the scope command and eight wordings have no test that fails without them (claim 13).
  - The owner-waived red in pass 2 reads two ways (claim 15, `Scope`).
  - The new 🔴 rule in `rubric.md` applies to every review, which row 100 does not say (claim 11).
- The worktree is unchanged, and no probe is left running.
