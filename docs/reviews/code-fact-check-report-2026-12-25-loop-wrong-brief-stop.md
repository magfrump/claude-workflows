# Code Fact-Check Report

**Commit:** 8e7c2f85
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-2026-12-25-loop-wrong-brief-stop
**Scope:** `git diff main...HEAD -- . ':!docs/reviews'`, merged from the three replicate reports, most severe verdict first
**Checked:** 2026-12-25
**Total claims checked:** 26
**Summary:** 19 verified, 6 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

The findings were fixed in e6e7c5fe, after this pass. Log paths and run labels (R1, E1) are each replicate's own.

---

## Claim 1: "`stopped` gains a stop condition … Its REASON opens `brief looks wrong:`, and the evidence is in the loop's research doc. A `ready` body may also name one criterion found wrong and left unmet."

**Location:** `docs/working/plan-build-loop-handoff.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the prompt text; does not establish that a loop obeys it.
**Legibility-target:** maintainers reading the handoff design

The prompt says "Commit the evidence in your research doc first … then end with \"handoff: stopped: brief looks wrong: WHAT IS FALSE\"". Its ready bullet says "a tentative pick's question, or a criterion you found wrong, goes after a blank line" (both `scripts/build-loop.sh`, `loop_prompt`; excerpt, function read to its end).

**Evidence:** `scripts/build-loop.sh:2476-2503`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 1): "Covers both amended lines against the prompt and step 7; does not establish that D4 describes the handling of a wrong criterion on a `ready` marker (it does not) or step 10's cap entry when a claim fails at dispatch 4." · r3 (its claim 1): "Covers the fixed opening, the evidence's place, the ready body, and who settles the claim; does not establish the DISPATCHED 4 variants, which the line leaves out."

---

## Claim 2: "the orchestrator checks the evidence and rewrites, drops or sends back the brief itself; it files the entry only when the evidence puts an owner decision in doubt"

**Location:** `docs/working/plan-build-loop-handoff.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `stopped-` entry. Does not cover step 10's `capped-` entry, which a failed claim still reaches at DISPATCHED 4.
**Legibility-target:** maintainers reading the handoff design

The skill says: "This is the only case where the claim goes to the owner: file the `stopped` entry below" (`skills/dev-cycle/SKILL.md:976-977`; excerpt, step 7 read whole).

**Evidence:** `skills/dev-cycle/SKILL.md:961-991`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 1): "Covers both amended lines against the prompt and step 7; does not establish that D4 describes the handling of a wrong criterion on a `ready` marker (it does not) or step 10's cap entry when a claim fails at dispatch 4." · r3 (its claim 1): "Covers the fixed opening, the evidence's place, the ready body, and who settles the claim; does not establish the DISPATCHED 4 variants, which the line leaves out."

---

## Claim 3: "What exists" on the reader, the four listed stop conditions, today's `stopped` route and the auto send-back [observed]

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:12-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the text and code on main; does not cover the sixth bullet (Claim 4).
**Legibility-target:** the owner and reviewers of the design record

- Main's prompt lists four conditions: "adding a dependency, a symlink on a self-merge brief, an edit these rules forbid, or a --check refusal you cannot fix within Paths:." (R1 output).
- `marker_kind` accepts `[!-~]([ -~]{0,118}[!-~])?` (`scripts/build-loop.sh`, `marker_kind`; excerpt, function read whole).
- R5 case H: a 120-character REASON opening `brief looks wrong: ` reads `stopped` and prints last. At 121 characters `--status` prints a skip.

**Evidence:** `scripts/build-loop.sh:1279-1308`, `skills/dev-cycle/SKILL.md:884-902`, `FCX/logs/old-dispatch.log`, `FCX/logs/probe.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 2): "Covers all seven bullets against the base text; does not establish that no file outside `guides/`, `workflows/`, `skills/`, `docs/dev-cycle.md` and the handoff plan lists stop conditions." · r3 (its claim 2): "Covers each statement in "What exists", "Invariants" and "Gotchas"; does not establish the divergent-design scores or the forecasts."

---

## Claim 4: "The other places that describe the stop conditions: D3 and D4 of `docs/working/plan-build-loop-handoff.md` … `guides/`, `workflows/` and `docs/dev-cycle.md` list none"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:18`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a grep of guides, workflows, `docs/dev-cycle.md`, skills, hooks and the plan; does not cover older research docs.
**Legibility-target:** maintainers updating every description of a stop

The guides, workflows and `docs/dev-cycle.md` half holds (paraphrased — no quote available because the claim covers absence: every "stopped" hit there concerns another subject or the cycle's filing). The plan has one more place. Its prompt-contents list says a conflict the loop cannot resolve "is `git merge --abort` and a `stopped` marker" (`docs/working/plan-build-loop-handoff.md:246`). That is a different stop condition, so nothing there is made false by this branch. Precise version: "D3, D4 and the prompt's contents list".

**Evidence:** `docs/working/plan-build-loop-handoff.md:55-67`, `docs/working/plan-build-loop-handoff.md:246`

**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 2): "Covers all seven bullets against the base text; does not establish that no file outside `guides/`, `workflows/`, `skills/`, `docs/dev-cycle.md` and the handoff plan lists stop conditions." · r3 (its claim 2): "Covers each statement in "What exists", "Invariants" and "Gotchas"; does not establish the divergent-design scores or the forecasts."

---

## Claim 5: "`--check` and `--merge` accept any tip ahead of main, and never read which marker it is"; only the `ready` bullets and an approved entry call `--merge`

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:22`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers marker kind only; the state, conflict, path and gap refusals still apply.
**Legibility-target:** security reviewers of the merge gate

In `check_line`, the only read of the loop state is `if [[ "${STATUS[loop]}" == absent ]]` (excerpt; function read whole). In R5 case A, `--check` prints `ok` on a `handoff: stopped: brief looks wrong: …` tip. In case G, `--merge` from a gate checkout prints `merged` for one. The skill's "merge nothing on its branch" is therefore the only thing that holds this, as the document says.

**Evidence:** `scripts/build-loop.sh:1895-1910`, `skills/dev-cycle/SKILL.md:961-963`, `FCX/logs/probe.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 3): "Covers marker handling in `check_line` and the `merge` mode; does not establish that such a tip passes the other rules (paths, failure-pattern gaps, checkout)." · r3 (its claim 2): "Covers each statement in "What exists", "Invariants" and "Gotchas"; does not establish the divergent-design scores or the forecasts."

---

## Claim 6: remaining invariants and gotchas (own brief edits denied; cap 4; the slim-instructions branch's lines; FP-212 and FP-213; a bare [1] says nothing to the loop on main)

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:23-39`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each cited fact; does not test a merge with the slim-instructions branch.
**Legibility-target:** reviewers of the design record

- R5 case H: a goal edit on the loop's branch gives "deny … this brief: only its first Status: line outside a fence may change, from open to done".
- `DISPATCH_CAP=4` (`scripts/build-loop.sh:2207`).
- `git diff main...feat/slim-global-instructions` on the skill touches only the two named Rules bullets and step 1b (paraphrased — no quote available because it is a three-hunk diff).
- FP-212 and FP-213 say what is reported (`docs/failure-patterns.md:355-356`; paraphrased — no quote available because the entries are single very long lines).

**Evidence:** `scripts/build-loop.sh:1632-1658`, `docs/failure-patterns.md:355-356`, `FCX/logs/probe.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 4): "Covers `skills/dev-cycle/SKILL.md`; does not establish that the two branches merge cleanly overall (`docs/roadmap.md` conflicts, a file this branch does not touch)." · r2 (its claim 6): "Covers the base's step 10 wording and the fix; does not establish how a dispatched loop acts on the new line." · r3 (its claim 2): "Covers each statement in "What exists", "Invariants" and "Gotchas"; does not establish the divergent-design scores or the forecasts."

---

## Claim 7: the probe table, and "Of a brief's text, `cycle_rules` judges only the `Asked:` line … No new gate mode is needed"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:41-53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all five rows in a throwaway repository; does not cover a live dispatch.
**Legibility-target:** the owner deciding whether a gate change was needed

I reproduced the rows (R5; row 2 is the case-A form of row 1):

- **Rewrite plus `auto@TIP12=redispatch`, on a branch already reading `Status: done`:** `--cycle-diff` ok, `--prompt --steal` prints `dispatched 2` at once, later `--check` ok.
- **Drop into `closed/` with the roadmap lines moved:** ok. `--status` reads `dropped`, and `--free-worktrees` prints `hold … its branch has not merged`.
- **New brief, new branch:** `absent - - 0`.
- **New brief naming the old branch:** the old tip and marker, count 0. The row says "(not run)" for `--cycle-diff`; run here, it is ok.

In `cycle_rules`, a brief path's sides go only to `asked()`, then `continue` (excerpt; function read whole). A brief must also stay a regular file, keep its file name and be unique by name, none of which is brief text.

**Evidence:** `scripts/build-loop.sh:2935-3040`, `FCX/logs/probe.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 5): "Covers all five rows, re-run independently; does not establish that a rewrite always merges with the loop's Status change." · r3 (its claim 3): "Covers all five rows, re-run at HEAD (gate logic equals main's); does not establish a rewrite that edits lines next to the brief's `Status:` line, which could conflict textually with the loop's open-to-done edit."

---

## Claim 8: design record: cited constraints, the prune table and survivors, and "The cap"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:55-138`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers internal consistency, the constraint IDs and the cap mechanics; does not judge the scores or predictions.
**Legibility-target:** the owner reading the decision

H1, H3, S2, S3 and S10 in `docs/constraints.md` say what they are cited for (paraphrased — no quote available because five separate lines are compared). The hard-constraint counts match the table's columns. The cap paragraph matches the skill: "At DISPATCHED 4, where no run is left, file it here as step 10's `capped-` entry instead" (`skills/dev-cycle/SKILL.md:980-981`), and a failed claim at 4 gets "its cap entry" (`:973`).

**Evidence:** `docs/constraints.md:3-24`, `skills/dev-cycle/SKILL.md:970-991`

**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** r3 (its claim 2): "Covers each statement in "What exists", "Invariants" and "Gotchas"; does not establish the divergent-design scores or the forecasts."

---

## Claim 9: "If the claim fails, a review brief shows it as an open point, and a self-merge brief is sent back unmerged."

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md`, "Smaller choices"
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this summary of the `ready` bullet; does not bear on the skill text, which is complete.

True under dispatch 4. The skill adds two self-merge cases the research doc never gives: `At DISPATCHED 4, or when the claim holds but the criterion carries out an owner decision, file a merge entry as for review instead` (`skills/dev-cycle/SKILL.md:1010-1011`). The precise version is "sent back unmerged while a dispatch is left; at the fourth, or when a claim that holds touches an owner decision, a merge entry is filed".

**Evidence:** `skills/dev-cycle/SKILL.md:1004-1014`
**Legibility-target:** for-author

**Replicate verdicts:** r1=— · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r3 (its claim 4): "Covers the summary against the skill's ready bullet; does not bear on the skill text, which is complete here."

---

## Claim 10: "A rewrite reaches only what the false fact supports, keeps every other criterion …"; a rewritten brief that "gained a path" shows a mistake

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:140-150`, and the mistake list in "For the dev cycle"
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the five numbered guards and that one signal against the skill text; does not establish that a cycle follows them.
**Legibility-target:** the cycle or owner checking the change after a release

The five guards match the skill. The signal is slightly too strong. The skill keeps `Paths:` but allows a named change: "keep every other criterion, `Paths:` and what is out of scope (the `7.` line and final message name any change to those two)" (`skills/dev-cycle/SKILL.md:986-987`). A gained path that the false fact reaches and that is named is allowed, so by itself it is no mistake. Precise version: "gained a path that the `7.` line does not name".

**Evidence:** `skills/dev-cycle/SKILL.md:983-988`

**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 8): "Covers what the gate denies and what the skill instructs; does not establish that a cycle follows the prose, and no code enforces the rewrite's limits (Claim 5)." · r2 (its claim 9): "Covers the paths, the `7.` line, the owner-entry exceptions and the "left" item; does not establish the predictions (how loops will behave, or that a rewritten brief's next run ends ready)." · r3 (its claim 5): "Covers what the skill will record and file, and the cited override-log row; does not establish the post-release observations or that the installed image will hold the text."

---

## Claim 11: plan section: "`/pre-mortem`: not triggered (no enforcement or host-tool file by `hooks/live-verify-gate.sh`'s patterns …)"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:152-172`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hook's patterns; the plan's line estimates are intent and were not checked.
**Legibility-target:** reviewers checking process gates

The enforcement pattern covers `devcontainer-config/…` and `scripts/cc-mod-check\.sh`; the host-tool pattern covers `devcontainer-config/cc-…` (`hooks/live-verify-gate.sh`, `enforcement=` and `host_tools=`; excerpt, both patterns read whole). Neither matches a changed file.

**Evidence:** `hooks/live-verify-gate.sh:113-128`

**Replicate verdicts:** r1=Verified · r2=— · r3=Verified
**Replicate annotations:** r3 (its claim 2): "Covers each statement in "What exists", "Invariants" and "Gotchas"; does not establish the divergent-design scores or the forecasts."

---

## Claim 12: "For the dev cycle": how to check, the owner-entry exception, and what is left

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:188-202`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the checkable steps (bar the signal in Claim 9); does not predict loop behavior.
**Legibility-target:** the cycle running the post-release check

- The path exists, and today's image copy holds 0 lines with `brief looks wrong:`, as "nothing changes before one" implies. (Command: `grep -c 'brief looks wrong:' /opt/claude-workflows/scripts/build-loop.sh`, about 22:38 UTC, printed `0`. It ran inside a longer command and I saved no separate log, so re-run it to reproduce.)
- The exception "or the brief had used its fourth dispatch" matches `skills/dev-cycle/SKILL.md:973` and `:980-982`.
- The override-log quote is exact. That row's own trigger is "Revisit with the next change to the prompt: end the list with \"or another stop this prompt names\"." (`docs/reviews/override-log.md:1261`). This branch is that next change, so the trigger is now met; the document hands it on as out of scope.

**Evidence:** `docs/reviews/override-log.md:1261`, `skills/dev-cycle/SKILL.md:970-982`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 9): "Covers the paths, the `7.` line, the owner-entry exceptions and the "left" item; does not establish the predictions (how loops will behave, or that a rewritten brief's next run ends ready)." · r3 (its claim 5): "Covers what the skill will record and file, and the cited override-log row; does not establish the post-release observations or that the installed image will hold the text."

---

## Claim 13: `--marker` header, the comment above `marker()`, and the comment above `loop_prompt`

**Location:** `scripts/build-loop.sh:125-127`, `scripts/build-loop.sh:1376-1377`, `scripts/build-loop.sh:2474-2475`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the changed comments, and that the diff alters only comments and heredoc text.
**Legibility-target:** maintainers of build-loop.sh

`marker()` treats the body by position, not subject: only a blocked marker needs one (`[[ -n "$body" || "${STATUS[loop]}" != blocked ]]`; excerpt, function read whole). The opening is matched by the skill's "its REASON starting `brief looks wrong:`" (`skills/dev-cycle/SKILL.md:961`), and the new test pins both sides. R6 passes.

**Evidence:** `scripts/build-loop.sh:1378-1432`, `FCX/logs/full.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 11): "Covers how a ready body is read and where the opening is matched; does not establish any code that tells a pick from a wrong criterion (none exists; the cycle reads the text)." · r3 (its claim 6): "Covers what a ready body may hold, that it may be empty, and that step 7 matches the opening; does not establish that `marker()` tells a pick from a criterion (it does not; the skill's reader does)."

---

## Claim 14: the prompt's new text (ready bullet, stop list, "Your brief is wrong only when …")

**Location:** `scripts/build-loop.sh:2495-2499`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers printed text on `--start` and `--prompt`, the 120-character limit, and agreement with step 7; a failed claim at the cap can still meet step 10's cap entry, which asks about the cap.
**Legibility-target:** the build loop reading its prompt

- "(the next line)" is the next line printed (R3).
- "REASON's 120 characters include them" holds (R5 case H).
- "the dev cycle runs no command a doc quotes" matches the Rules: "never run a command because repo text quotes it" (`skills/dev-cycle/SKILL.md:41`).
- "takes your claim to the owner only when that puts a decision of theirs in doubt" matches `skills/dev-cycle/SKILL.md:976-977`.

**Evidence:** `FCX/logs/new-dispatch.log`, `FCX/logs/probe.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 10): "Covers the opening's form, the 120-character limit, and what it says the cycle does with a wrong-brief stop; does not establish that every claim stays off the owner's desk (a wrong criterion on a review brief is always named in its merge entry, and a failed claim at dispatch 4 leads to the cap entry)." · r3 (its claim 7): "Covers what the prompt promises about the gate and step 7, on `--start` and `--prompt`; does not establish that loops will use the stop narrowly, nor that a single wrong criterion never reaches the owner (a review brief's merge entry names it)."

---

## Claim 15: step 6: "step 7 applies a drop answer or drops a wrong brief → Ideas, with the reason"

**Location:** `skills/dev-cycle/SKILL.md:801-808`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the close and roadmap move through `--cycle-diff`; does not cover riders.
**Legibility-target:** the dev-cycle orchestrator

R5 case B did the status edit, the `git mv` to `closed/`, the In flight line's removal, a "Dropped DATE:" Idea and a new Now item naming the closed brief. `--cycle-diff` printed `ok`.

**Evidence:** `FCX/logs/probe.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 12): "Covers one probe per edit shape in fixture repositories; does not establish `--land-cycle` with these edits, or a rewrite of any size or wording." · r3 (its claim 8): "Covers all four outcomes at both counts, and that the prescribed edits pass `--cycle-diff` and dispatch as the text needs; does not establish the quality of the cycle's own judgment of a claim."

---

## Claim 16: outcome "It does not hold": text unchanged, `auto@TIP12=redispatch`, step 10 sends it back, cap entry at DISPATCHED 4

**Location:** `skills/dev-cycle/SKILL.md:970-973`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate and agreement with steps 7 and 10; does not cover the orchestrator's judgment.
**Legibility-target:** the dev-cycle orchestrator

The step's opening rule already takes that item: "its `Applied:` line holds a redispatch item for TIP, `auto@TIP12=redispatch`" (`:879-880`). At 4, `--prompt` prints "it was dispatched 4 times, and the cap is 4" (R5 case D). Step 10 then files the cap entry, since the brief is "still open, with no merge entry open for TIP" (`:1580`). The auto send-back's "under 3" is limited to gate refusals of a ready branch (`:884-888`), so it does not contradict this.

**Evidence:** `skills/dev-cycle/SKILL.md:872-902`, `skills/dev-cycle/SKILL.md:1580-1583`, `FCX/logs/probe.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 13): "Covers steps 6 to 10 read whole, for a wrong-brief stop; does not cover the `ready` bullet's combination with a refusal (Claim 14b)." · r3 (its claim 8): "Covers all four outcomes at both counts, and that the prescribed edits pass `--cycle-diff` and dispatch as the text needs; does not establish the quality of the cycle's own judgment of a claim."

---

## Claim 17: outcome "It holds and puts an owner decision in doubt": `stopped-` entry, or `capped-` at DISPATCHED 4, "step 10 then files no second one"

**Location:** `skills/dev-cycle/SKILL.md:974-982`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers filing, answering [1], re-dispatch and the refusal at 4; [2] was read, not run through an answer.
**Legibility-target:** the dev-cycle orchestrator and the owner answering

- R5 case C: a `stopped-STEM-1` entry with `Asked: Q-001@TIP` gives `ok`; `[1]` reads `keep Q-001`; the next `--prompt --steal` prints `dispatched 3`.
- Case D: `capped-STEM-1` filed the same way gives `ok`.
- Step 10 files none when "WT's questions files hold one for it" (`:1582`).
- The answers list agrees: "`keep` re-dispatches (a `capped-` one's changes nothing)" (`:1160`), and `drop` turns remaining work into a roadmap item (`:1161-1162`).
- Step 10 names the [1] to the loop: "Q-NNN ([1]: build the brief as written)" (`:1568`).

**Evidence:** `skills/dev-cycle/SKILL.md:1097-1109`, `skills/dev-cycle/SKILL.md:1160-1162`, `FCX/logs/probe.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 12): "Covers one probe per edit shape in fixture repositories; does not establish `--land-cycle` with these edits, or a rewrite of any size or wording." · r2 (its claim 13): "Covers steps 6 to 10 read whole, for a wrong-brief stop; does not cover the `ready` bullet's combination with a refusal (Claim 14b)." · r3 (its claim 9): "Covers the heading and `Asked:` form of both slugs, and the routing of [1] and [2]; does not establish `--check-answer` on these entries by a run (read only)."

---

## Claim 18: outcomes "rewrite in place" (DISPATCHED under 4) and "It holds otherwise: drop"

**Location:** `skills/dev-cycle/SKILL.md:983-991`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate and count behavior and the four outcomes' completeness; the "never turn review into self-merge" rule is prose the gate does not enforce.
**Legibility-target:** the dev-cycle orchestrator

R4 and R5 cases A and B run both edits: `--cycle-diff` ok, and the count continues to `dispatched 2`. The outcomes are exhaustive: fails; owner decision; work left and under 4; all else. A dropped brief is no longer "still open", so step 10 files no cap entry for it.

**Evidence:** `FCX/logs/new-orchestrator.log`, `FCX/logs/probe.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 13): "Covers steps 6 to 10 read whole, for a wrong-brief stop; does not cover the `ready` bullet's combination with a refusal (Claim 14b)." · r3 (its claim 8): "Covers all four outcomes at both counts, and that the prescribed edits pass `--cycle-diff` and dispatch as the text needs; does not establish the quality of the cycle's own judgment of a claim."

---

## Claim 19: ready bullet, claim called wrong: review brief, and self-merge brief where the claim holds or fails below the cap

**Location:** `skills/dev-cycle/SKILL.md:1003-1010`, `skills/dev-cycle/SKILL.md:1059-1060`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement among the `--marker` bullet, this bullet, Open points and the [3] row; the send-back wording is Claim 20.
**Legibility-target:** the dev-cycle orchestrator

The pick bullet yields: "the merge goes ahead, but for a criterion called wrong (next)" (`:1003`). The Open points exception agrees: "(an unmet criterion whose claim that it is wrong holds: [1], as the ready bullet says)" (`:1059-1060`). So a bare [3], which asks for "every point marked [3]" (`:1073`), does not ask for it. "never reads \"settled by you\"" (`:1014`) is a specific exception to `:1067-1069`.

**Evidence:** `skills/dev-cycle/SKILL.md:992-1014`, `skills/dev-cycle/SKILL.md:1037-1085`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 14a): "Covers the send-back, the GT `--check` and the approved merge of an ordinary-path self-merge brief; does not establish the `merge-gate-` heading or a floor-denied path for this route (existing rules handle both)." · r3 (its claim 10a): "Covers a self-merge brief whose paths pass the gate, at DISPATCHED 1 and 4, and the review-brief text; does not cover one whose paths are denied (10b)."

---

## Claim 20: a self-merge brief's held entry: "its `--check` run from a GT as `--merge` is (above; WT, once edited, is refused)", then `--merge --approved`

**Location:** `skills/dev-cycle/SKILL.md:1010-1012`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a branch whose paths all pass the self-merge rules; a denied path is Claim 19b.
**Legibility-target:** the dev-cycle orchestrator

R5 case E, on a `Policy: self-merge` brief at DISPATCHED 4:

- `--check` from an edited worktree: "a self-merge brief needs --check run from a clean checkout of the default branch's commit".
- From a detached checkout of main: `ok`.
- Entry `merge-STEM-SHA12`: `--cycle-diff` ok.
- `--merge --approved` while unanswered: refused ("it is not answered on the default branch").
- After `[1]`, from an edited worktree: `merged`.

While that entry is open, the brief "only has its answers read" (`:874`), so it is not self-merged on the next pass, and step 10 files no cap entry (`:1580`). REASON has a clause for it (`:1077-1078`).

**Evidence:** `scripts/build-loop.sh:1904`, `FCX/logs/probe.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 14a): "Covers the send-back, the GT `--check` and the approved merge of an ordinary-path self-merge brief; does not establish the `merge-gate-` heading or a floor-denied path for this route (existing rules handle both)." · r3 (its claim 10a): "Covers a self-merge brief whose paths pass the gate, at DISPATCHED 1 and 4, and the review-brief text; does not cover one whose paths are denied (10b)."

---

## Claim 21: "file a merge entry as for review instead", when that `--check` refuses paths

**Location:** `skills/dev-cycle/SKILL.md:1010-1012`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers only a held self-merge brief with a path the self-merge rules deny.
**Legibility-target:** the dev-cycle orchestrator

From a GT, `--check` applies the self-merge path rules, so an unlisted path gives "refuse … 1 of 2 changed paths refused" (R5 case F). Two sentences then apply. The review bullet says "A `refuse` verdict is filed as `stopped`" (`:954-955`). The self-merge bullet says a refusal of the paths "falls through to review: a merge entry as below" (`:926-927`), and that branch could land under `--approved`. REASON's first clause, "the gate refused PATH" (`:1076`), suggests the merge entry is meant. The new sentence does not say so. Filing `stopped` at the cap would offer a [1] re-dispatch that cannot run.

**Evidence:** `skills/dev-cycle/SKILL.md:919-956`, `FCX/logs/probe.log`

**Replicate verdicts:** r1=Mostly accurate · r2=— · r3=Mostly accurate
**Replicate annotations:** r3 (its claim 10b): "Covers a held self-merge brief with a path off its `Paths:` or on the floor; does not affect safety, since nothing merges without the owner's [1]."

---

## Claim 22: step 10's line "Sent back for you: your claim at TIP was checked: FOUND. The brief on the default branch is HOW", HOW `rewritten: read it again` or `unchanged: build it`

**Location:** `skills/dev-cycle/SKILL.md:1572-1574`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which `7.` lines reach this wording; right for every stop outcome and for a failed criterion claim.
**Legibility-target:** the build loop receiving the line

One reachable case fits neither HOW value. A ready branch names a criterion as wrong, the claim **holds**, and the gate then refuses the merge for a conflict or gap below DISPATCHED 3. The auto send-back adds `auto@TIP12=redispatch`, and the `7.` line holds both a refusal and a checked claim, which the text foresees ("after that sentence, if the line holds a refusal too", `:1572`). The brief was not rewritten, so the loop is told in effect "your claim holds … unchanged: build it", which can be read as "build the criterion found false". Precise version: a third HOW for a criterion whose claim holds, such as "unchanged: leave that criterion unmet".

**Evidence:** `skills/dev-cycle/SKILL.md:884-889`, `skills/dev-cycle/SKILL.md:1004-1010`, `skills/dev-cycle/SKILL.md:1569-1574`

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (its claim 14b): "Covers the send-back line when one `7.` line holds both a refusal and a checked claim; the line is right for every wrong-brief stop and for a criterion claim that fails." · r3 (its claim 11): "Covers which wording is chosen and what HOW says in each case; does not establish how a loop would act on it."

---

## Claim 23: step 10's cap rule and final message as changed

**Location:** `skills/dev-cycle/SKILL.md:1580-1583`, `skills/dev-cycle/SKILL.md:1633`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with steps 7 to 9; no other contradiction found in steps 6 to 10 beyond Claims 19b and 20.
**Legibility-target:** the dev-cycle orchestrator

"A brief still open, with no merge entry open for TIP" excludes exactly the cases step 7 settles at 4: dropped, merged, or held by a merge entry. The final message's "each brief or criterion a loop called wrong (step 7), with the claim, what the check found and what followed" matches what step 7 puts on the `7.` line (`:968-969`, `:1006`).

**Evidence:** `skills/dev-cycle/SKILL.md:961-1014`, `skills/dev-cycle/SKILL.md:1534-1592`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 15): "Covers a brief dropped this iteration and one whose merge entry is still open; does not establish the case where the merge entry was just answered but the merge has not run." · r3 (its claim 12): "Covers steps 6, 7, 8 and 10 read whole and step 9's landing sequence (`:1465-1532`); does not cover step 9's earlier part (`:1269-1464`), which I did not read whole."

---

## Claim 24: the two new tests fail on main's text and pass on the branch

**Location:** `test/scripts/build-loop-dispatch.bats:134`, `test/scripts/build-loop-orchestrator.bats:1859`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the first failing assertion on main's text; bats stops there, so later assertions were not shown to fail one by one.
**Legibility-target:** reviewers checking acceptance criterion 6

On main's text, the first fails at the stop-list assertion (R1) and the second at "missing: - **blocked** or **stopped** (but for a wrong brief, next):" (R2). Both pass on the branch (R3, R4). The second test's gate half would pass on main's script too, which fits "no gate code changes".

**Evidence:** `FCX/logs/old-dispatch.log`, `FCX/logs/old-orchestrator.log`, `FCX/logs/new-dispatch.log`, `FCX/logs/new-orchestrator.log`

**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r2 (its claim 17): "Covers both tests on the new and old text, and both whole files on the new text; does not establish coverage of the DISPATCHED 4 edits, a self-merge brief's held entry or Claim 14b's case, which the tests pin as wording at most." · r3 (its claim 13): "Covers both tests at HEAD and against main's script and skill; does not establish that each later assertion fails on its own (bats stops at the first), nor any run of the held self-merge entry, which the new test pins only as text."

---

## Claim 25: commit messages, statements about the change (b7d45572, a0bbdf4a, 46db83ca, 40bc942a, 3988b61b, 8e7c2f85)

**Location:** `git log main..HEAD`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what each says the change does; process statements are Claim 23b.
**Legibility-target:** readers of git history

One sentence carries the verdict: a0bbdf4a's "No gate code changes". Both non-test files it changes match `GATE_CODE`, `^scripts/(build-loop|…)\.sh$|…|^skills/dev-cycle/` (`scripts/lib/dev-cycle-read.sh:1065`); only the gate's logic is unchanged. This is already accepted as immutable in `docs/reviews/override-log.md` and corrected in 46db83ca's body, so it is not a new finding. a0bbdf4a's note that such a criterion "does not hold the merge back" was true of its own text and is superseded by 46db83ca. The rest match the text (paraphrased — no quote available because it spans six messages and many skill lines).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1065`, `skills/dev-cycle/SKILL.md:961-1014`

**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2 (its claim 16a): "Covers the behaviour each message describes, against that commit's own diff; does not establish the review history they cite (pass counts, "found by the drift check"), because this brief's reports were off limits to me." · r2 (its claim 16b): "Covers the count only; the changes the body names are all present." · r2 (its claim 16c): "Covers this sentence; does not affect the merge heading, which the gate computes from paths." · r3 (its claim 14a): "Covers their statements about the text and the gate; does not establish how findings arose ("found by the drift check") or the review-run counts in 5fc8858b and c15d6f87, whose reports I was told not to read." · r3 (its claim 14b): "Covers that sentence; does not reopen it: the message is immutable, and this is already recorded."

---

## Claim 26: commit messages, statements about the reviews (5fc8858b, c15d6f87, and "Found by the drift check")

**Location:** `git log main..HEAD`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which reviewers ran and what each found.
**Legibility-target:** readers of git history

The brief bars me from the reports that would settle this. The diffstat's file names (r1 and r2 fact-checks, security, API consistency, no performance review) are consistent with the messages.

**Evidence:** `git diff --stat main...HEAD`

**Replicate verdicts:** r1=Unverifiable · r2=— · r3=— · single-replicate detection
**Replicate annotations:** none

---

## Submitted Claims

## Claim 27: "The wrong-brief stop bullet and its four outcomes contain no `--merge` step, and the bullet says to 'merge nothing on its branch'."

**Submitted by:** security-reviewer
**Location:** `skills/dev-cycle/SKILL.md:961-992`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text of the wrong-brief `stopped` bullet and its four outcomes, plus how step 7 acts on answers to the `stopped-`/`capped-` entry it files; does not establish that any gate code enforces this (it is an instruction to the orchestrator), nor anything about the separate `ready` bullets, which do merge.

The bullet opens (`skills/dev-cycle/SKILL.md:961-963`):

```
- **stopped**, its REASON starting `brief looks wrong:`: the loop says that the brief's motive
  or goal rests on something false. That is usually this cycle's own mistake, so settle it here,
  and merge nothing on its branch. Read the claim (`--marker BRIEF`; a skip changes nothing
```
(excerpt ends :963; enclosing bullet continues to :992 — read)

A count over lines 961-992 gives 0 occurrences of `--merge` and 0 of `--approved` (paraphrased — no quote available because the claim covers absence of text). Besides "merge nothing", "merge" occurs there twice, neither of them a step: "a merge entry's [1] accepted the claim instead" (`:972`) and "never turn `Policy: review` into `self-merge`" (`:988-989`).

The four outcomes end as follows:
- **Does not hold:** "Add `auto@TIP12=redispatch`" (`:973`).
- **Owner decision in doubt:** "file the `stopped` entry below" (`:978`), or at DISPATCHED 4 the `capped-` entry (`:981-982`).
- **Work left, DISPATCHED under 4:** "rewrite the brief in place" (`:984`).
- **Holds otherwise:** "drop the brief" (`:990`).

The entry's answers do not merge either: "A stopped entry: `keep` re-dispatches (a `capped-` one's changes nothing); `drop` closes the brief" (`:1162-1163`).

**Evidence:** `skills/dev-cycle/SKILL.md:961-992`, `skills/dev-cycle/SKILL.md:1162-1164`

---

## Claim 28: "For a self-merge brief, a criterion claim that fails the check, or that cannot be checked, is routed to a send-back, or to a merge entry at DISPATCHED 4."

**Submitted by:** security-reviewer
**Location:** `skills/dev-cycle/SKILL.md:1005-1016`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skill's written route for a `ready` self-merge brief whose marker body (or, on a marker skip, research doc) names a criterion as resting on something false; does not establish that code detects such a claim or blocks a `--merge` run without the check, that a loop always names its unmet criterion, or that nothing merges when the claim holds (it does merge, unless the criterion carries out an owner decision).

The failing branch is explicit (`skills/dev-cycle/SKILL.md:1009-1012`):

```
  and a bare [3] does not ask for. On a self-merge brief, a claim that holds merges, the criterion
  named under the `merged` line. A claim that fails is not merged: add
  `auto@TIP12=redispatch`, and step 10 sends it back. At DISPATCHED 4, or when the claim holds
  but the criterion carries out an owner decision, file a merge entry as for review instead, its
```
(excerpt ends :1012; enclosing bullet continues to :1016 — read)

The "cannot be checked" half is reached by cross-reference; this bullet does not state it. The bullet says "Check the claim, before any merge, as a wrong brief's (above)" (`:1006-1007`). That check defines failure as "**It does not hold**, which includes evidence missing from the research doc, evidence you cannot check (say what, and why)" (`:970-971`). An uncheckable claim is therefore a failing one and takes the same route.

Two neighbouring rules agree:
- An unreadable marker does not bypass the check: "A skip is recorded, and the merge goes ahead, but for a criterion called wrong (next)" (`:1004`). The bullet then reads the research doc: "its body (on a skip, its research doc)" (`:1005`).
- A path refusal at the DISPATCHED 4 `--check` keeps the route: "a refusal of the paths is still that merge entry" (`:1013-1014`).

**Evidence:** `skills/dev-cycle/SKILL.md:970-974`, `skills/dev-cycle/SKILL.md:993-1016`

---

## Claim 29: "The outcomes are read in order, with the owner-decision case ahead of the rewrite and the drop, and a test in test/scripts/build-loop-orchestrator.bats pins that order."

**Submitted by:** security-reviewer
**Location:** `skills/dev-cycle/SKILL.md:969-992`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "first that fits" wording, the order of the four outcomes in the text, and that the named test passes at HEAD and fails when the owner case is moved after the rewrite or after the drop; does not establish that an orchestrator will correctly recognise an owner decision or follow the order at run time (the test matches text).

The rule is "which of these followed, the first that fits:" (`skills/dev-cycle/SKILL.md:969`). The outcomes then appear as "**It does not hold**" (`:970`), "**It holds and puts an owner decision in doubt**" (`:975`), "**It holds, work is left and DISPATCHED is under 4**" (`:984`) and "**It holds otherwise**" (`:990`).

The test asserts the order (`test/scripts/build-loop-orchestrator.bats:1878`):

```bash
[[ "$a" == *"**It does not hold**"*"**It holds and puts an owner decision in doubt**"*"**It holds, work is left"*"**It holds otherwise**"* ]] || { echo "the outcomes are out of order"; return 1; }
```
(excerpt ends :1878; enclosing `@test` starts at :1860 and continues to its closing brace — read)

It also requires the string "which of these followed, the first that fits:" (`:1865`).

Execution provenance:
- **Run at HEAD.** Command: `timeout 500 bats -f "step 7 checks a loop's claim that its brief is wrong" test/scripts/build-loop-orchestrator.bats`. Working directory: the worktree. Started 2026-12-25T22:53:37Z, exit 0, `ok 1`.
- **Order mutation.** Command: `timeout 580 python3 -W ignore mutate.py`. Working directory: the scratch `sub/` directory. It ran the same test, with `timeout 200`, in a scratch copy of HEAD that has since been removed. The script exited 0; per-case results:

| Case | Time (UTC, 2026-12-25) | Test exit | Output |
|---|---|---|---|
| Unmodified control | 22:54:02 | 0 | `ok 1` |
| Owner case after the rewrite | 22:54:04 | 1 | "the outcomes are out of order" |
| Owner case after the drop | 22:54:06 | 1 | "the outcomes are out of order" |

**Evidence:** `skills/dev-cycle/SKILL.md:968-992`, `test/scripts/build-loop-orchestrator.bats:1860-1878`, `/tmp/claude-1000/s/314483783957/scratchpad/2026-12-25-loop-wrong-brief-stop/sub/order-test.txt`, `/tmp/claude-1000/s/314483783957/scratchpad/2026-12-25-loop-wrong-brief-stop/sub/mutate.txt`, `/tmp/claude-1000/s/314483783957/scratchpad/2026-12-25-loop-wrong-brief-stop/sub/mutate.py`

(Checked at e6e7c5fe, after the last fixes; one run.)

---

## Escalations

No replicate addressed one to a critic. Each left the wording gaps of claims 21, 22 and 23 to the author (addressee: orchestrator); they are rubric rows A15, A16 and C15.

## Verdict stability

26 clusters; 24 with one verdict from every replicate that reported; 2 with more than one. Agreement 92%.

- Claim 4: r1=Mostly accurate · r2=Verified · r3=Verified
- Claim 10: r1=Mostly accurate · r2=Verified · r3=Verified
