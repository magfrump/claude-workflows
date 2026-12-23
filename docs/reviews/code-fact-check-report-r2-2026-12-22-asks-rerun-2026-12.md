# Code Fact-Check Report

**Commit:** 4547453a

**Repository:** /workspace/.worktrees/wt-2026-12-22-asks-rerun-2026-12 (HEAD 4547453a; counts at cd7435d0)
**Scope:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md` ("the doc"), the only file in `git diff main...HEAD -- docs/working/`. The branch's own review records were not read.
**Checked:** 2026-12-22 (runs 2026-12-23 01:11 to 01:19 UTC)
**Total claims checked:** 24 (claim 1 is split into 1a and 1b, counted as two)
**Summary:** 22 verified, 1 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

As the brief asks, the claims needing attention come first, then the Verified ones in document order. No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

**Provenance for every `executed` claim.** Working directory: the checkout above. Raw output is in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-asks-rerun-2026-12/fc3-r2/` ("S/"). The scratchpad is not permanent.

| Output | Command | Exit |
|---|---|---|
| S/a.out | `python3 S/a.py` (appendix A, extracted as printed) | 0 |
| S/aday.out | the same script with one-day windows | not recorded; full output present |
| S/b.out | `bash S/b.sh STEM TIP` (appendix B as printed) for all 26 merge entries; `free` lines for reports and research docs filtered out | per-run codes not recorded; 24 printed paths, 2 printed `check failed` |
| S/c.out | `python3 S/c.py` (appendix C, my implementation of the description) | 0 |
| S/counts.out | `scripts/questions.sh counts` for the window and for each day | 0 for the window run; per-day codes not recorded |
| S/scan.out | `scripts/approval-reask-scan.sh --since 2026-12-02` | 0 |
| S/sim.out | `bash S/sim.sh S` (the second watch's "forced" test applied to S/b.out) | 0 |

---

## Claim 1a: "Other `refused: review` lines do not count, because a self-merge loop would have named those files correctly."

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:430`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High on the mechanism, medium on how often it will matter
**Verification mode:** executed
**Scope:** Covers `docs/reviews/override-log.md`, the one shared, fixed-name review file these branches touch; does not show that any of the 26 entries is misclassified (none is), nor how often future branches will be.

The reason holds for per-review reports but not for the override log. No choice of name makes that file a brief's own. The floor accepts only an added file that carries the brief's stem:

```
# scripts/lib/dev-cycle-read.sh, last line of ownfile()
[[ "$3" == A && "$1" == docs/reviews/* && "$b" != */* && ( "$b" == "$2.md" || "$b" == *"-$2.md" ) ]]
```
(excerpt is the function's final test; the whole function was read)

Appendix B prints `refused: review docs/reviews/override-log.md` for Q-452, Q-469, Q-477, Q-486 and Q-487.

The doc contradicts itself here. Line 221 says of Q-469 that it "also changes the shared override log, which stays refused", and uses that to keep Q-469 out of candidate 2b+2c. Line 223 does the same for Q-486.

**Consequence for a later agent.**
- A branch whose only fixed refusal is an override-log row would be recorded `nothing forced`. That fires the watch and moves the roadmap Idea to Now, although the gate would have refused the branch as it stood.
- Declined findings are supposed to add such rows (`workflows/pr-prep.md:186`: "Append to `docs/reviews/override-log.md`").
- Counter-evidence: 0 of the 89 self-merge landings on main touched that file. So "a self-merge loop would have left it out" may be a defensible reason, but it is not the one given, and it would undercut lines 221 and 223.

**Suggested correction (either one):**
- Consistent with section 6.1: "The entry is `forced` if ... ; or if it says `refused: review docs/reviews/override-log.md`, a shared log no naming makes the brief's own. Other `refused: review` lines do not count, ..."
- If the log should not force: give the true reason ("self-merge loops leave the shared log alone: 0 of 89 landings touched it") and recount lines 221, 223 and 247. By the same logic 2b+2c becomes 3, and 2b+2c with 2e becomes 5 (Q-469 and Q-486 join).

**Evidence:** `scripts/lib/dev-cycle-read.sh` (`ownfile`, `floor`), the doc at :221, :223, :430, S/b.out

---

## Claim 1b: the second watch, followed literally over the window's 26 entries, fires on the unforced ones and not on forced ones

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:422-436`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 26 entries on today's main; does not cover entries whose only fixed refusal is the override log (claim 1a).

- 18 entries are not `merge-gate-`.
- **Forced, 9:** Q-452, Q-460, Q-469, Q-470, Q-471, Q-486 and Q-488 by a non-review word; Q-473 by the `workflows/` glob; Q-442 only by the brief-criteria clause (its brief says "Fix row A11", another unit's rubric).
- **`nothing forced`, 8:** Q-453, Q-464, Q-465, Q-466, Q-467, Q-480, Q-490, Q-491. None of their briefs gives a by-choice reason the rule accepts.
- **`cannot tell`, 1:** Q-468, because appendix B prints `check failed` for it now. The doc explains this at line 390. Its own diff, taken before its landing, touches only review files, its brief and its research doc, so a live reading would have said `nothing forced`.
- `scripts/build-loop.sh --settings` prints `policy self-merge set: ...`, as the check expects.

**Evidence:** S/sim.out, S/b.out

---

## Claim 2: "Command A, by `Opened:` date; landings as in 3.3."

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:81` (also :348)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which command yields the columns of the 3.2 table; every number in that table is itself correct.

Command A prints totals, merges, gate entries, one combined figure, and landings. It does not print the Re-dispatch, Real choice or Terminal columns separately:

```
# the doc, :371-372
print(a, b, "asks", len(w), "merge", len(m), "gate", ...,
      "other judgment", len(j) - len(m), "landings", len(l), ...
```
(excerpt ends inside the print call; the remainder, through :373, was read)

Someone rerunning the table from A cannot fill three of its columns. `scripts/questions.sh counts --since DAY --until DAY` gives them, and agrees with every row. This matters because the brief's criterion 7 says every number carries its command, and because the first watch asks for later reruns of section 3.

**Suggested correction:** "All, merge, gate and landings: command A. Re-dispatch, real choice and terminal: `scripts/questions.sh counts` with both dates set to the day."

**Evidence:** the doc at :81 and :348-374, S/aday.out, S/counts.out

---

## Verified claims

In this section, evidence statements are paraphrased — no quote available because each one summarises many rows of command output or many entries, unless a quotation is shown. "Not established" is the second half of each Scope line. All are High confidence unless marked.

| # | Location | Claim | Type | Mode | Scope: covers / not established | Evidence |
|---|---|---|---|---|---|---|
| 3 | :63-77 | 3.1 table, rates, answers and sittings | Behavioral | executed | All five rows and derived rates / why the load moved | S/a.out, S/counts.out. The 11-20 to 11-25 row (47, with 32 merges) is the November doc's own; today's counter gives 33 merges there. The doc says the row is November's |
| 4 | :79-94 | 3.2 numbers; no commits 12-11 to 12-13 or 12-16 to 12-20; 040's trigger met 12-01 to 12-03 | Behavioral | executed | Every cell / the command named for three columns (claim 2) | S/aday.out, S/counts.out, `git log` |
| 5 | :96-111 | 3.3 table; 0.84, 0.72, 0.65, 0.71; 22 of 26 landed; the four that did not; re-asks Q-468 to Q-480 and Q-483 to Q-487; Q-464 to Q-479 | Behavioral | executed | All ratios and the chain / cause of each conflict | S/a.out, S/scan.out, entry texts |
| 6 | :113-136 | 3.4 waits; every other blocking entry under 12 h; six counted; `Blocks:` 6/20, 4/36, 13/27, 26/26; four of six hold other work | Behavioral | executed | Times recomputed for Q-441 to Q-493; longest other wait about 10 h (Q-480) / "holds other work" is a reading, which the doc says | `git log -S`; `cycle-2026-12-21.md:218` names Q-486, Q-487, Q-491 |
| 7 | :138-148 | 3.5 "Why" table: 8, 3, 4, 2, 9 | Behavioral | executed | All 26, with Q-468 and Q-483 read by their later entries, as the doc says / floor verdicts on the day each brief was written | S/b.out. Q-452 also touches the override log and older reports; class unchanged |
| 8 | :150-161 | Quoted brief reasons; none of the twelve meets the bound; seven of nine filed before it merged | Behavioral | static | Each brief's first committed version against `skills/dev-cycle/SKILL.md` step 8 / whether another reader would agree on Q-471 | Q-480, the last of the seven, was filed 00:18; the bound merged 00:58:36 |
| 9 | :162-163 | Q-490's brief 12:57, install commit 13:22, Q-491's brief 15:37; nine briefs since, no slip | Reference | static | Author dates, policies, floor paths / exact install time (seen running by iteration 2026-12-15-2156 UTC) | caba75bb, 554c19a7, 259ad177; one brief on 12-15 (c6047f48), eight later; eight self-merge, one refused by the floor |
| 10 | :165 | 17, 37 and 9.3 | Behavioral | static | Arithmetic / how many would really have self-merged | 37/4 = 9.25 |
| 11 | :167-176 | 3.6 alternative readings | Behavioral | executed | All readings / none | Same data as claims 5 and 6 |
| 12 | :178-197 | Section 4 table and send-backs: five name a pick (Q-449, Q-459, Q-463, Q-479, Q-484); of the four answered, only Q-463 followed it | Behavioral | static | All eight entries read, with answers / that the restored full review caused the growth (tagged inferred) | Answers: Q-448 [1], Q-449 [3], Q-451 [2], Q-454 [1], Q-459 [3], Q-463 [1], Q-484 [2]; Q-479 open |
| 13 | :199-202 | Overlap with the single-live-option doc: 11 of 26, five of them among the nine; the line would not have stopped the slips | Reference | static | List and overlap / that doc's own judgments | Its table; it says "for a review brief `--check` prints no floor verdict" |
| 14 | :125, :202, :249 | Owner and proposal quotes ("double usage with a free reset", "Tokens are the constraint again"); Q-493 [3]; Q-384 [1] | Reference | static | Quotes exact / intent | `questions-archive.md:16530`, `git show 6d147331` |
| 15 | :212-236 | What each candidate would have removed, including 2b+2c = 2, 2e = 1, together 3; 1, 9, 17, 18, 20; scan `would-carry=0` | Behavioral | executed | Counts under the doc's rule that the override log stays refused / counts under the watch's different rule (claim 1a) | S/b.out, S/scan.out |
| 16 | :240-258 | Prune reasons: Q-323 [2] and Q-444 [2]; 17 against the owner in 3 of 4; 18 right in 3, wrong in 4 of 7; H1, H2, H4 and S lines | Behavioral | static | Facts cited / the ✓ and ~ marks, which are judgment | `docs/constraints.md`, `docs/dev-cycle.md` never-line paragraph |
| 17 | :288 | Rider rule as stated, and Idea [16]'s text does neither | Reference | static | Tests (a) and (b), both failed / (c) and (d), not needed | SKILL.md "Riders": "(a) says it rides with, or waits for, a unit"; "(b) calls its change one sentence, clause, line ... or a few lines"; `docs/roadmap.md:112` |
| 18 | :290, :444-448 | Idea "Check whether the fix discipline cut review passes" asks this and has not been run | Reference | static | Its text and position / outcome | `docs/roadmap.md:136`: "nothing has checked whether they did" |
| 19 | :296-310 | Section 8 back-test, all three rows; longest open three cycle days (Q-422, Q-424); Q-475 at three, Q-479 at two | Behavioral | executed | Seven digests / future digests | S/a.out, S/c.out |
| 20 | :376-392 | Appendix B runs; `check failed` for Q-468 and Q-483 for the reason given; an unknown tip prints `check failed`, exit 1 | Behavioral | executed | 26 real tips, landed and not, plus one bogus tip / other repos | S/b.out. A bogus tip also prints git's own errors to stderr |
| 21 | :407-412 | First watch: C, D1, D2 and T definitions, conditions 2 to 4, and the `git log -S` dating command | Behavioral | executed | Commands run on past digests; the dating command returns the right day (2026-12-22) for Q-493's sentence / a real firing | S/a.out, S/c.out |
| 22 | :22, :31-33, :285-286, :309, :414, :420 | What Q-381, Q-446 and Q-482 say; sections agree on condition numbers and on which watch does what | Reference | static | Watch texts and cross-references / whether the Q-482 variant "was tried in review": a diff of 9be64be4 to 4547453a confirms it was drafted and removed; the reasons are the author's | `docs/working/watching.md:275-297`, `:346` onward |
| 23 | :450 | The final message for the owner matches the body | Reference | static | Every figure / tone | Claims 5 to 12 |

**Notes on Verified claims (no change needed):**
- **Claim 22:** Q-482 would also miss Q-490 and Q-491 by date. Its window starts with the first record dated after the install (`cycle-2026-12-15.md:639`), and both `8.` lines are in the 12-15 record. The doc's wording reason is also true, and is the one that matters for later slips.
- **:57:** FP-153 is described as carried from November, but the printed command does match it (`fix:fix-the-denominator`).
- **:210:** called "the November doc's command", but November's pattern also ended with `|tip`.

---

## Claims Requiring Attention

### Incorrect
- **Claim 1a** (`docs/working/research-2026-12-22-asks-rerun-2026-12.md:430`): the second watch ignores every other `refused: review` line because "a self-merge loop would have named those files correctly". That is false for the shared `docs/reviews/override-log.md`, and it contradicts lines 221 and 223. Count that path as forced, or give the true reason and recount section 6.1.

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`docs/working/research-2026-12-22-asks-rerun-2026-12.md:81`): command A does not print the Re-dispatch, Real choice or Terminal columns. Name `scripts/questions.sh counts` per day for them.

### Unverifiable
- None.

---

## Goal-Alignment Note

- **Success criterion restated:** a report in the code-fact-check format on the one research doc, returned whole, so that the doc can be trusted on main.
- **Answered:** all six weighted areas. The tables, derived ratios, waits, re-ask chain, eight re-dispatch asks, candidate counts, quotes and drafted commands hold. The result ("no change") does not depend on either finding. Claim 1a should be fixed before the watch is filed, because a later agent will follow that text literally.
- **Out of scope:** whether "no change" is the right pick, the quality of the design pass, and the branch's own review records (not read, as instructed).
- **Escalate:** nothing for the owner. The author has one choice in claim 1a: count the override log as forcing (one clause), or not (a recount of 6.1).
- **Decisions I made:**
  - Rated claim 1a Incorrect although no entry in the window is misread, because its stated reason is refuted by the floor's code and the text steers later readings.
  - Extracted appendices A and B as printed, and wrote my own script for C from its description.
  - Did not update `docs/reviews/hallucination-patterns.md`: the checkout is read-only for this task, and claim 1a is a wrong reason, not an invented symbol.
  - No process I started is still running.
