# Code Fact-Check Report

**Commit:** a0bbdf4a
**Replication:** k=1 (loop pass)

**Repository:** /workspace/.worktrees/wt-2026-12-25-loop-wrong-brief-stop (branch feat/loop-wrong-brief-stop)
**Scope:** `git diff main...HEAD` (6 files, 2 commits), plus the callers, readers and gates it relies on
**Checked:** 2026-12-25
**Total claims checked:** 31
**Summary:** 24 verified, 6 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

k=1 loop pass. No claim matches a logged pattern in `docs/reviews/hallucination-patterns.md`, and no new fabrication was found.

**Execution provenance.** LOGS = `/tmp/claude-1000/s/314483783957/scratchpad/2026-12-25-loop-wrong-brief-stop/fc1`. The worktree was not changed, and its `git status` was clean afterwards.
- **E1**: `timeout 280 bash probe.sh LOGS/head LOGS`. cwd LOGS, exit 0, 2026-12-25T22:05:25Z, output `LOGS/probe.log`. It runs HEAD's `build-loop.sh` in a throwaway repository. The branch changes only comments and prompt text in that script, so its gate behaviour is the base's.
- **E2**: `timeout 300 bats -f '2026-12-25-loop-wrong-brief-stop' test/scripts/build-loop-{dispatch,orchestrator}.bats`. Run in LOGS/head (HEAD's tree: exit 0 and 0) and LOGS/main (main's scripts and skills with HEAD's tests: exit 1 and 1), 22:04:45Z. Output: `LOGS/new-{head,main}-{dispatch,orchestrator}.log`.
- **E3**: both whole suites at HEAD.
  - Dispatch: `bats --jobs 4`, cwd LOGS/head, exit 0, 19 of 19, 22:05:31Z, `LOGS/full-dispatch.log`.
  - Orchestrator: cwd LOGS/full (a full `git archive`), exit 0, plan `1..79`, 22:06:34Z, `LOGS/full2-orch.log`.
  - An earlier orchestrator run in the partial tree LOGS/head failed cases 13 and 33. Both pass in the full export, so I attribute those failures to files my partial export left out.

---

## Claim 1: "`stopped` gains a stop condition ... Its REASON opens `brief looks wrong:`, and the evidence is in the loop's research doc. A `ready` body may also name one criterion found wrong and left unmet."

**Location:** `docs/working/plan-build-loop-handoff.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the prompt text; does not establish that a loop will comply.
**Legibility-target:** maintainers reading the handoff design (D3)

`scripts/build-loop.sh:2498` says: "Commit the evidence in your research doc first ... then end with "handoff: stopped: brief looks wrong: WHAT IS FALSE"". It also says "meet the others and name it, with the evidence, in your ready marker's body".

**Evidence:** `scripts/build-loop.sh:2495-2498`

---

## Claim 2: "the orchestrator checks the evidence and rewrites, drops or sends back the brief itself; it files the entry only when the evidence puts an owner decision in doubt"

**Location:** `docs/working/plan-build-loop-handoff.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers "the entry", meaning the `stopped` entry; does not cover step 10's separate `capped-` entry (Claim 23a).
**Legibility-target:** maintainers reading the handoff design (D4)

`skills/dev-cycle/SKILL.md:985-986`: "File the `stopped` entry below, quoting the decision with its PATH:LINE" appears only in the fourth sub-bullet (excerpt ends inside the bullet; it continues to :987, read).

**Evidence:** `skills/dev-cycle/SKILL.md:961-987`

---

## Claim 3: "Its `handoff: stopped: REASON` line lists four stop conditions ... Two other lines add a missing workflow file, an unresolvable merge conflict and a subagent that never finishes. None is a wrong brief. [observed]"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:12`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's prompt; the four conditions and the three extra ones are right, the count of lines is not.
**Legibility-target:** reviewers of the research doc

The precise version is "Three other lines". On main each extra condition is on its own prompt line:
- `scripts/build-loop.sh:2480` (main): "Follow the installed copy of every workflow ...".
- `:2495` (main): "Start subagents only for research and review ...". The merge conflict is here.
- `:2496` (main): "When pr-prep or code-review has you wait ...".

Each ends in a "handoff: stopped: REASON" instruction (excerpts end inside their lines; read whole).

**Evidence:** main's `scripts/build-loop.sh:2480`, `:2494-2496`

---

## Claim 4: "`marker_kind` accepts any REASON of 1 to 120 printable ASCII characters, and `--status` prints it last ... A fixed opening needs no change to the reader."

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers length, opening and print position; the "no blank at either end" rule is omitted here but stated in the prompt.
**Legibility-target:** maintainers of the marker reader

`scripts/build-loop.sh:1304` tests `grep -qxE '[!-~]([ -~]{0,118}[!-~])?'` on the text after `handoff: stopped: `. In E1, a `brief looks wrong: ` reason of 120 characters read as `stopped`, and one of 121 gave a `skip`.

**Evidence:** `scripts/build-loop.sh:1279-1306`, `scripts/build-loop.sh:1358`, `LOGS/probe.log`

---

## Claim 5: "Any brief with that item for its tip goes to step 10, once per tip."

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:15`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what "once" limits; the rest of the bullet (no owner entry, only two refusals earn one today) holds on main.
**Legibility-target:** maintainers of step 7's send-back rule

The item is added once per tip, and the tip is judged once. Dispatch is not limited to once. `skills/dev-cycle/SKILL.md`, step 7's auto send-back: "A tip already sent back is never gated again (the rule above): it is only re-dispatched, up to the cap." So a sent-back loop that ends with no new commit goes to step 10 again. The precise version is "judged once per tip, then re-dispatched up to the cap".

**Evidence:** `skills/dev-cycle/SKILL.md:867-913`

---

## Claim 6: "Step 7 reads any body on a `ready` marker as a tentative pick's question"; "Step 10 adds one last line"; "The header of `scripts/build-loop.sh` lists none ... `guides/`, `workflows/` and `docs/dev-cycle.md` list none"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:14-18`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the loop's own stop conditions; does not cover text on which gate refusals the cycle files as `stopped`, which `docs/dev-cycle.md:27,33-34` does have.
**Legibility-target:** the reviewer checking acceptance criterion 7 (every doc that lists stop conditions)

My search for "stop condition" and "handoff: stopped" over guides, workflows, `docs/dev-cycle.md`, skills, hooks, global-instructions and `docs/decisions` hit only `scripts/build-loop.sh` (paraphrased, no quote available because the claim is an absence of matches). The header's one mention is the marker's form: `"handoff: blocked" or "handoff: stopped: REASON" (1-120` (`scripts/build-loop.sh:107`; the unit continues to :112, read).

**Evidence:** `scripts/build-loop.sh:95-149`, `docs/dev-cycle.md:20-44`

---

## Claim 7a: "A stop never merges. Step 7 of the skill holds this: only its `ready` bullets call `--merge`."

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:22`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which skill text calls `--merge`; the conclusion holds because merge entries are filed only for ready tips and pin TIP.
**Legibility-target:** reviewers of acceptance criterion 5

Step 7's answers list calls it too: "A merge entry: `keep` runs `--merge BRIEF --expect TIP --approved Q-NNN`, TIP the full one the entry names, never the branch's live tip". The precise version is "only its `ready` bullets, and an approved merge entry they filed, call `--merge`".

**Evidence:** `skills/dev-cycle/SKILL.md:927-954`, `skills/dev-cycle/SKILL.md:1140-1158`

---

## Claim 7b: "`--check` and `--merge` accept any tip ahead of main, and never read which marker it is."

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:22`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the marker's kind not being consulted; does not mean every tip passes (a malformed `handoff:` tip is a `skip`, and the path, conflict and policy rules still apply). A self-merge brief's `--merge` on a stopped tip was not run.
**Legibility-target:** reviewers of the merge gate's boundary

`check_line` consults the loop state once: `if [[ "${STATUS[loop]}" == absent ]]` (`scripts/build-loop.sh:1906`; the function continues to its end, read). In E1, `--check` on a `stopped` tip printed `ok`. `--merge` refused it only because "the brief's policy is review".

**Evidence:** `scripts/build-loop.sh:1895-1972`, `LOGS/probe.log`

---

## Claim 8: "a loop cannot change its own brief: the N rules deny any change to it but Status open to done"; "`Dispatched:` caps a brief at 4 (`DISPATCH_CAP`)"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:23-24`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate's judgment and the cap refusal; the N-rule half rests on reading, the cap half on E1.
**Legibility-target:** reviewers checking that a loop cannot loosen its brief

`scripts/build-loop.sh`, `nrules`: `DENY="this brief: only its first Status: line outside a fence may change, from open to done"`. In E1, `--prompt --steal` at `Dispatched: 4` printed "it was dispatched 4 times, and the cap is 4".

**Evidence:** `scripts/build-loop.sh:1606-1656`, `scripts/build-loop.sh:2207`, `scripts/build-loop.sh:2265`, `LOGS/probe.log`

---

## Claim 9: "A bare [1] on a `stopped` entry reaches the loop as nothing today"; "`Applied:` is on the brief, and the brief lands in step 9, before step 10 dispatches."

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:37-38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's step 10 wording (static) and the land-then-dispatch order (E1).
**Legibility-target:** reviewers of the step 10 change

Main's step 10 names only the IDs "whose answer carries a note for the loop or is a merge entry's [3], or that offered [4]". The skill says dispatch is "Only after step 9's land is verified". In E1 the rewrite and its `Applied:` item landed together through `--land-cycle`, and the next `--prompt` then dispatched.

**Evidence:** `skills/dev-cycle/SKILL.md:1522`, `skills/dev-cycle/SKILL.md:1548-1560`, `LOGS/probe.log`

---

## Claim 10: The probe table (five rows, "[observed, each line]")

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:42-50`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** All five rows reproduced under `Policy: review` with a well-separated `Status:` line; does not cover a rewrite right beside the `Status:` line.
**Legibility-target:** reviewers of acceptance criterion 4

E1 results, row by row:
- **Rewrite in place:** `--cycle-diff` `ok`, `--land-cycle` `landed`, `--prompt --steal` at once with `dispatched 2`. `--check` of the finished tip was `ok`.
- **Branch brief already `Status: done`:** `--cycle-diff` `ok`, `--check` `ok`.
- **Drop to `closed/`:** `ok`, then `--status` reads `dropped`. `--free-worktrees` prints `hold ...: its branch has not merged`.
- **Drop plus a new brief:** `ok`, and the new brief reads `absent - - 0`.
- **New brief naming the old branch:** `--status` shows the old tip, count 0 and the old reason. The cell marked "(not run)" also prints `ok`.

`--land-cycle` also accepted all of these. The table does not mention that mode.

**Evidence:** `LOGS/probe.log`, `scripts/build-loop.sh:2241-2286`

---

## Claim 11: "`cycle_rules` judges only a brief's `Asked:` line; `Status:`, `Applied:`, `Dispatched:` and the text are free."

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers brief content; the function also requires a regular file, one changed path per brief name, and no deletion or rename of a brief that has an `Asked:` line.
**Legibility-target:** maintainers of the cycle gate

In the brief branch, content is read only through `ao[$f]="$(asked "$t.o")"` and `an[$f]="$(asked "$t.n")"`, followed by `continue` (excerpt ends inside `cycle_rules`; read to its end). E1's edits to the other lines all printed `ok`.

**Evidence:** `scripts/build-loop.sh:2935-3040`, `LOGS/probe.log`

---

## Claim 12: "Survivors: 12, 8, 1."

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:109`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the survivor list against the doc's own matrix; does not dispute the pick of [12], which the matrix still supports.
**Legibility-target:** the dev cycle's step 4 drift check and later readers of the design record

Candidate 11 (a second agent judges the claim) is missing with no reason given. Its row is `| 11 | ✓ | ✓ | ✓ | ✓ | ✓ | ~ | ✓ | ~ | ✗ | ✓ |`: no ⚠ or ✗ on the hard constraints C1 to C6, and one ✗, on the soft C9. The workflow's rule (`workflows/divergent-design.md:172`) is "Discard anything with ⚠ on a hard constraint or mostly ✗ across the board", which 11 does not meet.

As written, a soft constraint pruned an option. Step 4's drift check names exactly that as a finding: "a soft constraint that pruned an option". Fix: list 11 as a survivor and lose it at Decide, or state the hard reason. The rest of the count checks out: [12] and [8] meet 6 of 6 hard, [1] meets 5 plus 1 partial.

**Evidence:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:91-117`, `workflows/divergent-design.md:172`, `skills/dev-cycle/SKILL.md:711-718`

---

## Claim 13: "The count runs on through a rewrite ... At 4 a claim that fails falls to step 10's existing cap entry"; "The auto send-back's "under 3" is not copied"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:127`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the running count, the cap refusal and the failed-claim path; the case of a holding claim at 4 that touches an owner decision is Claim 23b.
**Legibility-target:** maintainers of the dispatch cap

E1: the rewritten brief kept `Dispatched: 1` and `--prompt` printed `dispatched 2`. Step 10: "A brief `--status` read with DISPATCHED 4 (the cap, D1) or more is never dispatched again: one entry as step 7 files them" (the bullet continues, read). The new bullet has no "under 3" condition.

**Evidence:** `skills/dev-cycle/SKILL.md:970-982`, step 10's cap bullet, `LOGS/probe.log`

---

## Claim 14: The five points on how the check keeps a loop from having its brief loosened unread

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:134-144`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the skill says each thing; does not establish that an orchestrator's check will be right, which the doc itself concedes.
**Legibility-target:** reviewers of acceptance criterion 5

All from the skill:
- "check each fact it rests on yourself, against the default branch, never on the loop's word"
- "Change only what the false fact reaches, in your own words, and keep every other criterion"
- "never turn `Policy: review` into `self-merge`"
- "nothing on its branch is merged"
- The final message lists "each brief step 7 rewrote, dropped or sent back as looking wrong, with the claim and what the check found".

**Evidence:** `skills/dev-cycle/SKILL.md:961-987`, final-message paragraph of step 10

---

## Claim 15: "`/pre-mortem`: not triggered (no enforcement or host-tool file by `hooks/live-verify-gate.sh`'s patterns, under 500 lines, revertible)"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:164`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the hook's enforcement pattern and the host tools its header names, and the diff size; not every pre-mortem trigger in the workflows.
**Legibility-target:** reviewers checking process gates

`hooks/live-verify-gate.sh:119` matches `^devcontainer-config/(...)|^scripts/cc-mod-check\.sh$` (abridged). No changed path matches it. The diff is 292 insertions and 13 deletions.

**Evidence:** `hooks/live-verify-gate.sh:24-30`, `hooks/live-verify-gate.sh:119`

---

## Claim 16: "Branch `feat/slim-global-instructions` edits lines of the skill's Rules ... and of step 1b. Not touched here."

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skill file; the two branches as a whole do conflict, in `docs/roadmap.md`, and main conflicts with that branch there in the same way.
**Legibility-target:** whoever merges the two branches

That branch's hunks are at skill lines 121, 131 and 605, which this diff does not touch. `git merge-tree` of the two prints "Auto-merging skills/dev-cycle/SKILL.md" with no conflict in it.

**Evidence:** `skills/dev-cycle/SKILL.md:121-137`, `skills/dev-cycle/SKILL.md:605-612`

---

## Claim 17: The `--marker` header text and the two changed comments

**Location:** `scripts/build-loop.sh:124-127`, `scripts/build-loop.sh:1383-1384`, `scripts/build-loop.sh:2474-2475`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what a ready body may hold, that it may be empty, and that the skill matches the opening; the code does not tell a pick from a criterion, only the prose does.
**Legibility-target:** maintainers of `build-loop.sh`

`marker()` skips an empty body only for `blocked`: `[[ -n "$body" || "${STATUS[loop]}" != blocked ]]` (`scripts/build-loop.sh:1418`; function read to its end). "is the opening that step 7 of the dev-cycle skill matches" agrees with `skills/dev-cycle/SKILL.md:961`, "its REASON starting `brief looks wrong:`". E3's `--marker` cases pass.

**Evidence:** `scripts/build-loop.sh:1385-1432`, `skills/dev-cycle/SKILL.md:961`, `LOGS/full2-orch.log`

---

## Claim 18: The prompt: "its opening words exact; REASON's 120 characters include them", and the marker it asks for

**Location:** `scripts/build-loop.sh:2495-2498`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers acceptance by `marker_kind`, the length statement and consistency with the rest of the prompt; does not establish loop compliance.
**Legibility-target:** build loops reading the prompt

The length is counted after `handoff: stopped: `, so the opening is included. In E1, 120 characters in total passed and 121 did not. I read the whole prompt and found no contradiction (paraphrased, no quote available because it is an absence across the prompt):
- The force-add line supports "commit the evidence first".
- "In your own brief change only the Status line" fits a ready marker that leaves one criterion unmet.
- The ready line's "under the blocked body's rules" covers the new body.

**Evidence:** `scripts/build-loop.sh:1279-1306`, `scripts/build-loop.sh:2476-2503`, `LOGS/probe.log`

---

## Claim 19: "**stopped**, its REASON starting `brief looks wrong:`"; "(`--marker BRIEF`; a skip changes nothing here)"; "`git -C WT show TIP:docs/working/research-STEM.md`"

**Location:** `skills/dev-cycle/SKILL.md:957-965`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers recognition, the empty-body read and the doc path; a skipped body was read statically, not run.
**Legibility-target:** the orchestrator running step 7

`--status` prints the reason itself, so the claim is readable without the body. E1: `... stopped SHA 2026-12-25 1 brief looks wrong: the file is gone`, and `--marker` printed `ok` with no body. The prompt's force-add path is the same `docs/working/research-$s.md`. The preceding bullet carves this case out: "(but for a wrong brief, next)".

**Evidence:** `scripts/build-loop.sh:1318-1361`, `scripts/build-loop.sh:2492`, `LOGS/probe.log`

---

## Claim 20: "Add `auto@TIP12=redispatch` to its `Applied:` line, and step 10 sends it back with what the check found (at DISPATCHED 4 it files its cap entry instead)"

**Location:** `skills/dev-cycle/SKILL.md:970-973`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers steps 7 and 10 picking the item up, `--steal` taking the ended loop's lock, and the cap; "sent back" is judged once per tip, not dispatched at most once (Claim 5).
**Legibility-target:** the orchestrator running steps 7 and 10

Step 7's opening rule is not limited to ready branches: "its `Applied:` line holds a redispatch item for TIP, `auto@TIP12=redispatch` ... so the gate is not run on it again and step 10 takes it". Step 10's fill order includes "briefs step 7 sends back", and step 8 counts "those it sends back to a loop".

E1: `--prompt --steal` took the lock at once. A second `--steal` with no new commit was refused as "under 2 hours old", which step 10 documents as a retry.

**Evidence:** `skills/dev-cycle/SKILL.md:869-886`, `scripts/build-loop.sh:2215-2286`, `LOGS/probe.log`

---

## Claim 21: "rewrite the brief in place, its file name, `Branch:`, `Status:`, `Asked:`, `Applied:` and `Dispatched:` lines kept (so the cap still counts)"

**Location:** `skills/dev-cycle/SKILL.md:974-979`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--cycle-diff`, `--land-cycle`, the count and the later `--check`; step 8's "a new name" rules for a file and branch are overridden by this bullet's own "kept".
**Legibility-target:** the orchestrator rewriting a brief

E1: `ok`, `landed ...`, then `dispatched 2` from `Dispatched: 1`. `n=$(( ${STATUS[dispatched]} + 1 ))` reads the brief's line on main. The prompt prints main's current commit, so the loop reads the rewritten text.

**Evidence:** `scripts/build-loop.sh:2256-2286`, `LOGS/probe.log`

---

## Claim 22: "drop the brief, closed as step 6's check does, the reason naming the false fact and TIP"

**Location:** `skills/dev-cycle/SKILL.md:980-982`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the gate and `--status` after the move for a brief with no `Asked:` line; the roadmap edit was read, not run.
**Legibility-target:** the orchestrator dropping a brief

Step 6 was updated to match: "step 7 applies a drop answer or drops a wrong brief → Ideas, with the reason" (the bullet continues, read). In E1 the status flip plus `git mv` passed both gate modes, and the closed brief reads `dropped`.

**Evidence:** `skills/dev-cycle/SKILL.md:789-815`, `LOGS/probe.log`

---

## Claim 23a: "This is the only case that asks the owner." (with "no entry but in the last case below")

**Location:** `skills/dev-cycle/SKILL.md:987` and `:963`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the bullet's own text; the research doc describes the exception correctly.
**Legibility-target:** the orchestrator, and the owner who asked for no new stops

The same bullet names a second owner entry: "(at DISPATCHED 4 it files its cap entry instead)". Step 10's cap entry offers "**[1] keep** ... and **[2] drop**", which is an owner question. The precise version is "the only case that asks the owner about the claim; at the cap, step 10's `capped-` entry still asks about the brief".

**Evidence:** `skills/dev-cycle/SKILL.md:961-987`, step 10's cap bullet

---

## Claim 23b: "The `7.` line gives the claim, what the check found and which of these followed"

**Location:** `skills/dev-cycle/SKILL.md:968-987`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether exactly one sub-bullet applies; does not establish which one an orchestrator would pick.
**Legibility-target:** the orchestrator choosing an outcome

The four outcomes are written as alternatives, but the fourth overlaps the second and third, and no order is stated:
- A claim that holds, leaves work and puts an owner decision in doubt fits "**It holds and work is left**: rewrite" and "**It holds and puts an owner decision in doubt**".
- With no work left, or at DISPATCHED 4, it fits "drop the brief" and the owner case.

A reader who takes the first match would rewrite or drop a brief that carries out an owner decision without asking. At 4 the owner's [1] ("build it as written") could not run either, because of the cap. The research doc says "At 4 a claim that holds means a drop (no owner entry ...)", so the drop may be intended there, but the skill does not say so. The precise version puts the owner case first, or adds "and no owner decision is in doubt" to the other two, and says what happens at 4.

**Evidence:** `skills/dev-cycle/SKILL.md:968-987`, `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:127`

---

## Claim 24: "its [1] means build it as written", carried by step 10's "a wrong-brief stop's [1], given as "Q-NNN ([1]: build the brief as written)""

**Location:** `skills/dev-cycle/SKILL.md:986-987`, `:1554`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the path from answer to prompt line below the cap; not at DISPATCHED 4 (Claim 23b).
**Legibility-target:** the owner answering, and the loop reading the answer

The answers list says "A stopped entry: `keep` re-dispatches", recorded as `Q-NNN=redispatch`, which step 7's opening rule sends to step 10. The entry keeps the `stopped-STEM-N` slug and the `Asked:` rule, "this is for blocked, stopped and capped entries only".

**Evidence:** `skills/dev-cycle/SKILL.md:1073-1096`, `:1134-1163`, `:1548-1560`

---

## Claim 25: "A body may instead, or also, name a criterion the loop left unmet ... that is no pick: check its claim the same way ... `**Open points:**` line (a departure, below) or under a self-merged one's `merged` line"

**Location:** `skills/dev-cycle/SKILL.md:999-1003`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the Open points rules and the prompt; how to tell a pick from a criterion is left to the reader.
**Legibility-target:** the orchestrator, and the owner reading a merge entry

The Open points list already has the category: "a departure from the brief ... that the marker or the research doc ("the loop says ...") ... names". The bullet runs "first (before `--merge` or `--check` ...)", so the check comes before the merge.

**Evidence:** `skills/dev-cycle/SKILL.md:988-1003`, `:1027-1062`

---

## Claim 26: The remaining skill sentences: "An auto send-back's item, and a wrong brief's, is `auto@TIP12=redispatch`"; step 10's "Sent back for you: your stop at TIP was checked: FOUND ..."; the final-message clause

**Location:** `skills/dev-cycle/SKILL.md:1163`, `:1555-1560`, step 10's final message
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers consistency with steps 6 to 10; both kinds share one item form, so only the `7.` line tells step 10 which sentence to use.
**Legibility-target:** the orchestrator running step 10

Step 10 takes FOUND from "what that `7.` line says the check found", and step 7 requires that line to hold it. Step 8's queue count is not contradicted: it counts "those it sends back to a loop", and calls a stopped brief uncounted because it "waits on the user".

**Evidence:** `skills/dev-cycle/SKILL.md:968-969`, `:1172-1185`, `:1520-1637`

---

## Claim 27: The new tests fail on main's text and pass on the branch

**Location:** `test/scripts/build-loop-dispatch.bats:134`, `test/scripts/build-loop-orchestrator.bats:1860`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Each case fails at its first new-text assertion on main; the gate-run half of the second case pins existing behaviour and would pass on main's gate. Neither case runs `--land-cycle` or DISPATCHED 4.
**Legibility-target:** reviewers of acceptance criterion 6

E2 on main: the dispatch case prints `got: ... or a --check refusal you cannot fix within Paths:.`, and the orchestrator case prints `missing: - **blocked** or **stopped** (but for a wrong brief, next):`. On HEAD both are `ok`. Both whole suites pass (E3).

**Evidence:** `LOGS/new-main-dispatch.log`, `LOGS/new-main-orchestrator.log`, `LOGS/new-head-dispatch.log`, `LOGS/new-head-orchestrator.log`, `LOGS/full-dispatch.log`, `LOGS/full2-orch.log`

---

## Claim 28: Commit a0bbdf4a: "No gate code changes: --cycle-diff already accepts the edits."

**Location:** commit a0bbdf4a5c9e046692c02e0bf3401f036342b2dc
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sentence; the message's other statements match the diff, except that "It asks the owner only when ..." has the cap exception of Claim 23a.
**Legibility-target:** readers of git history, and the owner at merge

No gate logic changes, and `--cycle-diff` accepts the edits (E1). But both changed files are "gate code" in this repo's defined sense. The skill quotes GATE_CODE as `^scripts/(build-loop|cc-mod-check|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|...` (excerpt cut inside the pattern; read), so the merge entry's heading will be `merge-gate-`. The precise version is "No gate logic changes".

**Evidence:** `skills/dev-cycle/SKILL.md:936-937`, `LOGS/probe.log`

---

## Claim 29: Commit b7d45572: "A probe shows that --cycle-diff already accepts the edits, so no gate mode is added"; "rewrite the brief in place on the same branch while the motive still asks for work and a dispatch is left, else drop it"

**Location:** commit b7d455724bdd5e6b6787c2ba548ca57c905c268b
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe result and that the pick matches the doc's candidate 12; not the quality of the choice.
**Legibility-target:** readers of git history

The doc's candidate 12 reads "Rewrite in place while the motive still asks for work and a dispatch is left; else drop". E1 reproduces the probe.

**Evidence:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:72`, `LOGS/probe.log`

---

## Claims Requiring Attention

### Incorrect
- **Claim 12** (`docs/working/research-2026-12-25-loop-wrong-brief-stop.md:109`): the survivor list drops candidate 11 with no reason. By the matrix only a soft constraint counts against it, which step 4's drift check treats as a finding. List it as a survivor or give the hard reason. The pick does not change.

### Stale
- None.

### Mostly Accurate
- **Claim 23b** (`skills/dev-cycle/SKILL.md:968-987`): the owner-decision outcome overlaps "work is left" and "no work is left, or DISPATCHED is 4", with no order given. This one matters most.
- **Claim 23a** (`skills/dev-cycle/SKILL.md:987`): "the only case that asks the owner" overlooks the cap entry the same bullet names.
- **Claim 3** (`docs/working/research-2026-12-25-loop-wrong-brief-stop.md:12`): "Two other lines" should be three.
- **Claim 5** (`docs/working/research-2026-12-25-loop-wrong-brief-stop.md:15`): "once per tip" limits judging, not dispatching.
- **Claim 7a** (`docs/working/research-2026-12-25-loop-wrong-brief-stop.md:22`): an approved merge entry also calls `--merge`.
- **Claim 28** (commit a0bbdf4a): "No gate code changes" should be "No gate logic changes".

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion restated verbatim:** "a report in the code-fact-check skill's format, returned whole in your final message, with a verdict on every claim that carries weight."
- **Answered:** every item in the brief: steps 6, 7, 8 and 10 of the skill, the prompt, the header and comments, the research doc and its probe table (all five rows re-run, plus `--land-cycle`, the cap and the 120/121 limit), the two amended plan lines, both commit messages, and the new tests on main's text.
- **Out of scope:** code quality, whether the design choice is right, whether loops or the cycle will follow the prose, and the unchanged stop conditions. A self-merge brief's `--merge` on a stopped tip was not run.
- **Escalate:**
  1. Claim 23b bears on acceptance criterion 3: a first-match reading would rewrite or drop a brief that carries out an owner decision without asking.
  2. The research doc has no "For the dev cycle" section, which acceptance criterion 9 requires at its end, and its Task status still reads "in-progress". This is unfinished work, not a false claim.
  3. The brief's Status line is not yet `done` (criterion 10), as expected before the final change.
