# Code Fact-Check Report

**Commit:** c8e396a6
**Repository:** /workspace/.worktrees/wt-2026-12-23-review-loop-exit-texts (claude-workflows)
**Scope:** `git diff main...HEAD` on fix/review-loop-exit-texts (full branch; docs/reviews/ used as evidence only)
**Checked:** 2026-12-23
**Total claims checked:** 21
**Summary:** 17 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

I read `docs/reviews/hallucination-patterns.md`; no claim matches a logged pattern. I had my own verdicts before I opened this loop's rubric. I did not open the earlier fact-check reports.

Executed claims ran in clones at c8e396a6 under `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-loop-exit-texts/p3/fc3` ("FC3" below). The probe is the exception: it ran in the worktree.

---

## Claim 1: "What exists" table: what the three places said, and what they say now

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:10-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old and new wording in all three files; does not establish that the new wording covers every way a loop ends (claims 13 and 17).
**Legibility-target:** for-orchestrator-synthesis

- On main, `scripts/build-loop.sh:2488` has "once the review-fix loop is clean", and `workflows/parallel-worktrees.md:59` has "An item that converges merges".
- Rule 5 is "0 🔴 items AND ≤2 🟡 items open without a qualifying author note" (`skills/code-review/references/chat-synthesis.md:159`). The new paragraph follows it at `:164-167`.

**Evidence:** `scripts/build-loop.sh:2488`, `skills/code-review/references/chat-synthesis.md:159-167`, `workflows/parallel-worktrees.md:59`

---

## Claim 2: Invariants: the five values, their rules and the examples do not change; the named tests "hold only rules 4 and 5 and rule 1's skip-note case"; the exit conditions are stated only in review-fix-loop.md

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:18-20`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the chat-synthesis diff (5 added lines, none removed) and the derivation tests in the named file; does not establish that any test pins rules 2 and 3 or the worked examples.
**Legibility-target:** for-orchestrator-synthesis

- The derivation tests are "rules 4 and 5 both count ambers open without a qualifying note" (`test/skills/code-review-assurance-contract.bats:203`) and "an architecture-review skip note satisfies rule 1(a)" (`:221`).
- The `scripts/build-loop.sh` diff is one line inside the `cat <<PROMPT` heredoc.
- S3 does say "one source of truth per rule or grammar, never restated" (`docs/constraints.md:17`).

**Evidence:** `test/skills/code-review-assurance-contract.bats:199-225`, `scripts/build-loop.sh:2483-2494`, `docs/constraints.md:17`

---

## Claim 3: Prior art and gotchas: rule 2 hands later passes to the size re-check; cde93201 replaced restated exits with links; FP-085 and FP-093 as described

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:24-31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rule 2's text, the cde93201 diff of workflows/ and guides/, and the two log entries; does not establish that no other failure-pattern entry bears on the work.
**Legibility-target:** for-orchestrator-synthesis

- Rule 2: "growth during review falls under the loop's size re-check" (`chat-synthesis.md:145`).
- In cde93201, pr-prep step 3e and two guides swap restated criteria for links (paraphrased — no quote available because the change spans several files' hunks).
- FP-093 is "three-instruction-surfaces-contradict-the-conditional-rule" (`docs/failure-patterns.md:236`). FP-085 is "k3-uniformity-clause-read-as-license-for-lean-briefs" (`:228`).

**Evidence:** `skills/code-review/references/chat-synthesis.md:140-149`, `docs/failure-patterns.md:228`, `docs/failure-patterns.md:236`

---

## Claim 4: "The search": the texts read and left as they are

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:44-54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium (the search is by pattern, so an unusual phrasing could escape both searches)
**Verification mode:** static
**Scope:** Covers every listed quote, its place, and my own search of skills/, workflows/, guides/ and scripts/; does not establish that the author's exact patterns were run as described, or cover text outside those directories.
**Legibility-target:** for-orchestrator-synthesis

- My greps on main and HEAD covered clean, green, converge, approved, "must fix", re-review and exit phrases. They found **no unlisted text that tells a loop to stop on the old rule**.
- All quotes exist: "merges once green" (`workflows/pr-prep.md:96`), "To pass review:" (`rubric.md:194`), "declare the branch clean" (`SKILL.md:128`), "terminal clean check" (`SKILL.md:247`), "final, otherwise-clean pass" (`SKILL.md:732`).
- The status-line rule names "review-fix-loop's exit 2" (`rubric.md:646`).
- Three guides name a loop's end, and all three link to the exit conditions: `completion-signals.md:76`, `pr-prep-quick-ref.md:51`, `pr-review-doc-inclusion.md:35`.
- `SKILL.md:129`, "when it is clean, it adds `Loop closed at`", is not in this list. It is the subject of dev-cycle item 2.

**Evidence:** `workflows/pr-prep.md:96`, `workflows/pr-prep.md:245`, `workflows/parallel-worktrees.md:2`, `skills/code-review/references/rubric.md:194`, `skills/code-review/references/rubric.md:646`, `skills/code-review/SKILL.md:128-130`

---

## Claim 5: "`scripts/confine-tests.sh --probe` exits 3; its first line is …"; hermeticity lint exits 0

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:58-59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both exit codes and the probe's first line in this sandbox; does not establish the probe's result on another host.
**Legibility-target:** for-orchestrator-synthesis

- `scripts/confine-tests.sh --probe`, in the worktree, 2026-12-24T06:07:39Z: exit 3. First line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."
- `scripts/hermeticity-lint --root .`, in FC3/copy, just after 2026-12-24T06:07:53Z: exit 0.

**Evidence:** `FC3/probe.log`, `FC3/lint.log`

---

## Claim 6: "`scripts/run-tests.sh` on `review-fix-discipline`, `build-loop-dispatch`, `code-review-assurance-contract`, `code-review-format` and `code-fact-check-format`: 73 ok, exit 0"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:59`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count, the exit code and which suites ran; does not establish that `code-review-format` passes, because it did not run.
**Legibility-target:** for-author

- The count and exit code reproduce: 73 ok, 0 not ok, exit 0. **But `code-review-format` was not run.** The runner's output opens with "=== NOT RUN: 1 report-dependent suite(s) — no generated reports for their skill ===" and names `skills/code-review-format.bats [code-review]`.
- The 73 are the other four suites: 11 + 16 + 21 + 25. The gated suite holds 17 more.
- The author's own `p2/tests.txt` opens with the same notice.
- Precise version: four suites, 73 ok, exit 0; `code-review-format` was passed to the runner but gated out as NOT RUN, because no generated reports exist.

Command: `scripts/run-tests.sh --jobs 8 <the five files>`, cwd FC3/copy, 2026-12-24T06:09:03Z, exit 0.

**Evidence:** `FC3/suites.log`, `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-review-loop-exit-texts/p2/tests.txt:1-3`

---

## Claim 7: "Each new pin fails with its own old wording put back"

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers restoring each of the three files, one at a time, to its main version; does not establish that the pins catch every other weakening.
**Legibility-target:** for-orchestrator-synthesis

I ran `git checkout 2dc7859d -- <file>` and then `bats -f <test name> <suite>`, cwd FC3/mut, from 2026-12-24T06:08:25Z. Both tests pass unmutated (exit 0). Each mutation exits 1 at its own assertion:

- `build-loop.sh`: `got: - "handoff: ready", once the review-fix loop is clean …`
- `chat-synthesis.md`: "the next-action ladder does not leave a loop's next step to its exit conditions"
- `parallel-worktrees.md`: "parallel-worktrees.md step 4.2 does not merge an item once its loop has ended"

**Evidence:** `FC3/base-d.log`, `FC3/base-r.log`, `FC3/old-build-loop.sh.log`, `FC3/old-chat-synthesis.md.log`, `FC3/old-parallel-worktrees.md.log`

---

## Claim 8: The fallback pre-mortem does not fire; `/self-eval` was not run, since two sentences changed

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:61-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the trigger's logic, the two existing files and the diff's make-up; does not establish that skipping self-eval is acceptable under pr-prep step 3a.
**Legibility-target:** for-orchestrator-synthesis

- The check needs `-z "$PREMORTEM_EXISTS"`, and it finds any `pre-mortem-*.md`. Two exist, both from other work.
- Without them it would fire on size: 2147 changed lines, over the 500 limit. Of those, 2041 are under `docs/reviews/`, which matches "most of the diff is review records".

**Evidence:** `workflows/pr-prep.md` step 1c, `docs/working/pre-mortem-2026-12-23-sni-proxy-hold-relays.md`, `docs/working/pre-mortem-dev-cycle-owner-facing-fixes.md`

---

## Claim 9: Dev cycle item 1: the global instructions give the old rule in three places

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three quotes, their places and the absence of a fourth in that file; does not cover AGENTS.md or GEMINI.md.
**Legibility-target:** for-orchestrator-synthesis

The quotes are "re-review until clean" (`global-instructions/CLAUDE.md:29`, row 9), "merges as soon as it is clean" (`:58`, batch step 4) and "merges when clean" (`:119`, first composition bullet).

**Evidence:** `global-instructions/CLAUDE.md:29`, `global-instructions/CLAUDE.md:58`, `global-instructions/CLAUDE.md:119`

---

## Claim 10a: Dev cycle item 2: `Loop closed at` is tied to a clean confirming pass, "clean" is not defined for exits 2 and 3, and several older rubrics have the line on a conditional pass

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:67`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two rule texts and the three named rubrics; does not establish what each older loop's author meant by the line.
**Legibility-target:** for-orchestrator-synthesis

- "when it is clean, it adds `Loop closed at <reviewed HEAD sha>`" (`SKILL.md:129-130`); `rubric.md:26-27` says the same. Neither defines "clean" for exits 2 or 3.
- All three named rubrics carry both the line and "🟡 CONDITIONAL PASS". Each was last committed before cde93201 (2026-12-23 18:30 -0800).
- My count over `docs/reviews/code-review-rubric-*.md` is 6 such files, so "several" holds.

**Evidence:** `skills/code-review/SKILL.md:128-130`, `skills/code-review/references/rubric.md:26-28`, the three named rubrics

---

## Claim 10b: "Without the line, two things follow": later loop passes review only the delta, and the send-back block refuses

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two named consequences; does not establish that they are the only ones. The used-once `Loop-pass short-circuit` marker (`SKILL.md:753-762`) and the running `Fact-check runs:` count (`rubric.md:41-44`) also carry over into what is really a new loop.
**Legibility-target:** for-orchestrator-synthesis

- Range: with a stamp that is an ancestor of HEAD and differs from it, "the scope is `<sha>..HEAD`" (`SKILL.md:121`). After exit 3 that range holds the unread fixes.
- Block: I extracted it from `review-fix-loop.md` and ran `RUBRIC=<file> bash FC3/blk.sh` in FC3/copy, just after 2026-12-24T06:09:03Z. It exits 0 with the line and 1 without it. Exit codes were read from the shell; the block prints nothing.

**Evidence:** `skills/code-review/SKILL.md:112-131`, `workflows/review-fix-loop.md:34-47`, `FC3/blk.sh`, `FC3/rA.md`, `FC3/rB.md`

---

## Claim 11: Dev cycle item 3: the ready line names the exit conditions, not the cap gate, and the batch merge line leaves it out in the same way

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:68`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium (the "exit 2 then normally holds" step depends on which pass raised the split row)
**Verification mode:** static
**Scope:** Covers pr-prep's checklist, the gate's place and the status words; does not establish that exit 2 holds for a row an earlier pass raised and a cap split closed, which exit 2's "this pass raised it" does not literally cover.
**Legibility-target:** for-orchestrator-synthesis

- pr-prep's checklist: "or on the cap gate's written decision (`escalate`: only once the owner has answered)".
- `Split` means "moved to another unit", and it closes a 🔴 without the owner's Q-ID. `Waived` needs that ID (`rubric.md`, "Status words").
- Exit 2 accepts a finding whose "row was closed without a fix" (`review-fix-loop.md:68`).

**Evidence:** `workflows/pr-prep.md` step 3 completion criteria, `workflows/review-fix-loop.md:65-73`, `workflows/review-fix-loop.md:91-111`, `skills/code-review/references/rubric.md` "Status words"

---

## Claim 12: Dev cycle item 4: `skills/dev-cycle/SKILL.md` needs no change; its uses of "clean" are about worktrees and the rubric reader's `clean` line

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:69`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every "clean", "exit condition", "converge", "confirming" and "re-review" hit in the file; does not establish that the file is free of unrelated drift.
**Legibility-target:** for-orchestrator-synthesis

The hits are worktree or file state ("the land left it clean", `:428`; "clean tracked file", `:1307`), the reader's verdict (`:687`, `:923`, `:963`) and "health and cleanup" headings. None says when a review loop stops.

**Evidence:** `skills/dev-cycle/SKILL.md:428`, `skills/dev-cycle/SKILL.md:687`, `skills/dev-cycle/SKILL.md:923`, `skills/dev-cycle/SKILL.md:963`, `skills/dev-cycle/SKILL.md:1307`

---

## Claim 13: "'handoff: ready', once the review-fix loop has ended on one of the exit conditions in workflows/review-fix-loop.md …"

**Location:** `scripts/build-loop.sh:2488`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers exits 1-3, the three cap-gate options, Cap-exempt send-backs and the rest of `loop_prompt`; does not establish how a live loop reads the line after a cap split.
**Legibility-target:** for-author

- **Exits 1-3:** correct. Each says to proceed to Phase 2.
- **`abandon` and `escalate`:** correctly give no ready marker. The workflow has a build loop end an escalation with `handoff: blocked`, which the prompt's second marker fits.
- **Cap-exempt send-back:** consistent. The block needs a `Loop closed at` line, so the loop had already ended.
- **`split` at the cap (the imprecise part):** pr-prep also accepts the gate's written decision as an end, and `split` is the /away default for separable units. The line does not mention it. A strict reading ends in a blocked marker, never in an early ready one.
- **Rest of the prompt:** no conflict found. The review, tentative-pick, Status and merge-default-branch lines all agree with it.

Already recorded as rubric row A1 (Acknowledged) and dev-cycle item 3. The brief's criterion 2 asks for exit conditions only. Precise version: "… or on the cap gate's `split`".

**Evidence:** `scripts/build-loop.sh:2470-2495`, `workflows/review-fix-loop.md:32-47`, `workflows/review-fix-loop.md:61-73`, `workflows/review-fix-loop.md:91-111`, `workflows/pr-prep.md` step 3 completion criteria

---

## Claim 14: No code path in `scripts/build-loop.sh` changes

**Location:** `docs/working/research-2026-12-23-review-loop-exit-texts.md:19`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the file's whole diff (one line replaced); does not establish anything about how the prompt is delivered.
**Legibility-target:** for-orchestrator-synthesis

The replaced line lies between `cat <<PROMPT` (`:2483`) and `PROMPT` (`:2494`). The new text has no `$`, backtick or backslash, so the unquoted heredoc expands nothing new.

**Evidence:** `scripts/build-loop.sh:2483-2494`

---

## Claim 15: "Inside a review-fix loop. The line is still printed as derived, but where rule 4 or 5 gives it, the loop's own exit conditions decide what comes next."

**Location:** `skills/code-review/references/chat-synthesis.md:164-167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with rules 1-5, the worked examples, the required final line, SKILL.md, review-fix-loop.md and pr-prep step 3; does not establish what a loop does when rule 1 or 3 gives the line on its last pass, and does not mention that the size re-check and early split trigger also apply after a pass.
**Legibility-target:** for-orchestrator-synthesis

- **Still printed:** agrees with "The line is required even when the rubric is clean (rule 5 still applies)" (`:124`) and with `SKILL.md:1410-1413`.
- **Exit conditions decide:** agrees with pr-prep 3e, "Exit when one of the exit conditions holds. Otherwise repeat". The section also covers the case where none holds: "proceed to the gate below" (`review-fix-loop.md:73`).
- **Rule 5 mid-loop:** "merge" does not end a loop on a non-confirming pass, nor when an amber was then fixed (`review-fix-loop.md:63`). **Rule 4 on the last pass:** the fixes lead to exit 3, not to a re-review.
- **Rule 2:** no conflict. Its size re-check stops the loop "whatever next action this ladder derives" (`:147`).
- **Worked examples:** all 12 give only the derived line, which the paragraph leaves unchanged.
- **Link:** `../../../workflows/review-fix-loop.md` exists, and "### Exit conditions (iterations 1–3)" gives the anchor `exit-conditions-iterations-13`.

**Evidence:** `skills/code-review/references/chat-synthesis.md:109-191`, `skills/code-review/SKILL.md:1406-1413`, `workflows/review-fix-loop.md:61-89`, `workflows/pr-prep.md` step 3d-3e

---

## Claim 16: The two new bats tests pin what their names, comment and messages say

**Location:** `test/scripts/build-loop-dispatch.bats:104-113`, `test/skills/review-fix-discipline.bats:132-142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the asserted text, both prompt modes and the paragraph's position; does not establish that the linked anchor exists from these tests alone (the last test in review-fix-discipline.bats checks that heading).
**Legibility-target:** for-orchestrator-synthesis

- The dispatch test loops over `--start --prompt` and matches the ready line up to "and your final change sets".
- The discipline test's awk starts at `/^5\. \*\*merge\*\*/` and prints only from the first blank line to the second. So it reads the paragraph directly under rule 5, as its comment says.
- Pass and fail behaviour, with command, cwd and time, is in claim 7.

**Evidence:** `FC3/base-d.log`, `FC3/base-r.log`, `FC3/old-build-loop.sh.log`, `FC3/old-chat-synthesis.md.log`, `FC3/old-parallel-worktrees.md.log`

---

## Claim 17: "An item whose loop has ended (exit conditions) merges to the target without waiting for the others."

**Location:** `workflows/parallel-worktrees.md:59`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with step 4 and the link; does not establish that the merge skips the test gate, which the item's heading ("Merge when green") and item 3 still require.
**Legibility-target:** for-author

- It agrees with the section's lead-in, "merges as soon as its loop has ended" (`:56`), and with item 3's final gate. The link and anchor resolve.
- The imprecision is the one in claim 13: the parenthetical names only the exit conditions, while pr-prep also lets a loop end on the cap gate's decision. A strict reading delays a merge and never permits an early one.
- Already recorded as rubric row C7 (Deferred) and dev-cycle item 3.

**Evidence:** `workflows/parallel-worktrees.md:52-64`, `workflows/pr-prep.md` step 3 completion criteria

---

## Claim 18a: Commit bab4242c: "Each now points to the exit conditions."

**Location:** commit `bab4242c`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium (I relied on the rubric and 64a7c304's message for the third text's state at that commit)
**Verification mode:** static
**Scope:** Covers the message's statements; does not suggest a change, since the branch only adds commits.
**Legibility-target:** for-author

- True of the branch at HEAD. At that commit the batch workflow's line had no link: 64a7c304 says "the batch workflow links the exit conditions", and rubric row C5 says the claim "was true of two of the three texts".
- The rest holds: the old wordings, cde93201, and "under 400" (30 lines counted).

**Evidence:** `git log --no-merges main..HEAD`, `docs/reviews/code-review-rubric-2026-12-23-review-loop-exit-texts.md:40`

---

## Claim 18b: Commit 64a7c304: which rows it fixes and defers, and its size

**Location:** commit `64a7c304`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row lists, the override-log rows and the size; does not establish that A3's fix was complete (pass 2 raised A4 on it).
**Legibility-target:** for-orchestrator-synthesis

The rubric marks A2, A3, C1, C2, C3, C5 and C6 "Fixed in pass 1's fix commit". The commit adds two override-log rows, and the log holds rows for A1 and C4. The step 1a count is 31, under the stated 60.

**Evidence:** `docs/reviews/override-log.md` (last three rows), `docs/reviews/code-review-rubric-2026-12-23-review-loop-exit-texts.md:25-43`

---

## Claim 18c: Commit c920ba33: pass 2's outcome, A4, C7, C8, "31 code lines against main; this commit adds none"

**Location:** commit `c920ba33`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count, the rubric rows and the corrected "several"; does not cover the test record it added, which is claim 6.
**Legibility-target:** for-orchestrator-synthesis

Step 1a's command gives 31 at both 64a7c304 and c920ba33, and the commit touches only `docs/`. The rubric records pass 2 as confirming, at 64a7c304, with no red and new rows A4, C7 and C8.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-review-loop-exit-texts.md:1-12`, `docs/reviews/code-review-rubric-2026-12-23-review-loop-exit-texts.md:28`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-23-review-loop-exit-texts.md:59`): **not in the rubric rows I read.** `code-review-format` is listed as run, but the runner gated it out (NOT RUN). The 73 ok come from the other four suites.
- **Claim 13** (`scripts/build-loop.sh:2488`): leaves out the cap gate's `split`. Known: A1, acknowledged.
- **Claim 17** (`workflows/parallel-worktrees.md:59`): same omission. Known: C7, deferred.
- **Claim 18a** (commit `bab4242c`): "each points" was true of two of the three texts at that commit. Known: C5; true at HEAD.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion restated:** a report in the code-fact-check format with a `**Commit:** c8e396a6` header line, covering the brief's six claim groups.
- **Answered:** yes, all six groups. The pins, suites, lint, probe and send-back block were executed.
- **Out of scope:** AGENTS.md and GEMINI.md; the contents of docs/reviews/ except as evidence; whether skipping `/self-eval` is acceptable under pr-prep step 3a.
- **Escalate:** nothing blocking. No fabricated symbol turned up, so the hallucination log needs no entry. I changed nothing in the worktree and left no process running; the two clones remain in FC3.
