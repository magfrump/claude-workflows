# Code Fact-Check Report

**Commit:** bbf646dc

**Repository:** /workspace/.worktrees/wt-2026-12-22-asks-rerun-2026-12 (branch tip bbf646dc)
**Scope:** `git diff main...HEAD -- docs/working/`, one file: docs/working/research-2026-12-22-asks-rerun-2026-12.md ("the doc"). Data read at cd7435d0.
**Checked:** 2026-12-22, 16:54 to 17:01 -0800
**Total claims checked:** 20
**Summary:** 18 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

I did not read this loop's own review records. I read the hallucination-pattern log only as shortened entries, and no claim here resembles one.

**Provenance for "executed" claims.** The working directory was the checkout above, with my scripts and outputs in `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-asks-rerun-2026-12/fc2-r3/` (called S below).

| Command | Output | Exit |
|---|---|---|
| `python3 S/A.py` (appendix A, extracted verbatim) | S/A.out | 0 |
| `scripts/questions.sh counts --since D1 --until D2`, eight windows | S/counts.out | not recorded; each printed its full table |
| `python3 S/B.py`, then `bash S/floor.sh S` (appendix B) | S/B.out, S/floor.out | floor.sh 0; B.py not recorded, all 26 entries printed |
| `bash S/f2.sh` (the drafted `floor` line, per path) | S/f2.out | 0 per path at the root; 1 outside it |
| `python3 S/C.py` (appendix C), `python3 S/wait.py` (waits) | terminal only, no log file; the scripts are kept in S | not recorded |

---

# Claims needing a change

## Claim 1: "list the paths its acceptance criteria tell the loop to change, leaving out paths it only reads, cites or puts out of scope, and the brief's own working docs and review files … every path free and matched by no glob: the brief fires this watch"

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:409-411`
**Legibility-target:** the dev-cycle agent that reads watch Q-482 at step 3
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium. The `floor` result is certain; whether "own working docs" includes the brief file is a matter of reading.
**Verification mode:** executed
**Scope:** Covers what the drafted test returns for the briefs of Q-490 and Q-491 and the nine later ones. Does not establish how an agent would settle the ambiguity.

The exclusion list does not name the brief file itself, and every brief's criteria tell the loop to change it. Both slip briefs end their criteria with: "In the change that merges this work, change this brief's status line from open to done." (first committed versions, caba75bb and 259ad177).

`floor` refuses that path. From S/f2.out:

```
docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md refused: cycle
hooks/guard-trusted-writes.py free
test/hooks/guard-trusted-writes.bats free
guides/bare-host-hook-wiring.md free
devcontainer-config/init-firewall.sh free
devcontainer-config/egress/android.txt free
```

- **Strict reading:** "every path free" is never true for any brief. The amended watch could not fire, not even on Q-490 or Q-491, and would close as clean. That is the failure the amendment is meant to prevent.
- **Why the strict reading is plausible:** the gate's own comment on `ownfile` defines a brief's working docs without the brief: "its working docs, docs/working/{research,plan,checkpoint,handoff,test-strategy}-STEM.md" (`scripts/lib/dev-cycle-read.sh`, comment above `ownfile`).
- **The doc makes this exception elsewhere:** appendix B says "except the brief itself" (line 376).
- **With the brief left out, the test works:** Q-490's and Q-491's briefs match. None of the nine later ones does. Eight are `Policy: self-merge`. The ninth, 2026-12-22-override-log-silent-skips, names three refused paths: `skills/code-review/SKILL.md` (instr), and `docs/decisions/log.md` and `docs/failure-patterns.md` (both record).

**Suggested correction (line 409):** "… or puts out of scope, the brief file itself (its status line), and the brief's own working docs and review files."

**Evidence:** S/f2.out; `scripts/lib/dev-cycle-read.sh:1091-1108` (`floor`, read whole) and `truthrule`, `ownfile`; the doc at `:376`

---

## Claim 2: "the cycle lets an Idea ride with another unit only if it is a few lines and no open watch names it, and [16] is neither"

**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:288`
**Legibility-target:** a later agent asking why [16] was not bundled with the `Open points` line
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rider tests in step 8 and whether [16] passes them. Does not establish how large a build of [16] would be.

The conclusion holds: [16] cannot ride. One of the two stated reasons is not true yet.

- The rule needs an Idea that "(b) calls its change one sentence, clause, line, field or table row, or a few lines" and "is named by no open entry or watch" (`skills/dev-cycle/SKILL.md`, **Riders**, about :1136-1144).
- [16] fails (b).
- No open watch names it today: a search for "nothing forces" in `docs/working/watching.md` and `docs/working/questions.md` finds nothing. The reference runs the other way, because the Idea's own text names Q-482 (`docs/roadmap.md:112`). A watch will name it only once this doc's Q-482 lines are filed.
- The doc leaves out a stronger reason, test (a): the Idea's "own text … says it rides with, or waits for, a unit". This one says no such thing.

**Suggested correction:** "… only if its own text says it rides with such a unit, its change is a few lines and no open watch names it. [16] says neither of the first two, and the amended Q-482 will name it."

**Evidence:** `skills/dev-cycle/SKILL.md:1136-1150`, `docs/roadmap.md:112`

---

# Verified claims

Findings here are paraphrased, with no quote available because each covers many entries or a command's whole output.

**Claim 3: tables 3.1 and 3.2.** `:67-94` · Target: owner, next rerun · Configuration · **Verified**, High, executed.
- Every row matches, including per-day and per-cycle-day rates, gate splits, answers (23/22, 10/4, 6/2), 11 sittings on 3 dates, landings per day, and 12, 13 and 11 asks on 12-01 to 12-03.
- Scope: covers the counts; does not establish that a cycle day is the right denominator.
- Evidence: S/A.out, S/counts.out.
- Note: today's counter gives 33 merge entries for 11-20 to 11-25, against November's 32. The doc correctly labels that row as November's own.

**Claim 4: table 3.3.** `:100-111` · Target: owner · Configuration · **Verified**, High, executed.
- Ratios and shares match, as do 49 and 28 at 16480344. 22 of the 26 led to a landing.
- The re-ask chain holds: Q-468 to Q-480, Q-483 to Q-487, Q-464 to Q-479. The cycle records show the conflict refusals.
- Scope: covers entries and landings; does not establish why the cycle stopped.
- Evidence: S/A.out, S/B.out, `docs/working/cycles/cycle-2026-12-14.md:805`, `cycle-2026-12-15.md:22,599`.

**Claim 5: waits and `Blocks:` lines.** `:115-136` · Target: owner · Behavioral · **Verified**, High, executed.
- Q-453 waited 111.2 h and Q-454 110.0 h. The five merges were filed 14:18 to 16:20, landed 12-21 19:51 and were archived 12-22 13:57. The longest other blocking wait is 10.3 h (Q-480).
- 6/20, 4/36, 13/27 and 26/26 match. Line 218 of `cycle-2026-12-21.md` holds the pre-filter fix on Q-486, the Gradle note on Q-491 and the `Open points` line on Q-487.
- Scope: covers times and lines; "holds other work" stays a reader's judgment.
- Evidence: S/wait.py, S/A.out, `docs/working/cycles/cycle-2026-12-21.md:218`.

**Claim 6: why each of the 26 reached the owner, and the nine with no path rule.** `:140-148` · Target: owner, next rerun · Behavioral · **Verified**, High, executed.
- The 8, 3, 4, 2 and 9 split reproduces entry by entry.
- Scope: covers `floor` as it stands today plus `workflows/`; does not re-run the `floor` in force on each filing day.
- Evidence: S/floor.out.

**Claim 7: the quoted brief reasons, and none of the twelve meets the bound.** `:150-160` · Target: owner · Reference · **Verified**, High, static.
- Every quote matches the briefs' first committed versions. Q-453's brief has a bare `Policy: review`.
- Seven of the nine predate aea56a73 (Q-480 was filed 00:18, the bound merged 00:58).
- Scope: covers the stated reasons; "none meets it" is a judgment I share.
- Evidence: briefs at their adding commits; `skills/dev-cycle/SKILL.md:1114-1134`.

**Claim 8: overwritten shared reports.** `:161` · Target: next rerun · Behavioral · **Verified**, High, executed.
- Q-464 and Q-466 each modify five. Q-468 modifies two, measured from its original base.
- Scope: covers the diffs at the filed tips; does not run a self-merge.
- Evidence: S/paths-Q-464, S/paths-Q-466.

**Claim 9: slip timings, and "nine briefs, no slip".** `:162-163` · Target: dev cycle · Reference · **Verified**, High, static.
- 12:57:27, 13:22:14 and 15:37:12 match, and the installed image was 554c19a7.
- The nine are one on 12-15 and eight on 12-21 and 12-22; eight are self-merge. The two on like files are auto-approve-narrowing (`hooks/`) and cc-mod-check-build (`devcontainer-config/Dockerfile`).
- Scope: covers briefs added up to cd7435d0.
- Evidence: `git log --diff-filter=A`, `docs/working/cycles/cycle-2026-12-15.md:635`.

**Claim 10: the bound's worth, and table 3.6.** `:165-176` · Target: owner · Configuration · **Verified**, High, executed.
- 17, 37 and 9.3 follow; the alternative readings hold.
- Scope: a ceiling, as the doc says.
- Evidence: S/A.out.

**Claim 11: the kinds table and the eight send-backs.** `:182-195` · Target: owner · Reference · **Verified**, High, static.
- November's columns match its section 4, with "Other" split 6 and 3 as listed there.
- A pick is named on Q-449, Q-459, Q-463, Q-479 and Q-484, and on none of Q-448, Q-451 or Q-454. Answers are [3], [3], [1], open and [2], so one followed and three overruled.
- Scope: covers picks and answers; the Q-384 cause is marked inferred.
- Evidence: `docs/working/questions-archive.md:14061-15965`.

**Claim 12: section 5, the overlap with the single-live-option doc.** `:199-202` · Target: owner · Reference · **Verified**, High, static.
- That doc's 11 are Q-441, 442, 445, 460, 465, 466, 467, 469, 480, 486 and 491. The five named are the overlap; path rules hold the other six.
- Scope: covers the overlap, not whether 11 is right.
- Evidence: that doc's entries table.
- Note, optional: `docs/roadmap.md:544` records a second reader's count of 10, because Q-467 gave a reason of its own. On that count the overlap is four of ten. A clause would help a later rerun.

**Claim 13: what each candidate would have removed.** `:216-234` · Target: owner, next rerun · Behavioral · **Verified**, High, executed.
- 2b+2c gives 2 (Q-470, Q-488). 2e gives 1 (Q-473). Together they give 3, because Q-486 also changes the override log, Q-460 a decision record and Q-471 `CLAUDE.md`. Q-469 also changes the override log.
- 2d gives 0: Q-442's brief came from the cycle's own step 4, not from the owner.
- Candidates 1, 8, 9, 16, 17, 18 and 20 also check. The approval scan prints `would-carry=0`.
- Scope: covers this window's branches as built.
- Evidence: S/floor.out; `scripts/approval-reask-scan.sh --since 2026-12-02`.

**Claim 14: owner answers and quotes.** `:35, :125, :246, :281` · Target: owner · Reference · **Verified**, High, static.
- Q-323 [2], Q-384 [1], Q-444 [2], Q-477 [1] and Q-493 [3], and both quotes, match. Q-477 says "the unit you asked for by hand".
- Scope: covers the wording; the motives drawn from it are the doc's inference.
- Evidence: `docs/working/questions-archive.md:16530`, commit 6d147331.

**Claim 15: the back-test table.** `:300-308` · Target: dev cycle · Configuration · **Verified**, High, executed.
- All 21 cells match. The highest later-cycle-day count is 3, for Q-422 and Q-424. No window with 20 or more landings meets any bar.
- Scope: covers the seven digests so far.
- Evidence: S/A.out, S/counts.out, S/C.py.

**Claim 16: what Q-381, Q-446 and Q-482 say.** `:33, :246, :274, :406` · Target: dev cycle · Reference · **Verified**, High, static.
- Conditions, bars, windows, closing rules and Q-482's `rg` match. That `rg` passes over the two slip lines, which read `(review: an enforcement file…)`. Q-482's window starts with the first record dated after the 12-15 install, so "Before the window: two" is right.
- Scope: covers the watch text at cd7435d0; main has not changed `watching.md` since.
- Evidence: `docs/working/watching.md`, `docs/working/cycles/cycle-2026-12-15.md:513,638,784`.

**Claim 17: the `floor` command, and `walk` and `case`.** `:376, :410` · Target: dev cycle · Behavioral · **Verified**, High, executed.
- It runs as printed at the root and prints `free` or `refused: WORD`.
- `walk` means the import walk failed; I produced it in a repo with no `main`. `case` means the path could not be lower-cased.
- The other words are real refusals: instr, dot, cycle, user, record, gate, working, review, imported and below. `workflows/` prints `free`, so matching the glob by eye is needed.
- Scope: `case` was read, not triggered.
- Evidence: S/f2.out, `scripts/lib/dev-cycle-read.sh:1091-1130`.
- Note: outside the repo root it prints neither word. It exits 1 with "ROOT_REAL is not a repository's top level", which is visible and safe.

**Claim 18: the new watch's conditions 1 to 4.** `:393-398` · Target: dev cycle · Behavioral · **Verified**, High, executed.
- The digest-commit, landing, `counts` and `git show C:` commands ran and return what the text says. The `git log -S` dating command returned 2026-12-22 for Q-493's note.
- Scope: `-S` dates the line in the named FILE. For an entry already archived, that is the archive date, not the day the owner wrote it.
- Evidence: S/C.py, S/counts.out, direct runs.
- Note: a sentence holding an apostrophe breaks the single-quoted form and needs re-quoting.

**Claim 19: section 2, prior failures and constraints.** `:32-59, :206` · Target: next rerun · Reference · **Verified**, High, static.
- Decision 040's trigger, the step 8 summary, FP-084, 153, 176 and 212, and the H and S lines match.
- Scope: covers the cited lines only.
- Evidence: `docs/failure-patterns.md:226,295,318,354`, `docs/constraints.md:3-24`, `docs/decisions/040-questions-doc-owner-only.md:96`.
- Note: the pruning grep at `:210` drops the `|tip` that November's command ended with.

**Claim 20: the roadmap notes and the final-message text.** `:415-427` · Target: dev cycle, owner · Reference · **Verified**, High, static.
- Both Ideas exist under the quoted titles, and the figures match sections 3 and 4.
- Scope: covers facts, not whether to move the item to Next.
- Evidence: `docs/roadmap.md:112,136`.

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-12-22-asks-rerun-2026-12.md:409`): exclude "the brief file itself". `floor` refuses it as `cycle`, so read strictly the amended Q-482 never fires. **Fix this before the text is filed.**
- **Claim 2** (`:288`): no open watch names [16] today. Cite rider test (a) instead, or say the amended Q-482 will name it.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion restated:** a code-fact-check report on the one new research doc, returned whole here, so that it can land on main as trustworthy.
- **Answered:** all six weighted items. The counts, the nine entries, the re-ask chain, the send-backs, the candidate figures and the three watches hold. The drafted Q-482 test matches Q-490 and Q-491, and none of the nine later briefs, only once the brief file is excluded.
- **Out of scope:** whether "no change" is the right pick, whether the watch bars are well chosen, and the branch's review records.
- **Escalate:** nothing for the owner. Claim 1 should go to the loop.
- **Decisions I made:**
  - I rated Claim 1 Mostly accurate, not Incorrect, because a reader could take "own working docs" to include the brief.
  - I kept the second reader's count of 10 as a note, because the doc says "by one reader's count".
  - I logged no hallucination pattern, since nothing was fabricated.
  - I wrote only to the scratch directory, started no subagents and left no process running.
