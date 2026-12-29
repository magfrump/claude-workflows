Commit: a34ad03a

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-text-only-review (claude-workflows)
**Scope:** `git diff main...HEAD`, feat/text-only-review, whole branch (docs/reviews/ is context only)
**Checked:** 2026-12-28 (executions 2026-12-29T05:21Z to about 05:30Z)
**Total claims checked:** 23
**Summary:** 20 verified, 3 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable
**Replication:** k=1 of this run

The hallucination log was read. No claim matches a logged pattern, and there is nothing to add. No worktree file was edited.

Captured output, all in `/tmp/claude-1000/s/972619912921/scratchpad/fc3r1/`:

| Tag | What ran | cwd | Exit | Time (UTC) | Output file |
|---|---|---|---|---|---|
| X1 | `timeout 60 bash probe.sh <dir>`: the block extracted from SKILL.md, over scratch repos | scratch repo | 0 (the calling shell line returned 1, from a later `which`) | 05:21:51 | `probe.out` |
| X2 | `timeout 500 bats test/skills/code-review-factcheck-replication.bats test/skills/code-review-format-contract.bats test/skills/subagent-context-delivery.bats` | worktree | 0, 52 ok | 05:21:52 | `bats.out` |
| X3 | `timeout 300 bats -f 'review pass\|prompt' test/scripts/build-loop-dispatch.bats` | worktree | 0 | after X2 | `bats2.out` |
| X4 | `timeout 580 python3 -I mut.py <clone>`: 32 mutations, each followed by the matching bats test | scratch clone | not captured (piped through `tee`); all 32 results printed | 05:22:31 | `mut.out` |

---

## Claim 1: "one fact-check run, the security critic and the API-consistency critic on each pass, and at most two passes, or three when the second finds a red, leaves one open, or finds three or more red and amber faults in the delivered text … One clean pass ends the loop"

**Location:** `docs/decisions/log.md:123` (with the "Narrowed by row 100" notes at `:86` and `:113`)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the workflow and the skill; does not establish that agents will follow it.
**Legibility-target:** for-orchestrator-synthesis

It matches "The last pass is the second. It is the third only when the second raised a Must Fix finding, left one open, or raised three or more Must Fix and Must Address findings" (`workflows/review-fix-loop.md:82`). It also matches "So one clean pass ends the loop" (`:87`).

**Evidence:** `workflows/review-fix-loop.md:81-87`, `skills/code-review/SKILL.md:189-204`

---

## Claim 2: "about 19 of the 21 … the one red among them, for 46% … over all five … about 34 of 36 for 60%"; "a single pass … keeps 20 of 36 and neither of the two reds"

**Location:** `docs/decisions/log.md:123`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic from the research doc's own tables; does not recount the 36 rows or the logs. Which branches the rule covers is Claim 4b.
**Legibility-target:** for-orchestrator-synthesis

Recomputed (paraphrased — no quote available because these are sums over two tables):
- **Faults on the four branches:** 13 + 6 + 2 = 21. Kept: 13 + 5 + 1⅓ = 19.3.
- **Cost on the four:** 8.89 of 19.36 = 45.9%.
- **All five:** 34.3 of 36 kept, for 15.54 of 26.01 = 59.7%.

**Evidence:** `docs/working/research-2026-12-28-text-only-review.md:31-38`, `:88-94`

---

## Claim 3: "The rule is (a)'s three agents, at most two passes, and a third when … on the other four, about 19 of 21 faults are kept, the one red among them, for 46%"

**Location:** `docs/roadmap.md:102`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with row 100, the workflow and the research doc; the same doubt about coverage as Claim 4b applies.
**Legibility-target:** for-orchestrator-synthesis

"(a) and (b) come out the same, since no first pass found a red" matches the research doc: "(b) equals (a) here because no first pass found a red" (`docs/working/research-2026-12-28-text-only-review.md:64`).

**Evidence:** `docs/roadmap.md:102`, the research doc `:50-64`

---

## Claim 4a: "On the four it covers, (d) keeps about 19 of 21 faults and the one red, for 8.9 of 19.4M (46%); (a) keeps 13 and no red, for 20%. Over all five … about 34 of 36 are kept for 15.5M (60%)"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:60-62`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic; does not establish the underlying rows, which passes 1 and 2 checked.
**Legibility-target:** for-orchestrator-synthesis

The sums are those in Claim 2. For (a): 13 faults, and 3.96 of 19.36M = 20.5%. That is 20% if cut and 20 or 21% if rounded, which is immaterial. Both finished pass-2 runs on `feat/merge-entry-open-points` called R1 Incorrect, so one run would also trigger the third pass there. That rubric reads "Fact-check pass 2, r1 18b and r3 24a, both executed".

**Evidence:** the research doc `:31-38`, `:88-94`; `docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md:20`

---

## Claim 4b: "The rule as built covers four of the five … `docs/push-rule-in-workflows` is arguable too"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:58-63`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which replayed branches meet condition 2 as written; does not settle how a judge would read "run a command it quotes".
**Legibility-target:** for-author

- **What holds:** excluding `feat/loop-spend-approval` is right. The path command prints `text-only` for all five merges, and only that branch changes `docs/dev-cycle.md`.
- **What is missing:** the list of arguable branches omits `feat/merge-entry-open-points`, the branch with the only red among the four.
  - Condition 2 sends "a test that does more than pin the changed text or run a command it quotes" to the full review, and "a doubt about either means the full review" (`skills/code-review/SKILL.md:164`, `:180-181`).
  - That branch's new test also runs `bash "$REPO_ROOT/scripts/dev-cycle.sh" --check-answer Q-120` on specimen entries (a541fadf, `test/scripts/build-loop-orchestrator.bats`). The new paragraph does not quote that command, though the skill does elsewhere.
- **Not fixed:** pass 2's merged report raised this under its Claim 2 ("that second branch is arguable too"). The fix recorded only the other branch.
- **Precise version:** name both branches as arguable, and say that the "one red" rests on the second. Row 100, the roadmap and the workflow repeat the figure without this caveat.

**Evidence:** `skills/code-review/SKILL.md:164`, `:179-186`; `git diff a541fadf^1...a541fadf^2 -- test`

---

## Claim 5: "Its only case is the branch the rule now excludes; on the other four it changes nothing"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:71-78`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count trigger on the replayed branches; says nothing about future ones.
**Legibility-target:** for-orchestrator-synthesis

Of the four, three raised 1, 2 and 0 faults in pass 2, all below three. The fourth already gets its third pass from its red. "The other … was in the original text" also holds: the git command lacks `--sparse` in the branch's first commit, cbab1902 (paraphrased — no quote available because the evidence is an absent flag, found by grep).

**Evidence:** the research doc `:31-38`, `:64-66`; commits cbab1902, 95abf87e

---

## Claim 6: "decided by path, with a command that prints `full` for anything it does not know, and then by reading the changed tests"

**Location:** `docs/working/research-2026-12-28-text-only-review.md:109-110`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the description of the two conditions; the command half is Claim 7.
**Legibility-target:** for-author

The second half describes the first draft. Condition 2 now reads the whole diff: "Reading the diff finds none of these". Its list includes "a `.md` file that a script reads for settings or rules", "frontmatter that grants tools or runs hooks" and "a changed command block that decides a gate or a merge" (`skills/code-review/SKILL.md:179-186`). Precise version: "and then by reading the diff". This is a record, so nothing an agent follows is wrong.

**Evidence:** `skills/code-review/SKILL.md:179-186`

---

## Claim 7: "Every changed file is a plain `.md` file outside a test or fixture folder (the names in the command), or a test file that still exists, with at least one of the former. No symlink or submodule counts as either. This prints `text-only`"

**Location:** `skills/code-review/SKILL.md:166-177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shipped block under mawk 1.3.4 and this git; does not establish gawk or BSD awk, `--pr` scopes, or that a file named like a test is one (condition 2 covers that).
**Legibility-target:** for-orchestrator-synthesis

X1 results:
- **`text-only`:** an edited, deleted or renamed `.md`; names with spaces and UTF-8; an executable `.bats` beside a `.md`.
- **`full`:**
  - renames `.sh` to `.md` and back; a deleted test
  - an already-executable `.md`, or one made executable
  - a `.md` or test turned into a symlink; submodules named `.md` or `.bats`, also with `diff.ignoreSubmodules=all`
  - names with a tab, newline or quote; `.MD`; `docs/tests/a.md`; an empty diff
  - a subdirectory with `diff.relative` set
- **Hostile configuration:** `color.diff=always`, `diff.external`, `diff.noprefix` and `diff.renames=copies` change nothing.
- **Git failing:** no `main`: empty stdout, exit 128. Outside a repo: empty stdout.
- **Other scopes:** `--cached` and `main...HEAD -- docs/` in place of the range both work, as "put its own range or file list in the command" says.

**Evidence:** `skills/code-review/SKILL.md:170-177`, `probe.out`

---

## Claim 8: "a `.md` file that a script reads for settings or rules (in claude-workflows, `docs/dev-cycle.md` and `docs/constraints.md`; a build loop's own brief does not count)"

**Location:** `skills/code-review/SKILL.md:182-184`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the two named files and the brief exception; does not establish that the list is complete. Scripts also read `docs/failure-patterns.md` and `docs/roadmap.md`, as data rather than settings.
**Legibility-target:** for-orchestrator-synthesis

The policy setting is parsed by `=~ ^Build-loop\ policy:\ (self-merge|review)$` (`scripts/build-loop.sh:1235`; excerpt ends there, inside its if-chain). `docs/constraints.md` is quoted into the loop prompt and read by the same script (paraphrased — no quote available because it is read at about ten places).

**Evidence:** `scripts/build-loop.sh:1233-1240`, `scripts/lib/dev-cycle-read.sh`

---

## Claim 9: "`--loop-pass` skips the Fact-Check Gate's pause and does nothing else: the pass reviews the full branch, never short-circuits, and runs Stage 2.5. With or without the flag, a pass that finds a `Loop closed at` line starts a new loop, as Step 1 says"

**Location:** `skills/code-review/SKILL.md:200-203`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement across the skill, the rubric reference and the workflow; does not establish that Step 1's range paragraph or the short-circuit section, read alone, mention the exception.
**Legibility-target:** for-orchestrator-synthesis

- **Step 6:** "On a text-only scope it only skips that pause" (`:321`).
- **Stage 2.5:** "On a `--loop-pass` (but not on a text-only scope), skip it too" (`:1123`).
- **Stage 1:** "but one on a text-only scope, which is k=1 too" (`:528`).
- **New loop:** Step 1 says how a new loop starts, for `--loop-pass` runs. This bullet extends it to runs without the flag, and `rubric.md` now says "a later pass of a loop".

**Evidence:** `skills/code-review/SKILL.md:132-151`, `:321`, `:528-531`, `:768-770`, `:1123`

---

## Claim 10: "Stage 2 runs the security and API-consistency critics, both always … `performance-reviewer` is listed under Skipped Core Critics … Step 5 selects no critic, `architecture-review` included. `--include` still adds one"; "`--all-critics` turns this section off"

**Location:** `skills/code-review/SKILL.md:194-197`, `:204`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with Steps 4 to 7 and the rubric template; dispatch itself is Claim 20.
**Legibility-target:** for-orchestrator-synthesis

- **Steps 4 and 6:** "(not on a text-only scope)" (`:269`), and `--all-critics` "also turns off the smaller review" (`:307-308`).
- **Rubric section:** it allows critics "left out on a text-only scope" (`rubric.md:176`). The worked example carries the same words.

**Evidence:** `skills/code-review/SKILL.md:269`, `:302-321`, `:330`, `skills/code-review/references/rubric.md:173-178`, `test/skills/code-review/rubric-current-format.md:82-86`

---

## Claim 11: "An instruction that an agent follows (a skill, a workflow, a prompt) is behavior, not a doc: a high-confidence Incorrect about what it has the agent do, or about a command it quotes, is 🔴"

**Location:** `skills/code-review/references/rubric.md`, "Fact-check red is scoped by subject"
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with the mapping table, the short-circuit's definition of red and the skill's pointer; does not establish its effect on other reviews. The sentence is not limited to text-only scopes.
**Legibility-target:** for-orchestrator-synthesis

- **Table:** 🔴 is "Incorrect (high confidence), **behavioral**" and 🟡 is "Incorrect (high) on a comment/doc only" (`rubric.md:397-398`). The sentence only assigns instructions to the first.
- **Short-circuit:** it uses the same split: "Incorrect on **behavioral/contract** code is a red" (`SKILL.md:783`).
- **Skill:** it points here and restates no tier (`SKILL.md:198-199`). The anchor and the quoted phrase both exist.

**Evidence:** `skills/code-review/references/rubric.md:395-399`, `:429-441`, `skills/code-review/SKILL.md:198-199`, `:782-785`

---

## Claim 12: "1 on a `--loop-pass` or a text-only scope, 3 on any other run"; "two passes read `Fact-check runs: 1, 1`"; "`**Scope:**` … `text-only at <sha>`"; "a later pass of a loop that finds it starts a new loop"

**Location:** `skills/code-review/references/rubric.md:27`, `:35-37`, `:77`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with Stage 1, the line's grammar and the format-contract tests; does not establish that any gate reads the Scope text (none does).
**Legibility-target:** for-orchestrator-synthesis

`1, 1` fits the stated grammar. The worked example has no text-only part on its Scope line. That is consistent, because the template marks the part optional: `[branch/range][, text-only at <sha>]`. The format-contract suite passes (X2).

**Evidence:** `skills/code-review/references/rubric.md:32-50`, `:77`, `test/skills/code-review/rubric-current-format.md:6`, `bats.out`

---

## Claim 13: "WHAT being the gate's `rubric` lines in plain words and nothing else", with the new "then ", a text-only review" when that rubric's `**Scope:**` line says `text-only at` (read that from the rubric itself; the gate prints no such line)"

**Location:** `skills/dev-cycle/SKILL.md:1034-1045`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paragraph's consistency with itself; does not establish what the cycle will write.
**Legibility-target:** for-author

The new clause is right that the gate prints no such line. But the paragraph's opening still says the text is the gate's lines "and nothing else", and this addition comes from the rubric. The clause states its own exception, so an agent following it does the right thing. The general sentence is what became imprecise. Precise version: "and nothing else but the text-only note below".

**Evidence:** `skills/dev-cycle/SKILL.md:1033-1057`

---

## Claim 14: the two test titles: "its command prints text-only for .md files and tests alone, full for anything else, and nothing when git fails"; "one fact-check run, security and API consistency always, no performance critic, and the loop's pass count in the workflow"

**Location:** `test/skills/code-review-factcheck-replication.bats:239`, `:310`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both tests pass and fail on most breaks of the rule; does not establish every clause (survivors below).
**Legibility-target:** for-orchestrator-synthesis

- **Caught, 20 of 32 mutations (X4):**
  - Command: dropping `--no-renames` or `--no-relative`; loosening each mode check; an unanchored `.md`; dropping the fixture names; `&&` changed to `;`; counting `_test.sh`; dropping the need for one `.md`.
  - Rules: one run changed to three; the critics' "both always"; "never short-circuits"; `--all-critics`; the third-pass count; the cap; the 🔴 rule; pr-prep 3d; the loop prompt.
- **Survived, 12:**
  - Command: the `tests?` folder name (no case such as `a.md tests/b.md`), `--ignore-submodules=none`, `core.quotePath=false`.
  - Skill: the Stage 2.5 exception, Step 6's `--loop-pass` line, the "(not on a text-only scope)" notes, "names the critics that will run", the brief exception.
  - Elsewhere: "becomes text-only during its loop", "Everything else here holds", the rubric's `1, 1` sentence, dev-cycle's clause (only the tests matching "reviewed" were run; no test names it), pr-prep 3a's exception.
  - The two "Elsewhere" and "Skill" groups are read from `mut.out`, where every survivor is listed by name.

**Evidence:** `mut.out`, `bats.out`, `bats2.out`

---

## Claim 15: "fewer passes, none with `--loop-pass`, one fact-check run each"; "item 1 and the short-circuit paragraph below the list do not apply"; "hard cap: 3 iterations; usually 2 on a text-only branch"

**Location:** `workflows/pr-prep.md:159`, `:235`, `:255`; `guides/pr-prep-quick-ref.md:23`, `:53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the workflow section; does not cover `--no-gate`, which these files leave to the linked section.
**Legibility-target:** for-orchestrator-synthesis

Item 1 is the "Diff only the fixes" item with `--loop-pass --range`, and the short-circuit paragraph does follow the list (`workflows/pr-prep.md:237`, `:243`). "Usually 2" matches "two passes, or three once a third is due". Every link target exists.

**Evidence:** `workflows/pr-prep.md:235-255`, `workflows/review-fix-loop.md:77-87`

---

## Claim 16: the last-pass rules: "The last pass is the second. It is the third only when …"; "The first pass is the last when it raised no Must Fix finding and its fixes, if any, touch only the branch's own records"

**Location:** `workflows/review-fix-loop.md:81-83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each path through exits 1 to 3; does not establish that "only when" is literally complete, since bullets 4 and 5 add two further ways to a third pass.
**Legibility-target:** for-orchestrator-synthesis

Walk-through (paraphrased — no quote available because each row combines several bullets):

| Pass | Raised | Result |
|---|---|---|
| 1 | nothing | last; exit 1 |
| 1 | ambers in records only, fixed | last; exit 3 |
| 1 | an amber shipped unfixed with a note | last; exit 2 |
| 1 | a red, or a fix to delivered text | second pass follows |
| 2 | one or two ambers, fixed | last; exit 3 |
| 2 | a red raised or left open, or three or more in the text | third pass, then exits 1 to 3 or the cap decision |

This agrees with "is followed by another pass, unless it was the last" (`:63`).

**Evidence:** `workflows/review-fix-loop.md:61-75`, `:77-87`

---

## Claim 17: "judge both conditions … again on the tip … the next pass and the rest of the loop run under the full rules, with the same counter. After a third pass that takes a cap decision first"; "The cap is two passes, or three once a third is due … count to that number"

**Location:** `workflows/review-fix-loop.md:84-87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hard cap, the header, the cap gate and the send-back block; does not establish the case of a clean pass that already wrote `Loop closed at` before the re-check failed.
**Legibility-target:** for-orchestrator-synthesis

- **Fails after pass 2:** the full rules' cap is three, so a third, confirming pass (k=3) is allowed.
- **Fails after pass 3:** the cap is used up, which matches "iteration 4 cannot begin until an explicit … decision" (`:26`).
- **Send-back at the cap:** the block tests commits and `Loop closed at`, never a pass number, so it works for a cap of two.
- **Send-back below the cap:** "a loop that ended sooner has not used it up", so the pass is an ordinary counted one.
- **Branch that becomes text-only mid-loop:** it gets its confirming pass "within the three".

**Evidence:** `workflows/review-fix-loop.md:24-47`, `:49-57`, `:107-127`

---

## Claim 18: the "Why" paragraph: "one pass found 20 of the 36 … neither of the two red ones … about 19 of 21 faults and the one red, for 46% … the count of three rests on the fifth branch alone"

**Location:** `workflows/review-fix-loop.md:89`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the research doc; carries Claim 4b's unstated caveat.
**Legibility-target:** for-orchestrator-synthesis

"One of the five changed a settings file" is `docs/dev-cycle.md` in ecd983c8. The other statements match the research doc's tables and its Limits section: "No branch had a clean first pass".

**Evidence:** the research doc `:31-38`, `:58-78`, `:98-103`

---

## Claim 19: commit bodies ee89fd60 and a34ad03a

**Location:** commits ee89fd60, a34ad03a
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the bullets and row lists; earlier commits' superseded figures (33 of 36, 49%) were true of candidate (d) and are not re-judged.
**Legibility-target:** for-orchestrator-synthesis

Each bullet has its change in `git diff ea65edaf..HEAD` (paraphrased — no quote available because the evidence is one hunk per bullet over nine files). "The scope command checks modes on test files too" is confirmed by execution in Claim 7. "Rubric rows A9, A13 to A20 and C8 to C17" matches the rubric; C15 there reads "Acknowledged", not "Fixed".

**Evidence:** `git show ee89fd60 a34ad03a`, `docs/reviews/code-review-rubric-2026-12-28-_feat..text-only-review.md`

---

## Submitted Claims

## Claim 20: "The security and API-consistency critics are dispatched on each text-only pass, with no Stage 1.5 skip and no short-circuit"

**Submitted by:** security-reviewer
**Location:** `skills/code-review/SKILL.md`, "Text-only scope", with Steps 4 and 6 and pr-prep 3d
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the instructions say; does not establish an actual dispatch, runs with `--only` or `--exclude`, or a present user choosing "Skip critics" at the gate when `--no-gate` was not passed.
**Legibility-target:** for-orchestrator-synthesis

- **Skill:** "both always: Stage 1.5 skips neither" (`:194`) and "never short-circuits" (`:201`).
- **Workflow:** passes run "without `--loop-pass`, and with `--no-gate`" (`workflows/review-fix-loop.md:81`), so neither the gate nor the short-circuit applies in the loop.
- **Stage 1.5's own text:** it does not name the exception; the section above it does.

**Evidence:** `skills/code-review/SKILL.md:194-201`, `:751-770`, `:853-912`, `workflows/pr-prep.md:235`

---

## Claim 21: "For .md files beside requirements.txt, amd or no main branch, the scope command does not print text-only"

**Submitted by:** the brief (critic not named)
**Location:** `skills/code-review/SKILL.md:170-177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these three cases; other names are in Claim 7.
**Legibility-target:** for-orchestrator-synthesis

X1: a `.md` beside `requirements.txt` prints `full`; a `.md` beside `amd` prints `full`; with no `main` branch stdout is empty and the exit code is 128.

**Evidence:** `probe.out`

---

## Claim 22: "The loop prompt sends the loop to the installed workflow copy for the text-only rule"

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:2485`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the prompt printed by `--start` and `--prompt` in the test fixture; does not establish a real dispatch, or an image that lacks the new section (there the rule does not apply yet).
**Legibility-target:** for-orchestrator-synthesis

The prompt says: `follow "Text-only branches" in ~/.claude/workflows/review-fix-loop.md instead: no --loop-pass, one fact-check run a pass, fewer passes`. An earlier line tells the loop never to use its worktree's workflow copy (`:2483`). The dispatch test passes for both modes (X3) and fails when the sentence is changed (X4).

**Evidence:** `scripts/build-loop.sh:2483-2485`, `bats2.out`, `mut.out`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 4b** (`docs/working/research-2026-12-28-text-only-review.md:63`): add `feat/merge-entry-open-points` to the arguable branches. Its test also runs `--check-answer` on specimen entries, and it holds the only red among the four.
- **Claim 6** (`docs/working/research-2026-12-28-text-only-review.md:110`): "reading the changed tests" should be "reading the diff".
- **Claim 13** (`skills/dev-cycle/SKILL.md:1035`): "and nothing else" now has an exception; add "but the text-only note below".

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a report structured per the code-fact-check skill, returned in full in your final message.
- Answered: yes. All seven listed areas and the three submitted claims have verdicts. No instruction an agent follows was found wrong.
- Out of scope: recounting the 36 rows, their passes and the cost table (verified by passes 1 and 2); awk versions other than mawk; a real build-loop dispatch.
- Escalate:
  - **Fixes:** all three Mostly accurate items are one-clause wording fixes that no later pass will read, so keep them that small.
  - **Test gaps:** Claim 14's survivors. The cheapest to close is a `full|a.md tests/b.md` case.
  - **Wider effect:** the new 🔴 sentence in `rubric.md` applies to every review, not only text-only ones, and row 100 does not say so.
- Decisions I made: I read "a command it quotes" in condition 2 as one the changed text quotes, which is what makes Claim 4b's second branch arguable.
