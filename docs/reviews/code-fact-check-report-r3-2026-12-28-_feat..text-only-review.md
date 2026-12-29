Commit: a34ad03a

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-text-only-review (branch feat/text-only-review)
**Scope:** `git diff main...HEAD`, full branch; `docs/reviews/` read as context only
**Checked:** 2026-12-28
**Total claims checked:** 20
**Summary:** 18 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

**Replication:** one replicate of this pass; no merge done here.
**Hallucination log:** the entries I read (the start of `docs/reviews/hallucination-patterns.md`) match no claim here.

**Execution provenance** (all logs in `/tmp/claude-1000/s/972619912921/scratchpad/fc3r3/`):

| Log | Command, cwd | Exit | Time (-08:00) |
|---|---|---|---|
| `probe.log` | `timeout 100 bash probe.sh`; scratch repos under `fc3r3/`; `block.sh` is the block extracted from SKILL.md; awk is mawk 1.3.4 | 0 | 21:21:42 |
| `bats.log` | `timeout 550 bats` on `code-review-factcheck-replication`, `-format-contract`, `-format`, `-report-names` and `build-loop-dispatch`; worktree | 0 (87 ok, 0 not ok) | 21:21:43 |
| `replay.log` | the block with `M^1...M^2` for each of the five merges, then as written; worktree | not recorded | 21:22:33 |
| `mut.log` | `timeout 580 python3 -I mut.py`: 27 one-edit mutations, each followed by the suite; a `git archive` copy in `fc3r3/m` | 0 | 21:22:35 |
| `figures.log` | `python3 -I` recomputing the sums from the research doc's two tables; worktree | 0 | 21:24:30 |

The worktree is clean and no probe is running.

---

## Claim 1: "at most two passes, or three when the second finds a red, leaves one open, or finds three or more red and amber faults in the delivered text … about 19 of the 21 … the one red among them, for 46% … about 34 of 36 for 60%"

**Location:** `docs/decisions/log.md:123`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers row 100's trigger, agents, figures and its narrowing of rows 63 and 90; does not establish that row 100 records the `rubric.md` severity sentence, which applies to every review and which the row does not mention.
**Legibility-target:** for-orchestrator-synthesis

- The trigger matches the workflow: "It is the third only when the second raised a Must Fix finding, left one open, or raised three or more Must Fix and Must Address findings in the text the branch delivers" (`workflows/review-fix-loop.md`, "Text-only branches").
- Rows 63 and 90 each carry "(Narrowed by row 100 for text-only changes.)".
- The figures recompute (Claim 3).

**Evidence:** `docs/decisions/log.md:86`, `:113`, `:123`; `workflows/review-fix-loop.md:77-89`; `figures.log`

---

## Claim 2: "The rule is (a)'s three agents, at most two passes, and a third when the second finds a red, leaves one open, or finds three or more … about 19 of 21 faults are kept, the one red among them, for 46%"

**Location:** `docs/roadmap.md:102`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the rule, the figures and "(a) and (b) come out the same … (c) found none", against the workflow and the research doc; does not re-run candidate (c).
**Legibility-target:** for-orchestrator-synthesis

The research doc's candidate table gives (a) and (b) "20 | 0 | 5.3 (20%)" and (c) "0 | 0" (`docs/working/research-2026-12-28-text-only-review.md`, "Candidates"). The rule text matches Claim 1's quote.

**Evidence:** `docs/roadmap.md:102`; `docs/working/research-2026-12-28-text-only-review.md:48-56`; `figures.log`

---

## Claim 3: "On the four it covers, (d) keeps about 19 of 21 faults and the one red, for 8.9 of 19.4M (46%); (a) keeps 13 and no red, for 20%. Over all five … about 34 of 36 are kept for 15.5M (60%)."

**Location:** `docs/working/research-2026-12-28-text-only-review.md:58-62`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic from the doc's own tables, and condition 1 on all five merges; does not recount the 36 rows or the costs (passes 1 and 2 did), and does not settle condition 2 for `docs/push-rule-in-workflows`, which the doc itself calls arguable.
**Legibility-target:** for-orchestrator-synthesis

| Figure | Recomputed |
|---|---|
| (d) on four | 19.33 of 21; 8.89 of 19.36M = 45.9% |
| (a) on four | 13; 3.96M = 20.5% |
| Five, one of them in full | 34.33 of 36; 15.54 of 26.01M = 59.7% |
| (d) on five | 33.0; 12.87M = 49.5% |
| Red as the only trigger | 31.2; 46.0% |

- The path command prints `text-only` for all five merges, so `feat/loop-spend-approval` is excluded by condition 2, as the doc says. Its merge changed `docs/dev-cycle.md` (7 insertions, 3 deletions).
- The other four changed neither that file nor `docs/constraints.md`.

**Evidence:** `docs/working/research-2026-12-28-text-only-review.md:29-96`; `figures.log`; `replay.log`

---

## Claim 4: "What is text-only is decided by path, with a command that prints `full` for anything it does not know, and then by reading the changed tests."

**Location:** `docs/working/research-2026-12-28-text-only-review.md:109-111`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Design bullet against the rule as it now stands; does not affect the figures or the rule text itself.
**Legibility-target:** for-author

The two-step mechanism is right, but the second step is now wider than the changed tests. SKILL.md's condition 2 reads "Reading the diff finds none of these" (`skills/code-review/SKILL.md:178`). Besides test faults, it lists:
- "a `.md` file that a script reads for settings or rules"
- "frontmatter that grants tools or runs hooks"
- "a changed command block that decides a gate or a merge and that no test runs"

The command also judges file modes, not only paths. Precise version: "by path and file mode, and then by reading the diff for what SKILL.md's condition 2 lists". The same doc's line 58 already mentions the settings-file condition.

**Evidence:** `docs/working/research-2026-12-28-text-only-review.md:109-111`, `:58-60`; `skills/code-review/SKILL.md:165-184`

---

## Claim 5: "If none holds after 3 loops (usually 2 on a text-only branch), stop and record the cap decision"

**Location:** `guides/pr-prep-quick-ref.md:53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the workflow's cap and that the link target heading exists; does not establish how often a third pass comes due in practice.
**Legibility-target:** for-orchestrator-synthesis

The workflow says "The cap is two passes, or three once a third is due." (`workflows/review-fix-loop.md`, "Text-only branches").

**Evidence:** `guides/pr-prep-quick-ref.md:23`, `:53`; `workflows/review-fix-loop.md:77-87`

---

## Claim 6: "Every changed file is a plain `.md` file outside a test or fixture folder (the names in the command), or a test file that still exists, with at least one of the former. No symlink or submodule counts as either. This prints `text-only`"

**Location:** `skills/code-review/SKILL.md:166-176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the default `main...HEAD` range under mawk; does not establish behavior under gawk or BSD awk, or how `--staged` or `--pr` scopes are to be put into the command.
**Legibility-target:** for-orchestrator-synthesis

No probe differed from the text.
- **`text-only`:** a new, edited, deleted or renamed `.md`; an edited test; a test's mode change; non-ASCII and spaced names; `color.ui=always`.
- **`full`:**
  - Tests: a deleted or renamed test, tests only.
  - Renames and modes: `.sh`↔`.md` renames, an executable `.md`.
  - Symlinks and submodules: a symlink added, deleted or swapped in; submodules named `.md` or `.bats`, also with `diff.ignoreSubmodules=all`.
  - Names: a tab, newline or quote in the name; `.MD`; `tests/a.md`; `testdata/a.md`.
  - Other: an empty diff; a script seen from a subdirectory with `diff.relative`.
- **Nothing printed:** a missing `main` (exit 128) and no repository (exit 129).

Residue: an executable *test* (mode 755) counts as a test, as the regex intends. Names with a tab or quote fail closed.

**Evidence:** `skills/code-review/SKILL.md:166-176`; `probe.log`

---

## Claim 7: "a `.md` file that a script reads for settings or rules (in claude-workflows, `docs/dev-cycle.md` and `docs/constraints.md`; a build loop's own brief does not count)"

**Location:** `skills/code-review/SKILL.md:178-184`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers those two files as the ones the build loop reads for settings and constraints; does not establish that no other script-read `.md` (question entries, cycle records, rubrics) could be argued to hold rules.
**Legibility-target:** for-orchestrator-synthesis

- `read_settings()` starts with `local f=docs/dev-cycle.md` and later sets `f=docs/constraints.md` (`scripts/build-loop.sh:1204`, `:1265`; excerpts, the function continues past both).
- `truthrule()` labels the two `"settings"` and `"user"` (`scripts/lib/dev-cycle-read.sh:1015-1016`).
- The other `.md` reads I found are data: questions, roadmap, cycle records (paraphrased — no quote available because this is a grep over many scripts).

**Evidence:** `scripts/build-loop.sh:1204`, `:1265`, `:2268`; `scripts/lib/dev-cycle-read.sh:1009-1019`

---

## Claim 8: The "On a text-only scope" list: one fact-check run, the two critics, `--loop-pass`, `--all-critics`, `Loop closed at`, the Scope line

**Location:** `skills/code-review/SKILL.md:189-207`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Steps 1, 4, 5, 6 and 7 and Stages 1, 1.5 and 2.5; does not establish that Stage 1.5, Step 5 or the short-circuit section repeat the exception (they do not), or that Step 1 itself covers a pass without the flag.
**Legibility-target:** for-orchestrator-synthesis

- **Stage 1:** "applies to every run without `--loop-pass`** but one on a [text-only scope]… which is k=1 too".
- **Stage 2.5:** "On a `--loop-pass` (but not on a [text-only scope]…), skip it too" (`:1122`).
- **Step 6:** "On a [text-only scope]… it only skips that pause", and `--all-critics` "also turns off the smaller review".
- **Short-circuit:** it "Applies **only** when `--loop-pass` was passed"; the section's "never short-circuits" overrides it when the flag is given.
- **`Loop closed at`:** Step 1 states the new-loop rule inside its loop-pass paragraph. The section extends it with "With or without the flag". No text contradicts that.

**Evidence:** `skills/code-review/SKILL.md:116-145`, `:189-207`, `:266-270`, `:300-321`, `:518-535`, `:766-851`, `:1122-1125`

---

## Claim 9: "1 on a `--loop-pass` or a text-only scope, 3 on any other run … A text-only branch's two passes read `Fact-check runs: 1, 1`, and the `**Scope:**` line says `text-only at <sha>`"

**Location:** `skills/code-review/references/rubric.md:35-37`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with SKILL.md and the template, and that the format suites pass; does not establish that the worked example shows the optional Scope part (it does not).
**Legibility-target:** for-orchestrator-synthesis

- The template has `**Scope:** [branch/range][, text-only at <sha>]`, optional by its brackets.
- The worked example's Scope line, "feat/example-branch (12 commits, 340 lines)", is a valid instance of it.
- The "left out on a text-only scope" sentence is mirrored in the example.
- "a later pass of a loop that finds it" agrees with SKILL.md's "With or without the flag".

**Evidence:** `skills/code-review/references/rubric.md:24-48`, `:77`, `:175-177`; `test/skills/code-review/rubric-current-format.md:6`, `:84-86`; `bats.log`

---

## Claim 10: "An instruction that an agent follows (a skill, a workflow, a prompt) is behavior, not a doc: a high-confidence Incorrect about what it has the agent do, or about a command it quotes, is 🔴."

**Location:** `skills/code-review/references/rubric.md:439-441`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the rest of the paragraph, the mapping table and the short-circuit's definition of a red; does not establish that the rule is limited to text-only scopes (it applies to every review).
**Legibility-target:** for-orchestrator-synthesis

- **Mapping table:** 🔴 for "Incorrect (high confidence), **behavioral**", 🟡 for "**Incorrect (high) on a comment/doc only**". The new sentence says which side an instruction falls on.
- **Short-circuit mechanic 1:** "behavioral/contract" against "comment/doc-only". No conflict.
- **SKILL.md `:198`:** links here and no longer restates the tier.

**Evidence:** `skills/code-review/references/rubric.md:395-399`, `:429-441`; `skills/code-review/SKILL.md:198-199`, `:780-786`

---

## Claim 11: "then \", a text-only review\" when that rubric's `**Scope:**` line says `text-only at` (read that from the rubric itself; the gate prints no such line)"

**Location:** `skills/dev-cycle/SKILL.md:1043-1045`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the gate's rubric reader never handles the Scope line and that the string matches what SKILL.md and rubric.md write; does not establish that a test pins this clause (I found none).
**Legibility-target:** for-orchestrator-synthesis

- A case-insensitive search for `scope` in `scripts/lib/rubric-check.sh` returns nothing (paraphrased — no quote available because the claim is about absence).
- The paragraph opens with "the gate's `rubric` lines in plain words and nothing else". The new clause is an explicit exception to that, inside the `fact-check-runs` clause.

**Evidence:** `skills/dev-cycle/SKILL.md:1031-1056`; `scripts/lib/rubric-check.sh`

---

## Claim 12: "its command prints text-only for .md files and tests alone, full for anything else, and nothing when git fails"

**Location:** `test/skills/code-review-factcheck-replication.bats:239`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the test passes and fails when the main parts of the command break; does not establish coverage of `core.quotePath`, `--ignore-submodules=none`, `testdata/` or `tests/` (plural).
**Legibility-target:** for-orchestrator-synthesis

- **The test failed when I:**
  - removed `--no-renames` or `--no-relative`, or replaced the `&&` after git;
  - removed the mode check on tests or on `.md`, or allowed deleted tests;
  - dropped the "at least one text file" condition, or accepted `.bash` as a test.
- **It still passed when I:** dropped `-c core.quotePath=false`, `--ignore-submodules=none` or `testdata|`, or changed `tests?` to `tests`. Claim 6's probes show that the shipped command handles those cases.

**Evidence:** `test/skills/code-review-factcheck-replication.bats:229-308`; `bats.log`; `mut.log`

---

## Claim 13: "one fact-check run, security and API consistency always, no performance critic, and the loop's pass count in the workflow"

**Location:** `test/skills/code-review-factcheck-replication.bats:310`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the clauses named in the title, as exact-phrase pins; does not establish pins on the exceptions outside the section or on clauses the test does not list.
**Legibility-target:** for-orchestrator-synthesis

- **A test failed when I changed:** the workflow's fact-check count, its cap or its "full rules" clause; the rubric's 🔴; pr-prep 3d's exception. `build-loop-dispatch.bats` failed when I changed the loop prompt's sentence.
- **It still passed when I:**
  - removed the Stage 2.5 exception, Step 6's two sentences or `--include` "still adds one";
  - removed the "not on a text-only scope" note from a core-critic list;
  - removed "A branch that becomes text-only during its loop…";
  - changed "Stage 1.5 skips neither" to "may skip either" (the pin ends at "both always");
  - changed dev-cycle's `text-only at`.

**Evidence:** `test/skills/code-review-factcheck-replication.bats:310-354`; `test/scripts/build-loop-dispatch.bats:97`; `mut.log`

---

## Claim 14: pr-prep's three exceptions: "fewer passes, none with `--loop-pass`, one fact-check run each"; "item 1 and the short-circuit paragraph below the list do not apply"; "hard cap: 3 iterations; usually 2"

**Location:** `workflows/pr-prep.md:159`, `:235`, `:255`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with "Text-only branches" and SKILL.md; does not establish that pr-prep mentions `--no-gate` (it does not; the linked section does).
**Legibility-target:** for-orchestrator-synthesis

- Item 1 is the `--loop-pass --range` instruction, and the paragraph below the list is "First-red short-circuit on intermediate passes". Those are the two that a text-only pass must not follow.
- Items 2 and 3 (verify prior findings, spot-check fixes) still apply and contradict nothing.
- 3e's closing "Do not begin a fourth iteration" still holds under a lower cap.

**Evidence:** `workflows/pr-prep.md:159`, `:235-247`, `:255`; `workflows/review-fix-loop.md:77-87`

---

## Claim 15: The last-pass rules, the closing re-check and "The cap is two passes, or three once a third is due … count to that number"

**Location:** `workflows/review-fix-loop.md:81-87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the walks below through exits 1 to 3, the cap decision and the send-back block; does not cover a clean first pass whose Consider items are then fixed in the delivered text (Claim 16).
**Legibility-target:** for-orchestrator-synthesis

| Case | Result |
|---|---|
| Pass 1 has ambers fixed only in the records | Last pass, exit 3. The general rule allows it: "followed by another pass, unless it was the last" |
| Pass 1 has an amber closed without a fix | Last pass, exit 2 |
| Pass 1 has a red or a text fix | Pass 2 follows |
| Pass 2 has 1 or 2 ambers, fixed | Last pass, exit 3 |
| Pass 2 has a new or open red, or 3 or more in the text | Pass 3 is due and the cap becomes 3 |
| Pass 2 leaves only an unexplained open amber | No exit holds, so the cap decision comes at 2 |
| The re-check fails after pass 1 or 2 | The next pass runs under the full rules on the same counter; a third pass is then a k=3 confirming pass |
| The re-check fails after pass 3 | Cap decision first, as "The counter carries across dispatches" requires |
| Send-back | The block needs a `Loop closed at` line, which only a clean last pass writes. Without one it exits 1 and the cap decision comes at the lower number |

A one-pass loop that is sent back "has not used it up", so it may make its second pass.

**Evidence:** `workflows/review-fix-loop.md:24-87`, `:104-128`

---

## Claim 16: "Everything else here holds, the exit conditions … included. So one clean pass ends the loop, after one fact-check run and two critics."

**Location:** `workflows/review-fix-loop.md:87`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a first pass that is clean (no red or amber) but whose Consider items are fixed in the delivered text; does not affect a clean pass followed by no text fix, where the sentence is exactly right.
**Legibility-target:** for-author

Two rules give different answers in that one case:
- **The exit conditions end the loop.** "a Consider item never holds the loop or picks its exit" (`:65`), and exit 1 says "One such pass is enough".
- **The first-pass bullet does not.** The first pass is the last only when "its fixes, if any, touch only the branch's own records" (`:83`). "Its fixes" is not limited to red and amber findings, so a cheap Consider fix to the text makes a second pass due.

pr-prep tells the author to "Fix if cheap" for Consider items (`workflows/pr-prep.md:179`), so the case is likely.

The bullet's reading errs toward more review, so nothing unsafe follows. The cost is a possible extra pass, or an agent picking either rule. Precise version, depending on which is meant:
- "its fixes to Must Address findings, if any, touch only…", or
- "So one clean pass ends the loop, unless a Consider fix then changes the delivered text."

**Evidence:** `workflows/review-fix-loop.md:63-71`, `:83`, `:87`; `workflows/pr-prep.md:179`

---

## Claim 17: "one pass found 20 of the 36 … neither of the two red ones … On the other four, this rule keeps about 19 of 21 faults and the one red, for 46% … the count of three rests on the fifth branch alone, and no branch had a clean first pass"

**Location:** `workflows/review-fix-loop.md:89`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the restated figures against the research doc's tables and Claim 3's sums; does not recount the rubric rows.
**Legibility-target:** for-orchestrator-synthesis

- The findings table gives 20 for pass 1, with both R1s in pass 2 and no empty pass-1 cell.
- The doc says of the count that "Its only case is the branch the rule now excludes; on the other four it changes nothing". That holds: those four raised a red, or one, two and none.

**Evidence:** `workflows/review-fix-loop.md:89`; `docs/working/research-2026-12-28-text-only-review.md:29-37`, `:71-78`; `figures.log`

---

## Submitted Claims

## Claim 18: "The security and API-consistency critics are dispatched on each text-only pass, with no Stage 1.5 skip and no short-circuit"

**Submitted by:** security-reviewer (the brief names no critic; the rubric attributes the routed claims to it)
**Location:** `skills/code-review/SKILL.md:194-203`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the instructions require; does not establish that an agent complies, or cover a user's `--exclude` or `--only`, or a standalone run without `--no-gate` where the user answers the Fact-Check Gate with "Skip critics" or "Fix first".
**Legibility-target:** for-orchestrator-synthesis

- "Stage 2 runs the security and API-consistency critics, both always: Stage 1.5 skips neither", and the pass "never short-circuits".
- Step 4 excepts only `performance-reviewer`, and Step 6 limits `--loop-pass` to the pause.
- pr-prep 3d sets the short-circuit paragraph aside.
- In the loop, "with `--no-gate`" closes the gate's skip option. With no user present the gate takes Continue anyway.

**Evidence:** `skills/code-review/SKILL.md:194-203`, `:266-270`, `:300-321`, `:749-764`; `workflows/pr-prep.md:235`; `workflows/review-fix-loop.md:81`

---

## Claim 19: "For .md files beside requirements.txt, amd or no main branch, the scope command does not print text-only."

**Submitted by:** security-reviewer (attribution as in Claim 18)
**Location:** `skills/code-review/SKILL.md:170-176`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these three inputs under mawk; does not establish that the agent treats empty output as the full review beyond the section's "a doubt about either means the full review".
**Legibility-target:** for-orchestrator-synthesis

- `a.md` with `requirements.txt`: `full`.
- `a.md` with `amd`: `full`.
- No `main` branch: empty stdout, exit 128, git's error on stderr.

**Evidence:** `skills/code-review/SKILL.md:170-176`; `probe.log`

---

## Claim 20: "The loop prompt sends the loop to the installed workflow copy for the text-only rule"

**Submitted by:** security-reviewer (attribution as in Claim 18)
**Location:** `scripts/build-loop.sh:2485`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the printed prompt's text; does not establish that the installed copy has the rule yet (the installed SKILL.md has no "Text-only" section, so the rule starts with the release that carries it, as the research doc says).
**Legibility-target:** for-orchestrator-synthesis

- The prompt says "follow "Text-only branches" in ~/.claude/workflows/review-fix-loop.md instead: no --loop-pass, one fact-check run a pass, fewer passes."
- Two lines earlier it says "Follow the installed copy of every workflow… never your worktree's".
- `build-loop-dispatch.bats` checks the rendered line, and it failed when I altered the sentence.

**Evidence:** `scripts/build-loop.sh:2483-2485`; `test/scripts/build-loop-dispatch.bats:97`; `bats.log`; `mut.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-28-text-only-review.md:109`): says the second step is "reading the changed tests"; condition 2 also covers settings files, tool-granting frontmatter and untested command blocks, and the command also judges file modes.
- **Claim 16** (`workflows/review-fix-loop.md:87`, against `:83` and `:65`): "one clean pass ends the loop" and the first-pass bullet disagree when a clean first pass's Consider items are fixed in the delivered text. Limit "its fixes" to Must Address findings, or state the exception.

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report structured per the code-fact-check skill, returned in full in your final message.
- Answered: yes — all seven listed areas and the three submitted claims have verdicts.
- Out of scope: the recount of the 36 rows, their passes and the cost table (told not to); `docs/reviews/`; earlier commit messages, which passes 1 and 2 covered.
- Escalate: (1) Claims 4 and 16 are wording fixes that no pass will read, so check them by hand or with the drift check. (2) The `rubric.md` severity sentence applies to every review, not only text-only ones, and row 100 does not record it. (3) The test gaps in Claims 12 and 13 are for the orchestrator to weigh; none is a false claim.
- Decisions I made: grouped agreeing statements of one section under one claim. Read "its fixes" in the first-pass bullet literally, which is why Claim 16 is not Verified.
