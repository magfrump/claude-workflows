# Code Fact-Check Report

**Commit:** c8e396a6
**Repository:** /workspace/.worktrees/wt-2026-12-23-review-loop-exit-texts (claude-workflows), branch `fix/review-loop-exit-texts`
**Scope:** `git diff main...HEAD` (full branch, `docs/reviews/` used as evidence only) and the three non-merge commit messages
**Checked:** 2026-12-23 (executions 2026-12-24 UTC)
**Total claims checked:** 20
**Summary:** 18 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Paths are relative to the worktree. `$S` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-loop-exit-texts/p3/fc1`. Executions ran in `$S/copy`, a clone at c8e396a6; "old wording" means the file's blob at the merge base 2dc7859d. No claim matches an entry in `docs/reviews/hallucination-patterns.md`. I read the earlier passes' reports only after reaching my verdicts.

---

## Claim 1: "- **Goal** … **Problem framing**: The exit rule changed at cde93201 and texts that say "merge" or "clean" were left behind", and the "What exists" table

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:3-14`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers cde93201 changing the exit rule and the old and new wording in all three table rows; does not establish that no other text keeps the old rule (claim 7).
**Legibility-target:** for-orchestrator-synthesis

`git diff cde93201^1 cde93201` removes "No Must Fix items remain and every Must Address item is resolved or acknowledged" and adds "The pass raised no new Must Fix or Must Address finding". The branch diff removes "once the review-fix loop is clean" and "An item that converges merges to the target". Row 1 shortens rule 5, whose full text says "open without a qualifying author note" (`skills/code-review/references/chat-synthesis.md:159`).

**Evidence:** `workflows/review-fix-loop.md:61-73`, `scripts/build-loop.sh:2488`, `workflows/parallel-worktrees.md:59`, `skills/code-review/references/chat-synthesis.md:159-167`

---

## Claim 2: "The five next-action values, the rules that pick them and the worked examples do not change… the tests in `test/skills/code-review-assurance-contract.bats` hold only rules 4 and 5 and rule 1's skip-note case." / "No code path in `scripts/build-loop.sh` changes" / "The exit conditions are stated only in `workflows/review-fix-loop.md`"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:18-20`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the diff, that test file's ladder tests, and the current exit rule's single statement within the four searched directories; does not establish that any test pins rules 2 and 3 or the worked examples, and `global-instructions/CLAUDE.md` still states the old rule (claim 10).
**Legibility-target:** for-orchestrator-synthesis

The chat-synthesis diff is five added lines and no removals. The `build-loop.sh` diff is one line replaced inside the `cat <<PROMPT` heredoc. The test file's only two ladder tests are "rules 4 and 5 both count ambers open without a qualifying note" (`:203`) and "an architecture-review skip note satisfies rule 1(a)" (`:221`).

**Evidence:** `test/skills/code-review-assurance-contract.bats:199-224`, `scripts/build-loop.sh:2481-2494`

---

## Claim 3: "Rule 2 of the same ladder already hands later loop passes to the loop's size re-check, by name. cde93201 replaced restated exits with links to the exit conditions. The three edits here do the same."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rule 2's text and cde93201's edits to pr-prep and the guides; "link" is loose for the prompt, which names the workflow by path.
**Legibility-target:** for-orchestrator-synthesis

Rule 2: "growth during review falls under the loop's size re-check (`workflows/review-fix-loop.md` § Size re-check)" (`chat-synthesis.md:144-146`). cde93201 changed pr-prep 3e to "Exit when one of the [exit conditions](…) holds."

**Evidence:** `skills/code-review/references/chat-synthesis.md:140-149`, `workflows/pr-prep.md` step 3e

---

## Claim 4: Gotchas: FP-085 and FP-093 are "the two that bear on this work, of those that `instruction-drift|review-fix-loop|exit.rule|contradict` returns"; the skip reason

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:28-31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both entries being returned by the pattern and their glosses; does not establish the judgment that no other hit bears on the work.
**Legibility-target:** for-orchestrator-synthesis

FP-093: "three-instruction-surfaces-contradict-the-conditional-rule cause:instruction-drift". FP-085: "k3-uniformity-clause-read-as-license-for-lean-briefs". The two lines the gate requires, `Failure-pattern grep:` and `Failure-pattern skip:`, are both present.

**Evidence:** `docs/failure-patterns.md:228`, `docs/failure-patterns.md:236`

---

## Claim 5: Plan and choices: the sentence sits "directly under rule 5… where the note both rules share already is"; "The prompt names the workflow file by its repo path, as its review line names the rubric file."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:35-42`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers placement and naming style; does not judge the choice.
**Legibility-target:** for-orchestrator-synthesis

The new paragraph is at `chat-synthesis.md:164-167`, between rule 5 and "**Qualifying author note.** An amber counts as resolved for rules 4 and 5". The prompt's review line names "(skills/code-review/references/rubric.md)" the same way.

**Evidence:** `skills/code-review/references/chat-synthesis.md:159-176`, `scripts/build-loop.sh` `loop_prompt`

---

## Claim 6: "Read and left as they are" (five entries)

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:48-54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each quote, its place and its description; "read as naming the test gate" is marked as a reading, and it is not established by pr-prep step 1a.
**Legibility-target:** for-orchestrator-synthesis

All quotes are present: "merges once green" (pr-prep step 1a), "the one you run to *confirm* the branch is clean" (step 3d), "as soon as it passes" (`workflows/parallel-worktrees.md:2`), and in SKILL.md "declare the branch clean" (`:128`), "terminal clean check" (`:247`) and "final, otherwise-clean pass" (`:732`). The rubric's status-line rule says "shipping on it is review-fix-loop's exit 2" (`rubric.md:646`). In `guides/`, `completion-signals.md:76`, `pr-review-doc-inclusion.md:35` and `pr-prep-quick-ref.md:51` all link to the exit conditions.

**Evidence:** `workflows/pr-prep.md` steps 1a and 3d, `skills/code-review/SKILL.md:128`, `:247`, `:732`, `skills/code-review/references/rubric.md:194`, `:646`

---

## Claim 7: "The search" finds no other text in the four directories that gives a loop the old rule

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:46`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the outcome, by my own whitespace-collapsed search of tracked files in `skills/`, `workflows/`, `guides/` and `scripts/` (no `output/`, no JSON); does not establish exactly which commands the author ran, or directories outside the four.
**Legibility-target:** for-orchestrator-synthesis

I searched for loop/review/pass/unit near clean, green or done; until/once/when near clean, green, converged, approved or resolved; "converge"; exit, end or close the loop; red or amber near resolved, fixed or open; and "next action: merge". No hit tells a loop to stop on the old rule beyond what the doc lists. SKILL.md `:731` ("Ambers gate merge only on the final pass") already links to the exit conditions. SKILL.md `:129-130` and `rubric.md:26-27` (when `Loop closed at` is written) are handled in "For the dev cycle" item 2 (paraphrased — no quote available because the claim covers absence of matches).

**Evidence:** `skills/code-review/SKILL.md:129-130`, `:457`, `:731`, `skills/code-review/references/rubric.md:26-27`, `$S/files.txt` (file list searched)

---

## Claim 8a: "`scripts/confine-tests.sh --probe` exits 3; its first line is …"; "`scripts/hermeticity-lint --root .`: exit 0"; "Each new pin fails with its own old wording put back."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:58-60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe, the lint and the three old-wording mutations at c8e396a6 in this sandbox; does not establish behaviour under confinement.
**Legibility-target:** for-orchestrator-synthesis

- Probe: `scripts/confine-tests.sh --probe`, cwd the worktree, exit 3, 2026-12-24T06:11:05Z. The first line matches the quote.
- Lint: `scripts/hermeticity-lint --root .`, cwd `$S/copy`, exit 0, just after 06:08:10Z.
- Mutations: see claims 16 and 17.

**Evidence:** `$S/logs/probe.txt`, `$S/logs/lint.txt`, `$S/logs/mut2.txt`

---

## Claim 8b: "`scripts/run-tests.sh` on `review-fix-discipline`, `build-loop-dispatch`, `code-review-assurance-contract`, `code-review-format` and `code-fact-check-format`: 73 ok, exit 0."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:59`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count, the exit code and which suites ran; does not establish whether `code-review-format.bats` would pass if its reports existed.
**Legibility-target:** for-author

The count and exit code are right, but only four of the five named suites ran. The runner gated out `code-review-format`, in my run and in the author's own log:

```
=== NOT RUN: 1 report-dependent suite(s) — no generated reports for their skill ===
  skills/code-review-format.bats [code-review]
```

The 73 is 11 + 16 + 21 + 25 from the other four (`bats --count`); the 17 `code-review-format` tests contributed none. Precise version: "73 ok, exit 0 on four suites; `code-review-format` was NOT RUN (no generated reports for code-review)". This is a statement in the loop's own records, and no changed text loses its pin because of it.

Command: `scripts/run-tests.sh test/skills/review-fix-discipline.bats test/scripts/build-loop-dispatch.bats test/skills/code-review-assurance-contract.bats test/skills/code-review-format.bats test/skills/code-fact-check-format.bats --jobs 4`, cwd `$S/copy`, exit 0, 2026-12-24T06:08:10Z.

**Evidence:** `$S/logs/base.txt`, `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-loop-exit-texts/p2/tests.txt`

---

## Claim 9: "pr-prep's fallback pre-mortem (step 1c) does not fire: its check looks for any `docs/working/pre-mortem-*.md`, and two from other work exist… most of the diff is review records"; `/self-eval` not run, "two sentences changed"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:61-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers why the trigger stays silent and the diff's make-up; does not judge whether skipping the pre-mortem or self-eval is right.
**Legibility-target:** for-orchestrator-synthesis

The check is `find docs/working -maxdepth 1 -name 'pre-mortem-*.md'` and fires only when that is empty. Two tracked files match. Without them, the diff size (2,147 lines, over the 500 limit) would fire it, so the artifact match is the only reason it is silent. The doc gives that reason. `docs/reviews/` holds 2,041 of the 2,145 insertions.

**Evidence:** `workflows/pr-prep.md` step 1c, `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md`, `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`

---

## Claim 10: Dev cycle item 1: "`global-instructions/CLAUDE.md` still gives the old rule in three places."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:66`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three quotes and their places; does not establish that the suggested wording fits each sentence unchanged.
**Legibility-target:** for-orchestrator-synthesis

Row 9: "re-review until clean" (`:29`). Batch fan-out step 4: "merges as soon as it is clean" (`:58`). "How workflows compose", first bullet: "merges when clean" (`:119`). The file is outside the brief's four directories.

**Evidence:** `global-instructions/CLAUDE.md:29`, `:58`, `:119`

---

## Claim 11: Dev cycle item 2: "`Loop closed at` is tied to a clean confirming pass, and "clean" is not defined for exits 2 and 3…", its examples and its two consequences

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the texts, the three named rubrics and both consequences; does not establish how a loop in practice reads "clean".
**Legibility-target:** for-orchestrator-synthesis

- SKILL.md Step 1: "when it is clean, it adds `Loop closed at <reviewed HEAD sha>`" (`:129-130`); `rubric.md:26-27` says the same. No text in the four directories tells an exit 2 or 3 loop to write the line.
- Six rubrics have both the line and a CONDITIONAL PASS status, all added 2026-12-02 to 2026-12-22, before cde93201. The three named ones are among them, so "several" holds.
- Consequence 1: without the line, a loop pass takes `<sha>..HEAD` from the `Commit:` stamp (`SKILL.md:119-121`), which after exit 3 is the unread fixes.
- Consequence 2: with no such line `REVIEWED` is empty, and `case $REVIEWED in ''|*[!0-9a-f]*) exit 1` refuses. The text agrees: "a missing `Loop closed at` line's included".

**Evidence:** `skills/code-review/SKILL.md:111-133`, `skills/code-review/references/rubric.md:22-31`, `workflows/review-fix-loop.md:32-47`, `docs/reviews/code-review-rubric-2026-12-22-fix-refused-range-line-conflict.md:1-7`, `docs/reviews/code-review-rubric-2026-12-06-removal-stale-comments.md:1-7`, `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md:1-6`

---

## Claim 12: Dev cycle item 3: "The ready marker's line names the exit conditions, not the cap gate…"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the pr-prep checklist line, when the gate is met, and the closed status of `Split` and waived rows; does not establish how a loop would actually read the line (the doc says "could").
**Legibility-target:** for-orchestrator-synthesis

pr-prep: "The loop ended on one of the [exit conditions](…), or on the cap gate's written decision (`escalate`: only once the owner has answered)". The gate applies "When iteration 3 ends without an exit condition met". In the rubric's status words `Split` means "moved to another unit" and closes a 🔴. Exit 2 covers a row this pass raised that "was closed without a fix". If only rows from earlier passes were split, exit 1 or 3 can hold instead, which "normally" allows for. `parallel-worktrees.md:59` leaves the gate out too, as the doc says.

**Evidence:** `workflows/pr-prep.md` step 3 completion criteria, `workflows/review-fix-loop.md:61-73` and "Iteration 4", `skills/code-review/references/rubric.md` "Status words"

---

## Claim 13: Dev cycle item 4: "`skills/dev-cycle/SKILL.md` needs no change for this rule. Its uses of "clean" are about worktrees and the rubric reader's `clean` line."

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:69`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every standalone "clean" in that file; does not cover "cleanup" or `skills/dev-cycle/` reference files.
**Legibility-target:** for-orchestrator-synthesis

The uses are `:428` ("the land left it clean"), `:687`, `:923` and `:963` (the reader's `clean` line), `:910` ("a clean checkout of main's commit"), `:1307-1308` ("clean tracked file", a checkout's state) and `:1421` ("leaves WT clean").

**Evidence:** `skills/dev-cycle/SKILL.md:428`, `:687`, `:910`, `:923`, `:963`, `:1307-1308`, `:1421`

---

## Claim 14: ""handoff: ready", once the review-fix loop has ended on one of the exit conditions in workflows/review-fix-loop.md and your final change sets your brief's Status line from open to done"

**Location:** `scripts/build-loop.sh:2488`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers agreement with exits 1 to 3, Cap-exempt send-backs, `abandon`, unanswered `escalate` and the rest of the prompt; does not establish that a loop closing on the cap gate's `split` will read the line as satisfied, since the line does not name the gate.
**Legibility-target:** for-orchestrator-synthesis

- Exits 1 to 3 each say to proceed to Phase 2, so ready is right for all three.
- Cap-exempt send-back: the loop had already ended, and it "proceeds to Phase 2 of pr-prep", so "has ended" stays true.
- `escalate`: "in a build loop end with a `handoff: blocked` marker carrying it", which matches the prompt's blocked bullet. `abandon` satisfies no exit, so it gives no ready.
- `split`: the split rows are closed, so an exit condition then holds unless another finding is still open. The omission of the gate is recorded (claim 12, rubric row A1).
- No conflict with the prompt's other lines, including "re-run pr-prep's review-fix loop" after a default-branch merge.

**Evidence:** `workflows/review-fix-loop.md:28-73` and "Iteration 4", `scripts/build-loop.sh:2466-2494`

---

## Claim 15: "**Inside a review-fix loop.** The line is still printed as derived, but where rule 4 or 5 gives it, the loop's own [exit conditions] decide what comes next."

**Location:** `skills/code-review/references/chat-synthesis.md:164-167`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with review-fix-loop.md, pr-prep step 3, rules 1 to 5, all twelve worked examples, the required final line and SKILL.md, plus the link; does not establish that the exit conditions are the loop's only stop (the size re-check and early split also apply).
**Legibility-target:** for-orchestrator-synthesis

- Loop: a pass whose ambers were fixed "is followed by another pass, unless it was the last", so rule 5's "merge" can be early. Exit 3 ends the loop without re-review, so rule 4's label can be wrong on the last pass. When no exit holds at iteration 3, the same section sends the loop to the cap gate.
- pr-prep 3e: "Exit when one of the [exit conditions](…) holds."
- Rules 1 to 3 are not handed over. Rule 2's own sentence on later passes ("stops the loop past its limit whatever next action this ladder derives") is untouched and compatible.
- "Still printed as derived" agrees with "The line is required even when the rubric is clean" (`:124`) and SKILL.md's "do not skip the line when the rubric is clean". The worked examples state only the printed line, so all stay true.
- Link: the relative path resolves, and the heading "Exit conditions (iterations 1–3)" gives the anchor `exit-conditions-iterations-13`.

**Evidence:** `skills/code-review/references/chat-synthesis.md:109-191`, `workflows/review-fix-loop.md:61-73`, `workflows/pr-prep.md` step 3e, `skills/code-review/SKILL.md:1410-1413`

---

## Claim 16: Test "the prompt allows the ready marker once the review-fix loop has ended on an exit condition, naming the workflow, on --start and on --prompt"

**Location:** `test/scripts/build-loop-dispatch.bats:104`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ready line's wording up to "your final change sets" on both commands, and failure on the old wording; the old-wording run stopped at `--start`, so failure on `--prompt` alone was not exercised.
**Legibility-target:** for-orchestrator-synthesis

It passes at HEAD. With the old `scripts/build-loop.sh` restored it is the only one of the file's 16 tests that fails, printing `got: - "handoff: ready", once the review-fix loop is clean and…`. Command: `bats test/scripts/build-loop-dispatch.bats`, cwd `$S/copy`, exit 1 as expected, run between 2026-12-24T06:10:08Z and 06:10:49Z.

**Evidence:** `test/scripts/build-loop-dispatch.bats:104-113`, `$S/logs/mut2.txt`, `$S/logs/base.txt`

---

## Claim 17: Test "the chat synthesis and the batch workflow leave a loop's end to its exit conditions", its comment ("The paragraph directly under next-action rule 5, the rule that prints "merge"") and its two messages

**Location:** `test/skills/review-fix-discipline.bats:132-142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both pins, each against its own old wording, and the paragraph's position; does not establish that the test checks link targets (it matches text only).
**Legibility-target:** for-orchestrator-synthesis

It passes at HEAD. With the old `chat-synthesis.md` it fails with "the next-action ladder does not leave a loop's next step to its exit conditions". With the old `parallel-worktrees.md` it fails with "step 4.2 does not merge an item once its loop has ended". Each time it is the only one of 11 tests to fail. Moving the paragraph below the author-note paragraph also fails it, so "directly under" is really pinned. Command: `bats test/skills/review-fix-discipline.bats`, cwd `$S/copy`, exit 1 as expected, 2026-12-24T06:10:08Z onward; the position probe is in `mut.txt`, 06:09:53Z.

**Evidence:** `test/skills/review-fix-discipline.bats:132-142`, `$S/logs/mut2.txt`, `$S/logs/mut.txt` (use only its last case: its three "old (main)" cases ran on empty files, because the clone has no `main` ref, and `mut2.txt` replaces them)

---

## Claim 18: "An item whose loop has ended ([exit conditions](review-fix-loop.md#exit-conditions-iterations-13)) merges to the target without waiting for the others."

**Location:** `workflows/parallel-worktrees.md:59`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 4's intro and items 1, 3, 4 and 5, and the link; the sentence does not name the cap gate, and the item still passes item 3's gate before merging.
**Legibility-target:** for-orchestrator-synthesis

The intro says each item "merges as soon as its loop has ended" (`:56`), after "review-fix loop, iteration cap and all". Item 3 adds the final test gate. The link is a sibling file and the anchor resolves (claim 15).

**Evidence:** `workflows/parallel-worktrees.md:52-64`, `workflows/review-fix-loop.md:61`

---

## Claim 19: Commit bab4242c: "Each now points to the exit conditions."

**Location:** commit bab4242c, message body
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against that commit's own tree; its other statements (the three old words, the global instructions being listed, under 400 lines) hold.
**Legibility-target:** for-author

At bab4242c two of the three texts pointed there. The batch workflow's line read "An item whose loop has ended merges to the target without waiting for the others", with no link or name. 64a7c304 added the link, so the sentence is true at HEAD. The rubric already records this as C5, and the branch may only add commits, so there is nothing to fix.

**Evidence:** `git show bab4242c -- workflows/parallel-worktrees.md`, `git show 64a7c304 -- workflows/parallel-worktrees.md`

---

## Claim 20: Commits 64a7c304 and c920ba33: fixes, deferrals, the A4 correction, and sizes ("under 60 code lines"; "31 code lines against main; this commit adds none")

**Location:** commits 64a7c304 and c920ba33, message bodies
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the messages against the diffs, the rubric and pr-prep step 1a's count; does not re-establish that passes 1 and 2 ran as described.
**Legibility-target:** for-orchestrator-synthesis

- Step 1a's count gives 30 at bab4242c and 31 at 64a7c304, c920ba33 and HEAD.
- 64a7c304 makes the loop note its own paragraph, says the line is still printed, and links the batch workflow. The override log has rows for A1 and C4, and c920ba33 adds C7's.
- c920ba33 replaces "One rubric from before the rule change" with "Several rubrics", which matches the six I counted, and adds the "Tests and checks" section.

**Evidence:** `git show 64a7c304`, `git show c920ba33`, `docs/reviews/override-log.md:1230-1232`, `docs/reviews/code-review-rubric-2026-12-23-review-loop-exit-texts.md`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 8b** (`docs/working/research-2026-12-23-review-loop-exit-texts.md:59`): `code-review-format` is listed among the suites behind "73 ok", but the runner reported it NOT RUN; the 73 come from the other four. Say so.
- **Claim 19** (commit bab4242c): "Each now points to the exit conditions" was true of two of three texts at that commit; true at HEAD, already rubric row C5, and no commit can edit it.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion restated:** a code-fact-check report on the full branch diff at c8e396a6, with the `**Commit:** c8e396a6` header, covering the brief's six claim groups.
- **Answered:** yes. All six groups have verdicts, and the pins, suites, probe and lint were executed. No changed instruction text is wrong; both findings are in the loop's own records.
- **Out of scope:** the wisdom of the exit rule, the deferral of A1, C4 and C7, and the accuracy of `docs/reviews/` files.
- **Escalate:** nothing blocking. The prompt's silence on the cap gate's `split` (claim 14) is a known, recorded residue. The worktree is unchanged, and no process of mine is still running.
