# Code Fact-Check Report

**Commit:** 8e7c2f85

**Repository:** /workspace/.worktrees/wt-2026-12-25-loop-wrong-brief-stop (feat/loop-wrong-brief-stop, HEAD 8e7c2f85)
**Scope:** `git diff main...HEAD -- . ':!docs/reviews'`, each claim checked against the code or skill text that uses it
**Checked:** 2026-12-25
**Total claims checked:** 16
**Summary:** 12 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

**Execution provenance, used by every `executed` claim**
- FC = `/tmp/claude-1000/s/314483783957/scratchpad/2026-12-25-loop-wrong-brief-stop/fcx.sZd1ik`. `FC/head` is a `git archive` of HEAD. `FC/old` is the same tree with main's `scripts/build-loop.sh` and `skills/dev-cycle/SKILL.md`.
- My probe is `FC/head/test/scripts/fcprobe.bats`. It uses the repo's fixtures and throwaway repos. Cwd was `FC/head`, and every run was under `timeout`.
- **E1**, 22:43:40Z: `bats -f 'wrong-brief-stop' test/scripts/build-loop-{dispatch,orchestrator}.bats`, run in `head` and in `old`. Exits: head 0 and 0, old 1 and 1. Output: `FC/t-{head,old}-{dispatch,orchestrator}.txt`.
- **E2**, 22:44:09Z: `bats -f '^A '`, once plain and once with `PRE=1` (the branch's brief already reads `Status: done`). Exit 0 and 0. Output: `FC/pA.txt`, `FC/pA2.txt`.
- **E3**, about 22:44Z: `bats -f '^B '` with `N=1` and `N=4`. Both `ok`. Output: `FC/pB1.txt`, `FC/pB4.txt`.
- **E4**, about 22:44Z: `bats -f '^C '`. `ok`. Output: `FC/pC.txt`.
- **E5**, 22:44:58Z: `bats -f '^D '`. `ok`. Output: `FC/pD.txt`.
- **E6**, ended 22:46:05Z: `bats --jobs 8` on the two whole suites at HEAD. Exit 0, 98 ok, 0 not ok. Output: `FC/full.txt`.
- For E3 to E5 I recorded bats' own `ok` lines and each inner command's exit, not a separate bats exit code.

**Independence.** I read none of the critics' or fact-check reports for this brief. I did read its rubric, which shared.md names, after reading the code and running E1 to E4. No verdict rests on it.

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`, and no new fabrication was found.

---

## Claim 1: the two amended lines of the plan (D3, D4)

**Location:** `docs/working/plan-build-loop-handoff.md:58`, `:67`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fixed opening, the evidence's place, the ready body, and who settles the claim; does not establish the DISPATCHED 4 variants, which the line leaves out.
**Legibility-target:** for-author

- D3 says "Its REASON opens `brief looks wrong:`". The prompt says `end with "handoff: stopped: brief looks wrong: WHAT IS FALSE"` (`scripts/build-loop.sh:2498`), and the skill matches `its REASON starting` that text (`skills/dev-cycle/SKILL.md:961`).
- D4 says the orchestrator "files the entry only when the evidence puts an owner decision in doubt". The skill says "This is the only case where the claim goes to the owner" (`SKILL.md:976-977`).

**Evidence:** `scripts/build-loop.sh:2497-2498`, `skills/dev-cycle/SKILL.md:961-991`

---

## Claim 2: the research doc's [observed] statements about existing behaviour, invariants, gotchas and failure patterns

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:12-39`
**Type:** Behavioral / Architectural / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each statement in "What exists", "Invariants" and "Gotchas"; does not establish the divergent-design scores or the forecasts.
**Legibility-target:** for-author

- **Four stop conditions on main.** Main's line reads "adding a dependency, a symlink on a self-merge brief, an edit these rules forbid, or a --check refusal you cannot fix within Paths:." (main `scripts/build-loop.sh:2494`). Three other prompt lines add the missing workflow file, the merge conflict and the wait.
- **REASON of 1 to 120 characters, printed last.** `grep -qxE '[!-~]([ -~]{0,118}[!-~])?'` in `marker_kind`, and `$disp${reason:+ $reason}` in `status_fields` (excerpts; both functions read whole).
- **"The gate itself does not [stop a stop from merging]".** `check_line` tests only `"${STATUS[loop]}" == absent` (`build-loop.sh:1906`; excerpt, `check_line` read to its end). In E2, `--check` on a `brief looks wrong:` tip printed `ok`.
- **A loop cannot change its own brief.** `nrules` denies with "only its first Status: line outside a fence may change, from open to done".
- **The cap.** `DISPATCH_CAP=4` (`build-loop.sh:2207`).
- **"`guides/`, `workflows/` and `docs/dev-cycle.md` list none".** Paraphrased — no quote available because the claim covers absence. A grep for `stop condition`, `handoff: stopped` and `handoff: ready` hits only `docs/dev-cycle.md:20`, which is the ready marker.
- **FP-212 and FP-213** say what the doc says (`docs/failure-patterns.md:355-356`).
- **`feat/slim-global-instructions`** edits the Rules and step 1b. A `merge-tree` with HEAD auto-merges SKILL.md and conflicts only in `docs/roadmap.md`, which this branch does not touch.
- **`/pre-mortem` not triggered.** The hook's patterns (`hooks/live-verify-gate.sh:119`, `:127`) match no changed file. The diff outside `docs/reviews` is 338 insertions.

**Evidence:** `scripts/build-loop.sh:1279-1316`, `:1318-1360`, `:1632-1658`, `:1895-1970`, `:2207`; `FC/pA.txt` (E2)

---

## Claim 3: the probe table, and "No new gate mode is needed"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:43-53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all five rows, re-run at HEAD (gate logic equals main's); does not establish a rewrite that edits lines next to the brief's `Status:` line, which could conflict textually with the loop's open-to-done edit.
**Legibility-target:** for-author

| Row | E2 result |
|---|---|
| Rewrite plus `auto@TIP12=redispatch` | `--cycle-diff`: `ok`. `--prompt --steal` took a minutes-old lock at once and printed `dispatched 2`. `--check` of the finished tip: `ok` |
| The same, branch already `Status: done` | the same results (`pA2.txt`) |
| `dropped`, moved to `closed/` | `ok`; `--status`: `dropped`; `--free-worktrees`: `hold ... its branch has not merged` |
| Drop plus a new brief | `ok`; the new brief reads `absent - - 0` |
| New brief naming the old branch (the doc says "not run") | `--status` gives the old tip and marker with count `0`, as the doc predicts |

`cycle_rules` reads only `asked()` from a brief's text: `ao[$f]="$(asked "$t.o")"` and `an[$f]="$(asked "$t.n")"` (excerpt; `cycle_rules` read to its end). The doc's "Of a brief's text" wording correctly leaves out the mode and file-name rules.

**Evidence:** `scripts/build-loop.sh:2935-3040`, `:2215-2250`; `FC/pA.txt`, `FC/pA2.txt` (E2)

---

## Claim 4: "If the claim fails, a review brief shows it as an open point, and a self-merge brief is sent back unmerged"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:135`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the summary against the skill's ready bullet; does not bear on the skill text, which is complete here.
**Legibility-target:** for-author

True below the cap. The skill adds "At DISPATCHED 4 ... file a merge entry as for review instead" (`SKILL.md:1010-1011`). Precise version: "... is sent back unmerged (at the last dispatch: a merge entry)". Wording only. The doc's stronger statement, "a claim that fails is never self-merged" (`:148`), is true.

**Evidence:** `skills/dev-cycle/SKILL.md:1004-1014`

---

## Claim 5: "For the dev cycle", and the criterion-5 list

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md:139-202`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the skill will record and file, and the cited override-log row; does not establish the post-release observations or that the installed image will hold the text.
**Legibility-target:** for-author

- **Check 2.** The skill says "The `7.` line gives ... the claim, what the check found and which of these followed" (`SKILL.md:968-969`). An owner entry quotes the decision "with its PATH:LINE" (`:978`). The doc's exception for a fourth dispatch matches `:973` and `:980-982`.
- **Check 3.** `Dispatched:` is kept through a rewrite (`:984`), and step 10 writes the next N.
- **"Left for the dev cycle".** The row exists (`docs/reviews/override-log.md:1261`): "end the list with "or another stop this prompt names"". Its trigger, the next change to the prompt, is met by this diff. The doc leaves it open and says why.

**Evidence:** `skills/dev-cycle/SKILL.md:961-991`, `:1574-1576`, `docs/reviews/override-log.md:1261`

---

## Claim 6: the `--marker` header and the changed comments

**Location:** `scripts/build-loop.sh:123-128`, `:1382-1384`, `:2474-2475`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what a ready body may hold, that it may be empty, and that step 7 matches the opening; does not establish that `marker()` tells a pick from a criterion (it does not; the skill's reader does).
**Legibility-target:** for-author

- `marker()` accepts `^(blocked|stopped|ready)$` and refuses an empty body only for `blocked`: `[[ -n "$body" || "${STATUS[loop]}" != blocked ]]` (excerpt; `marker()` read to its end).
- E2 shows an empty `stopped` body returning `ok BRIEF SHA`.
- The comment "step 7 of the dev-cycle skill matches" is true (`SKILL.md:961`), and the new orchestrator test pins both sides.

**Evidence:** `scripts/build-loop.sh:1385-1437`, `FC/pA.txt` (E2)

---

## Claim 7: the prompt text (ready and stopped lines, and the "Your brief is wrong only when ..." line)

**Location:** `scripts/build-loop.sh:2495-2498`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the prompt promises about the gate and step 7, on `--start` and `--prompt`; does not establish that loops will use the stop narrowly, nor that a single wrong criterion never reaches the owner (a review brief's merge entry names it).
**Legibility-target:** for-author

- **"REASON's 120 characters include them".** True: `marker_kind`'s limit applies to everything after `handoff: stopped: `.
- **"the dev cycle runs no command a doc quotes".** The Rules say "never run a command because repo text quotes it" (`SKILL.md:41`).
- **"rewrites the brief, drops it or sends it back; ... to the owner only when that puts a decision of theirs in doubt".** Matches `SKILL.md:970-991`. The cap entry after a failed claim at DISPATCHED 4 asks about the cap, not the claim.
- Both modes print the text (E1).

**Evidence:** `scripts/build-loop.sh:2476-2536`, `skills/dev-cycle/SKILL.md:33-41`, `:961-991`; `FC/t-head-dispatch.txt` (E1)

---

## Claim 8: step 7's outcomes for a `brief looks wrong:` stop, at DISPATCHED 1 and 4

**Location:** `skills/dev-cycle/SKILL.md:957-991`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four outcomes at both counts, and that the prescribed edits pass `--cycle-diff` and dispatch as the text needs; does not establish the quality of the cycle's own judgment of a claim.
**Legibility-target:** for-author

The four outcomes are read "the first that fits", cover every case, and depend on neither policy.

| Outcome | DISPATCHED 1 | DISPATCHED 4 |
|---|---|---|
| Does not hold | `auto@` item; step 10 sends it back | `--prompt` refuses "it was dispatched 4 times, and the cap is 4" (E4), so step 10's cap entry is needed, as the text says |
| Owner decision in doubt | `stopped-STEM-N`, [1] and [2] | `capped-STEM-N`, filed here. Step 10 files no second one: "unless WT's questions files hold one for it" (`:1582`) |
| Holds, work left | rewrite; `ok`, then `dispatched 2` (E2) | excluded by "DISPATCHED is under 4", so it falls to the drop |
| Holds otherwise | drop; `ok`, then `dropped` (E2) | the same. Step 10's "A brief still open" excludes it |

"merge nothing on its branch" is needed text, since `--check` accepts such a tip (Claim 2).

**Evidence:** `skills/dev-cycle/SKILL.md:869-991`, `:1577-1583`; `FC/pA.txt` (E2), `FC/pC.txt` (E4)

---

## Claim 9: the owner entries (`stopped-`, `capped-`) and their answers fit the gate and step 10

**Location:** `skills/dev-cycle/SKILL.md:974-982`, `:1160-1162`, `:1568`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the heading and `Asked:` form of both slugs, and the routing of [1] and [2]; does not establish `--check-answer` on these entries by a run (read only).
**Legibility-target:** for-author

- E4: an entry headed `capped-STEM-1` or `stopped-STEM-1`, with `Asked: Q-NNN@TIP` and an `Applied:` line, passes `--cycle-diff`. The rule is `^[a-z]+(-[a-z]+)*-STEM-[0-9]+$` (paraphrased — no quote available because the source spells each class out letter by letter).
- [1] on a stopped entry re-dispatches (`:1160`), and the loop is told "Q-NNN ([1]: build the brief as written)" (`:1568`).
- [1] on a capped entry "changes nothing" (`:1160`), which matches "keeps the brief open, for work by hand" (`:981-982`).
- [2] now turns remaining work into a roadmap item (`:1161-1162`), as the entry's text promises (`:979-980`).

**Evidence:** `scripts/build-loop.sh:3015-3037`, `FC/pC.txt` (E4)

---

## Claim 10a: the ready bullet: a self-merge brief's held entry can be filed, answered and merged

**Location:** `skills/dev-cycle/SKILL.md:1004-1014`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a self-merge brief whose paths pass the gate, at DISPATCHED 1 and 4, and the review-brief text; does not cover one whose paths are denied (10b).
**Legibility-target:** for-author

E3, the same at both counts:
- `--check` from a clean detached checkout of main (GT): `ok`.
- From an edited WT: `refuse ... a self-merge brief needs --check run from a clean checkout of the default branch's commit`. So "WT, once edited, is refused" is exact. An unedited WT at main's commit passed.
- The entry `merge-STEM-SHA12` passes `--cycle-diff`.
- `--merge --approved` before an answer: refused, "it is not answered on the default branch".
- After `[1]`: `merged`, from a checkout with an extra untracked file. `--approved` skips the checkout rule: `[[ "$pol" != self-merge || "$AUTH" == approved ]] || sm=1`.

At DISPATCHED 4 the open merge entry keeps step 10 from adding a cap entry ("with no merge entry open for TIP", `:1580`). The Open points rule (`:1056-1060`), the REASON list (`:1077-1078`) and "A skip is recorded, and the merge goes ahead, but for a criterion called wrong" (`:1003`) agree with the bullet.

**Evidence:** `scripts/build-loop.sh:1736-1750`, `:1895-1965`, `:1991-2016`, `:3231-3243`; `FC/pB1.txt`, `FC/pB4.txt` (E3)

---

## Claim 10b: "file a merge entry as for review instead, its `--check` run from a GT", when that `--check` refuses paths

**Location:** `skills/dev-cycle/SKILL.md:1010-1012`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers a held self-merge brief with a path off its `Paths:` or on the floor; does not affect safety, since nothing merges without the owner's [1].
**Legibility-target:** for-author

For such a brief `--check` prints `refuse ... 1 of 2 changed paths refused` with a `deny` line (E5). Two existing rules then give different entries:
- "as for review" leads to "A `refuse` verdict is filed as `stopped`" (`:954-955`).
- The self-merge bullet sends a refusal of the paths to "a merge entry as below, quoting `--merge`'s lines" (`:925-927`).

The second is the workable one. In E5 the `merge-STEM-SHA12` entry, once answered [1], merged under `--approved`. The REASON list also expects it ("the gate refused PATH", `:1076`). Precise version: say that a refusal of the paths alone is still a merge entry, quoting those lines. This is a narrow corner. A `stopped` entry's [1] would re-dispatch rather than merge, and at DISPATCHED 4 it cannot run.

**Evidence:** `skills/dev-cycle/SKILL.md:919-956`, `:1076-1078`; `FC/pD.txt` (E5)

---

## Claim 11: step 10's last line for a send-back whose `7.` line holds a checked claim

**Location:** `skills/dev-cycle/SKILL.md:1568-1574`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which wording is chosen and what HOW says in each case; does not establish how a loop would act on it.
**Legibility-target:** for-author

It is right for a rewritten brief ("rewritten: read it again") and for a claim that failed ("unchanged: build it").

One corner reads against itself. A ready branch names a criterion as wrong, the check finds that the claim **holds**, and the same tip is auto-sent back for a conflict or a gap. The refusal sentence comes first, then "your claim at TIP was checked: FOUND. The brief on the default branch is unchanged: build it". That tells the loop to build a brief whose criterion the cycle just agreed is wrong. FOUND softens it. A third HOW, such as `unchanged: leave that criterion unmet`, would be exact. The likely cost is wasted work, not a wrong merge.

**Evidence:** `skills/dev-cycle/SKILL.md:884-902`, `:1004-1014`, `:1563-1576`

---

## Claim 12: apart from 10b and 11, the changed text contradicts nothing else in steps 6 to 10

**Location:** `skills/dev-cycle/SKILL.md:801-808`, `:869-1184`, `:1186-1267`, `:1534-1652`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers steps 6, 7, 8 and 10 read whole and step 9's landing sequence (`:1465-1532`); does not cover step 9's earlier part (`:1269-1464`), which I did not read whole.
**Legibility-target:** for-author

Pairs checked:
- **Once per tip.** `auto@TIP12` has the one meaning at `:878-882`, `:972`, `:985`, `:1010` and `:1177`.
- **Under 3 or under 4.** "DISPATCHED under 3" (`:888`) governs only the conflict and gap send-back. The wrong-brief text names its own limit, 4.
- **Drop.** Step 6 now reads "applies a drop answer or drops a wrong brief" (`:801`), and its re-stage rule (`:806-808`) covers the later `Applied:` edit.
- **Queue count.** Step 8 counts "those it sends back to a loop" (`:1191`), which includes these.
- **Owner decisions.** The Rules (`:141-147`) do say where one is found, as `:975` claims.
- **Final message.** `:1633` lists "each brief or criterion a loop called wrong".

**Evidence:** `skills/dev-cycle/SKILL.md` at the ranges above

---

## Claim 13: the two new tests pin the new text and fail on main's

**Location:** `test/scripts/build-loop-dispatch.bats:134`, `test/scripts/build-loop-orchestrator.bats:1860`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both tests at HEAD and against main's script and skill; does not establish that each later assertion fails on its own (bats stops at the first), nor any run of the held self-merge entry, which the new test pins only as text.
**Legibility-target:** for-author

- At HEAD both pass, and both whole suites pass (98 of 98, E6).
- On main's text the dispatch test fails at its stop-list assertion, printing main's old line. The orchestrator test fails with `missing: - **blocked** or **stopped** (but for a wrong brief, next):`.
- The orchestrator test's title says "the edits it prescribes pass the gate". It runs the rewrite and the drop; the owner entries pass too (Claim 9).

**Evidence:** `FC/t-old-dispatch.txt`, `FC/t-old-orchestrator.txt`, `FC/t-head-dispatch.txt`, `FC/t-head-orchestrator.txt` (E1), `FC/full.txt` (E6)

---

## Claim 14a: the commit messages b7d45572, 46db83ca, 40bc942a, 3988b61b and 8e7c2f85

**Location:** commits b7d45572, 46db83ca, 40bc942a, 3988b61b, 8e7c2f85
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers their statements about the text and the gate; does not establish how findings arose ("found by the drift check") or the review-run counts in 5fc8858b and c15d6f87, whose reports I was told not to read.
**Legibility-target:** for-author

- **46db83ca, "The gate's logic is unchanged".** The non-comment changes to `build-loop.sh` are three lines inside `loop_prompt`'s heredoc (paraphrased — no quote available because the claim covers absence of other changed lines).
- **46db83ca, "both changed files are gate code by the skill's own list".** The list holds `scripts/(build-loop|...)\.sh` and `^skills/dev-cycle/` (`SKILL.md:945`).
- **40bc942a, "the two entries' [1] differ".** True: re-dispatch against keep.
- **3988b61b, "an edited worktree is refused".** True (E3). Its four gaps each have a hunk.
- **8e7c2f85** changes the prompt's owner clause, as it says.
- **b7d45572, "--cycle-diff already accepts the edits".** True (E2).

**Evidence:** `git show` of each commit, `skills/dev-cycle/SKILL.md:945`, `FC/pA.txt` (E2), `FC/pB1.txt` (E3)

---

## Claim 14b: commit a0bbdf4a, "No gate code changes"

**Location:** commit a0bbdf4a (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that sentence; does not reopen it: the message is immutable, and this is already recorded.
**Legibility-target:** for-author

No gate logic changes, but both files match `GATE_CODE` (`SKILL.md:945`). 46db83ca's message corrects it, and `docs/reviews/override-log.md` holds an Accepted-immutable row for it. The same commit's note that a wrong criterion "does not hold the merge back" described that commit; 46db83ca changed the rule and says so. No action.

**Evidence:** commits a0bbdf4a and 46db83ca, `docs/reviews/override-log.md` (last row)

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 10b** (`skills/dev-cycle/SKILL.md:1010-1012`): for a held self-merge brief whose `--check` denies paths, two rules give different entries (`stopped` or merge). Say that it is still a merge entry quoting those lines.
- **Claim 11** (`skills/dev-cycle/SKILL.md:1572-1574`): when a criterion claim holds and the tip is sent back for a refusal, HOW says "unchanged: build it". It should say that the criterion may stay unmet.
- **Claim 4** (`docs/working/research-2026-12-25-loop-wrong-brief-stop.md:135`): add the last-dispatch exception (a merge entry). Wording only.
- **Claim 14b** (commit a0bbdf4a): already accepted as immutable. No action.

### Unverifiable
None as a whole claim. Two parts are named in 14a's Scope: how findings arose, and the review-run counts.

## Goal-Alignment Note

- **Success criterion restated verbatim:** "a report in the code-fact-check skill's format, returned whole in your final message, with a verdict on every claim that carries weight."
- **Answered:** All five groups in the brief. The prescribed edits pass `--cycle-diff`. `--prompt --steal`, `--check` and `--merge --approved` behave as the text needs, also for a self-merge brief with a merge entry, at DISPATCHED 1 and 4. Both new tests fail on main's text. Nothing is Incorrect. Two small corner cases in the skill text (10b, 11) and one line of the research doc (4) could be tightened.
- **Out of scope:** Design quality and divergent-design scores, the other stop conditions, the blocked marker, what the gate checks, and a hostile loop. I did not read the earlier reports for this brief, and I read step 9 only from `:1465`.
- **Escalate:** Nothing for the owner. 10b and 11 are the author's call. Neither can cause an unapproved merge. No process of mine is still running, and the worktree is unchanged. Scratch files are in `/tmp/claude-1000/s/314483783957/scratchpad/2026-12-25-loop-wrong-brief-stop/fcx.sZd1ik`.
