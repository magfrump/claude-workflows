Commit: aeeb02ee

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-single-live-option-entries (claude-workflows)
**Scope:** `docs/working/research-2026-12-22-single-live-option-entries.md` at aeeb02ee (branch diff 48f27327...HEAD)
**Checked:** 2026-12-21 (local; probes ran 17:03 to 17:08 -08:00)
**Total claims checked:** 26
**Summary:** 22 verified, 2 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable

Conventions:
- "Doc" is the research doc. S is `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-single-live-option-entries/f3`, which holds the probe scripts and captured output.
- cwd for repo probes was the checkout above.
- The hallucination log was read. No claim matches a logged pattern. No verdict here is a fabrication, so nothing qualifies for that log.

---

## Claim 1: "26 merge entries were opened since 2026-12-09" (also 19 before / 7 after; 21 answered, 20 [1] and one [2]; 5 open)

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:10`, `:32`, `:69-70`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the entry set, answers, filing order and the counts tool's agreement; does not establish the "real alternative" reading, which the doc labels as one reader's.
**Legibility-target:** for-orchestrator-synthesis

- Appendix command A prints 26 headings.
- `git merge-base --is-ancestor aea56a73 C` puts Q-483, 485, 486, 487, 488, 490 and 491 after the bound, and the other 19 before.
- `bash scripts/questions.sh counts --since 2026-12-09` (exit 0, 17:03:43) prints `| merge | 26 | 23 | 22 |`, matching `:32`.

**Evidence:** `S/heads`, `S/counts.log`, `S/table.log`

---

## Claim 2: "All merge entries so far: 148 answered, 144 with [1] … The four others are Q-288 [3], Q-380 [3], Q-400 [3] and Q-462 [2]"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:72`, `:295`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers totals and the four named answers as of 48f27327; does not establish the counts tool's own correctness.
**Legibility-target:** for-orchestrator-synthesis

- `bash scripts/questions.sh counts --since 2026-01-01` (exit 0) prints `| merge | 153 | 148 | 144 |`.
- The answer lines read `Q-288: [3] …`, `Q-380: [3]`, `Q-400: [3]. Owner, verbatim…` and `Q-462: [2] (from …)`.

**Evidence:** `S/counts.log`, `S/e/Q-288`, `S/e/Q-380`, `S/e/Q-400`, `S/e/Q-462`

---

## Claim 3: The table adds up: 11 with no alternative (9+2), 15 with one, 5 "none", 21 named, 13 label combinations, all 15 flagged, 6 flagged without an alternative

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:38-70`, `:104`, `:185`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic over the table's own cells, with "(document)" and "not undone" counted as distinct labels; does not establish that each cell lists every point that holds (the doc disclaims that at `:36`; see Claim 5).
**Legibility-target:** for-author

- "None" rows are Q-460, 465, 480, 486 and 491.
- Flagged without an alternative are Q-441, 442, 445, 466, 467 and 469.
- Hand-counting the distinct label sets gives 13.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:40-65`

---

## Claim 4: The table's "unreviewed", "review" and "(document)" cells follow from command C

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:38-65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 26 entries, using the newest rubric's `Commit:` as STAMP (hex and an ancestor of the tip in every case); does not establish the judgment points (departs, limit, removes, other).
**Legibility-target:** for-orchestrator-synthesis

- `bash S/tab.sh S` (exit 0, 17:04:53) finds code after STAMP on exactly Q-450, 453, 462, 464, 471, 483, 485, 487, 488 and 490.
- Research-doc-only changes on document deliverables are Q-442, 466, 467 and 470.
- No hand-resolved merge falls in any newest-STAMP range.
- The entries' gate lines support "review" for Q-453 (`open`), Q-468 (`unread`), and Q-483 and Q-487 (`stale`).

**Evidence:** `S/table.log`

---

## Claim 5: "(Q-486's rubric also defers a wording row and a token-saving row, which I do not count as limits.)"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:100`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rows of the rubric Q-486 cites, at 55d31cfd; does not establish that Q-486 must be flagged, which stays a judgment once the full list is stated.
**Legibility-target:** for-author

Beyond A1 (settled by Q-484 [2]), the rubric has six Deferred rows and two Won't-Fix rows, not two deferred rows. The doc names A2 (wording) and C6 (token saving). It omits these, all in `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md` at 55d31cfd:

> `:42` | C1 | `--text` makes a binary file's bytes changed lines: a 50 MB binary took 21.1 s against 0.18 s before 1ed1641f; about 280 MB would reach the 120 s timeout, which falls back to the full read | … | Deferred: override-log row 2026-12-15 (revisit trigger in the row) |

> `:43` | C2 | `Scan: full read (...)` has no defined content for a crash or a timeout, and the chat deliverable has no `Scan:` line | … | Deferred: …

> `:45` | C4 | `diff_facts` rebuilds file boundaries from patch headers with three state flags, the source of R1-R6 | … | Deferred: …

> `:48` | C7 | The `Scan:` line has no contract test | … | Deferred: …

(Excerpts cut inside the rows; full rows read.) The Won't-Fix rows are C3 (`:44`) and C5 (`:46`: "an encoding crash exits 1 after a valid summary line").

Why it matters: the test as now written (`:95`, draft `:222-224`) counts a Deferred or Won't-Fix row that names "a defect or limit in how the merged result behaves". C1, and arguably C2 and C5, describe runtime behaviour. By that wording Q-486 has an open point that Q-484 did not settle. If C1 counts:
- the "none" total falls from 5 to 4;
- named points rise from 21 to 22, and the flagged-without-alternative count from 6 to 7;
- "my reading of the text agrees on all 5" (`:104`) changes.

To fix, either list the omitted rows with the reason each does not count, or flag Q-486.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md:30-31`, `:42-48` (at 55d31cfd); `docs/working/research-2026-12-22-single-live-option-entries.md:95`, `:100`, `:104`, `:222-224`

---

## Claim 6: The judgment cells and "none" readings match the entries, markers and rubrics (Q-441, 445, 450, 452, 460, 465, 469, 480, 483, 488, 490, 491)

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:40-65`, `:104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium (these cells are judgments; I checked support, not uniqueness)
**Verification mode:** static
**Scope:** Covers that each listed point has text behind it and that the four "none" rows other than Q-486 have no clearly contrary row; does not establish that no further point holds.
**Legibility-target:** for-author

- Departures: Q-441 "Beyond the brief: the stdout line"; Q-445 "Two departures from the brief"; Q-469 leaves criterion 2 undone; Q-483 "One change the loop made without asking you".
- Limits: Q-490's deferred C3 (a relative `CC_WEB_TAINT_DIR` reads as untainted); Q-488's A20.
- "None" rows: the deferred rows of Q-460, 480 and 491 are about other files, records or wording. Q-465's are "Acknowledged", a status the test does not name.
- Points the table omits, allowed by the caveat at `:36`: Q-473's "Known limits (the loop's own…)"; Q-483's A14 residual, named in its marker; Q-450's edit to a file "outside the files the brief named".

**Evidence:** `S/e/Q-*`, `S/rows.sh` (prints the rubric rows)

---

## Claim 7: "The bound reaches 4 of the 11: Q-465, Q-466, Q-467 and Q-480 … the only rule that refuses anything is the one on review files … Q-466's also rewrote five shared report files"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these four entries' changed paths against `floor` on current main; does not establish that a loop briefed as self-merge would have named its reports differently.
**Legibility-target:** for-orchestrator-synthesis

- `timeout 300 bash S/floor.sh "$PWD" S` (exit 0, 17:05:53) refuses 13, 8, 10 and 12 paths on these branches, all with reason `review`. Q-466 has 5 modified shared reports.
- All four briefs hold `review by choice:`.

**Evidence:** `S/floor.log`

---

## Claim 8: "The other pre-bound five (Q-441, Q-442, Q-445, Q-460, Q-469) were held by a path rule, so the same work would be filed again today"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which floor rule refuses each of the five; does not establish what a future cycle would file.
**Legibility-target:** for-author

The conclusion holds for all five. The contrast with the four above does not hold for Q-442: its only refusals are also from the review-file rule. `S/floor.log` lists 12 `REFUSED(review)` paths for Q-442 and nothing else refused.

What separates Q-442 is that its brief requires editing another branch's record (`docs/working/briefs/2026-12-09-post-hoc-review-test-run-resume.md:24` at 48baf40f: "Fix row A11 so it has as many cells as its header (9)"). `ownfile` never allows a modified review:

> `scripts/lib/dev-cycle-read.sh:1048-1049`: "(a modified or deleted review is never its own: reviews are records)"

Precise version: "Q-442 was held by the same review-file rule, but its brief required editing another branch's rubric, so no naming choice avoids it."

The other four do hit other rules: Q-441 `gate`; Q-445 `gate` and `record`; Q-460 `record` (plus the `workflows/` never glob); Q-469 `instr`.

**Evidence:** `S/floor.log`, `scripts/lib/dev-cycle-read.sh:1044-1055`

---

## Claim 9: "Of the 26 branches, 22 changed their own research doc after the last review pass"; Q-466 "60 changed lines … harness commands included"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:102`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers first-parent, non-merge commits after the newest rubric's STAMP; does not establish that the changes were substantive.
**Legibility-target:** for-orchestrator-synthesis

- All but Q-445, 465, 468 and 480 show such a commit (command and exit as in Claim 4).
- Q-466's 0851751c is 36 insertions and 24 deletions in the doc. It includes harness code such as `rm -rf -- "$OUT" && mkdir -p -- "$OUT" || exit 1`.

**Evidence:** `S/table.log`; `git show 0851751c`

---

## Claim 10: "What exists": step 7's entry shape, `If you say no`, `Why it's yours` in 8 of 26, and the owner profile

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:16-17`, `:20`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skill, grammar and profile text at HEAD; does not establish what installed images carry.
**Legibility-target:** for-orchestrator-synthesis

- `skills/dev-cycle/SKILL.md:918-931` and `:951-952` hold the shape. `:114-115` adds "a line `**If you say no:** WHAT`".
- `Why it's yours` appears in Q-477 and the seven after-bound entries.
- `docs/audiences/owner.md:94`: "Is this mine to decide?"; `:120`: "a "why it's yours" that doesn't match the table (Q-139)".

**Evidence:** `skills/dev-cycle/SKILL.md:109-120`, `:918-952`; `docs/audiences/owner.md:92-138`

---

## Claim 11: `approval` lands a merge only on option 1 and an exact heading, and never reads the table; `--check-answer` maps [1]/[2]/[3] to keep/drop/done regardless of the table

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:18-19`, `:143`, `:170`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `approval` read whole, `--check-answer` run on real and scratch entries, and `questions.sh check` on an entry with the new line; does not establish a full `--merge --approved` run.
**Legibility-target:** for-orchestrator-synthesis

- `scripts/build-loop.sh:2006`: `[[ "$ANSWER_HEADING" == "$1 · $s" ]]`, reached only through `"keep $1") ;;` at `:1999` (excerpts; `approval()` runs `:1989-2008`, read).
- `dev-cycle.sh --check-answer Q-462 Q-288 Q-466 Q-490` gave `drop`, `done`, `keep`, `open` (exit 0, 17:06:11; shown in the session, not saved to a file).
- `bash S/scr.sh` (17:07:13): an answered entry with the new line, and one with no table, both read `keep` (exit 0).
- `bash S/p.sh` (17:08:05): `questions.sh check` passes the new line (exit 0).

**Evidence:** `scripts/build-loop.sh:1989-2008`; `S/scr.log`, `S/scr3.log`

---

## Claim 12: `floor` returns "not refused" for `hooks/guard-trusted-writes.py`, `devcontainer-config/init-firewall.sh`, `cc-exit-scan.sh` and `install.sh`; nothing else on Q-490's and Q-491's branches is held except review files; Q-487's other paths are gate code

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:12`, `:80`, `:311`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `floor` against current main's GATE_CODE and imports, plus the `workflows/` glob matched by hand; does not establish the result once Q-487 merges, since its branch adds `cc-exit-scan.sh` to GATE_CODE.
**Legibility-target:** for-orchestrator-synthesis

- `S/floor.log` shows `ok M` for all four files. Q-490 has 6 `review` refusals, Q-491 has 8, and neither has any other.
- Q-487 has `gate`, `instr`, `working` and `review` refusals on other paths.
- Q-490 and Q-491 do say "Paths self-merge's floor refuses, so this is review either way". Q-487 says "two enforcement files" are among "the paths self-merge's floor refuses".

**Evidence:** `S/floor.log`; `scripts/lib/dev-cycle-read.sh:1063`, `:1090-1107`

---

## Claim 13: The briefs' quoted words, Q-477's rule and its `hooks/` example, and the newest brief being self-merge

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotations and the rule text; does not establish why the briefs were written that way.
**Legibility-target:** for-orchestrator-synthesis

- Both briefs hold "Review, not self-merge: it changes an enforcement file" and "It is not held for review by choice."
- `skills/dev-cycle/SKILL.md:1121` lists "the kind of path the work changes" among non-reasons.
- Q-477 names "(`hooks/`, `devcontainer-config/install.sh`) is no longer held for your read".
- `docs/working/briefs/2026-12-22-auto-approve-narrowing.md:34`: `Policy: self-merge`.

**Evidence:** as cited; `S/e/Q-477`

---

## Claim 14: "The rule was already in the installed image (554c19a7) when both entries were filed"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the entries' filing time only; does not establish that the rule was installed when the briefs were written, and for Q-490's brief it was not.
**Legibility-target:** for-author

- aea56a73 is an ancestor of 554c19a7. The cycle record dates that install 12-15 13:52 (`docs/working/cycles/cycle-2026-12-21.md:53`). The entries were filed in 10a7b51e at 16:20.
- Residue worth a clause: the sentence sits in a paragraph about the briefs' reasons. Q-490's brief landed at cc4e280f, 12:57, before the install. Only Q-491's brief (f2e7a622, 15:37) postdates it. The rule was already merged on main (00:58) for both.

**Evidence:** `docs/working/cycles/cycle-2026-12-21.md:53`; `git log` on `docs/working/questions.md` and the two briefs; `S/scr2.log`

---

## Claim 15: The roadmap Idea is "a check that runs the floor over a review brief's paths", and for a review brief `--check` prints no floor verdict

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:84`, `:312`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers three real review briefs and the code path; does not establish other modes' output.
**Legibility-target:** for-orchestrator-synthesis

- `docs/roadmap.md:131`: "a check that runs the floor and the never globs over a review brief's paths and says when neither refuses any of them".
- `scripts/build-loop.sh:1955` runs `srules` (whose `floor` call is at `:1708`) only when `sm`, the self-merge flag, is set.
- `build-loop.sh --check` on the Q-490, Q-491 and Q-488 briefs (exit 0 each, 17:06:09) printed 51 `path` lines and no `deny` line.

**Evidence:** `S/check.log`; `scripts/build-loop.sh:1708`, `:1925-1970`

---

## Claim 16: "Of the four merge entries ever answered with something other than [1], none would read 'none'"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four entries' own text; does not establish the test's performance on unseen entries, as the doc says.
**Legibility-target:** for-orchestrator-synthesis

- Q-288: "**A numbering clash to know about.** … answer this one **[3]**".
- Q-380: "**My read: do not merge it as it stands.**"
- Q-400: three `rubric … open` lines (A10, A11, A13).
- Q-462: "Merge the removal of the out-of-loop landings check".

**Evidence:** `S/e/Q-288`, `S/e/Q-380`, `S/e/Q-400`, `S/e/Q-462`

---

## Claim 17: "Code came in by a merged side branch. … a branch other than main merged into it goes unseen"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:112`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** Medium (still true of the command; stale as a stated failure of the test)
**Verification mode:** static
**Scope:** Covers this line and the test's "unreviewed" row (`:93`) against the draft at aeeb02ee; does not establish how often side-branch merges happen.
**Legibility-target:** for-author

The line dates from b16bad91. The last commit then added to the draft:

> `:217-218`: "A merged parent that is not on the default branch counts too."

So the drafted rule now claims to cover the case listed here as one it gets wrong. Neither the test's row at `:93` nor this bullet was updated.

The draft also gives no way to see such a parent. Its merges command uses `--remerge-diff --name-only --format=`, which prints nothing for a merge with no hand resolution. A cycle running only the three commands would still miss it.

To fix, either name the check for parents in the draft and drop this bullet, or say here that the clause depends on a check the commands do not make.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:93`, `:112`, `:212-219`; `S/scr2.log` (line history)

---

## Claim 18: The motive's second-hand evidence: the hypothesis record states it, the 2026-12-14 cycle record calls it the session's wording, and no merge entry was filed since 2026-12-15

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:76`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the citations; does not establish the owner's actual difficulty.
**Legibility-target:** for-orchestrator-synthesis

- `docs/working/dd-question-entry-beliefs.md:7`: "the owner cannot see what decision most of them hold".
- `docs/working/cycles/cycle-2026-12-14.md:597`: "(the session's wording, not a quote)".
- The newest merge entries have `Opened:` 2026-12-15.

**Evidence:** as cited; `S/heads`

---

## Claim 19: The draft's three git commands work as described, and `--sparse` is needed for a merge that kept its own side (d6395450); fe2dd03c shows `scripts/lib/dev-cycle-read.sh`

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:212-217`, `:304`, `:349`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pinned commands on all 26 branches, fe2dd03c and d6395450; does not establish detection of a cleanly merged side branch (Claim 17).
**Legibility-target:** for-automated-gate

- `git -c log.showSignature=false log --first-parent --merges --sparse --remerge-diff --name-only --format= d6395450^1..d6395450 -- PATHS` prints `test/auto-approve-allowed-commands.bats`. Without `--sparse` it prints nothing.
- Over `fe2dd03c^1..b6bbb898` it prints `scripts/lib/dev-cycle-read.sh`. The later pass's rubric has `Commit: fe2dd03c`, so that file was reviewed.
- `git diff --name-only 67c7415b 822bfd9a` outside `docs/` counts 78 files for Q-480, and command C lists no commit there.
- Run at about 17:06, exit 0. The per-branch output is saved in `S/table.log`; the d6395450, fe2dd03c and 78-file outputs were shown in the session only.

**Evidence:** `S/table.log`, `S/tab.sh`

---

## Claim 20: The Q-491 example ("No point holds …")

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:259-264`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commits after the last pass, the quoted reason and the note's old wording; does not establish the reviewed comment's accuracy.
**Legibility-target:** for-orchestrator-synthesis

- After STAMP 0fc972f7 there are only d57fec3f and the marker. d57fec3f changes review records, the brief (2 lines) and the research doc.
- The brief reads "it changes an enforcement file under `devcontainer-config/`".

**Evidence:** `S/table.log`; `git show --stat d57fec3f`

---

## Claim 21: The Q-488 example (42 changed lines in 6cfd5a3d, two files; the transition limit; "never in their last")

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:266-271`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count, the files, rubric row A20 and the brief's reason; does not establish the A20 effect by running a loop.
**Legibility-target:** for-orchestrator-synthesis

- `git show --stat 6cfd5a3d -- PATHS`: `skills/code-review/SKILL.md` and `test/skills/code-review-report-names.bats`, "27 insertions(+), 15 deletions(-)".
- Row A20: "each loop's terminal pass runs the full panel at k=3 and never short-circuits".
- The brief's reason is that the `SKILL.md` files "are instruction files".

**Evidence:** `S/table.log`; `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md:58` (at 8386920a)

---

## Claim 22: The Q-462 example (43d30b21, 10 changed lines, "a comment and skill text"; gate code "and three other files") and what the original entry said

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:273-280`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff, the gate paths, the REASON order and the original's text; does not establish that the owner would have read it differently.
**Legibility-target:** for-orchestrator-synthesis

- 43d30b21 changes 5+5 lines: the header comment of `scripts/lib/rubric-check.sh` and `skills/dev-cycle/SKILL.md`.
- The gate files are `dev-cycle.sh`, `landings.sh`, `rubric-check.sh` and `SKILL.md`. "Gate code" is the first REASON that applies.
- The original says "The cycle filed this removal itself" below its "If you say no" line. It names 43d30b21 only in "the full suite passed at 43d30b21".

**Evidence:** `S/table.log`, `S/floor.log`, `S/e/Q-462`

---

## Claim 23: The draft block: each bullet has one meaning and none contradicts the skill or the entry grammar

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:205-246`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium (a reading of prose instructions)
**Verification mode:** static
**Scope:** Covers the block against steps 7, 8 and 10 and the Rules; does not establish how a cycle would follow it. This verdicts the submitted check, not a sentence of the doc.
**Legibility-target:** for-author

I found no direct contradiction. The override of `Why it's yours` is explicit, the seven bullets match the seven table rows, and `:246` agrees with "it changes no verdict". Three places lack a single reading:

1. **Merged parents.** "A merged parent that is not on the default branch counts too" comes with no command that shows one (Claim 17).
2. **Docs-only `none`.** `:219-220` says "skip this point, and for the docs-only `none` write 'docs only, with no review record'". `:234-235` then gives WHAT as "none that the record shows" when there is no point. The text does not say whether the docs-only phrase replaces that wording, joins it or counts as a point. It also skips the document rule just above it for a docs-only deliverable that has no rubric.
3. **"[3] is only recorded".** `:238-239` matches Q-486's text, but step 10 does more at the cap. It files an entry: "slug `capped-STEM-N` … with options **[1] keep** … and **[2] drop**" (`skills/dev-cycle/SKILL.md`, step 10; excerpt, rest of the bullet read).

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:205-246`; `skills/dev-cycle/SKILL.md:918-970`, `:1043-1050`, `:1410-1464`

---

## Claim 24: "What would have to change": the bats pin, the step 7 and step 10 phrases, owner.md's success test and Register paragraph

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:251-253`, `:284-287`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the named anchors and that no script needs a change (with Claim 11); does not establish that no other test would need touching.
**Legibility-target:** for-orchestrator-synthesis

- `test/scripts/build-loop-orchestrator.bats:1595` pins "line (below), and a note on each path".
- `skills/dev-cycle/SKILL.md:926-928` has the note and "(rows 680, 683)", with exactly three kinds. `:1466-1467` has "(merge entries marked; several open ones".
- `docs/audiences/owner.md:136`: "From the question line, `If you say no` and the table alone". `:53-54`: "The dev cycle adds the `**If you say no:**` line".

**Evidence:** as cited

---

## Claim 25: Constraints, prior pruning and failure-pattern citations

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:25`, `:119`, `:141-148`, `:299-302`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers H2, H3, H4, S3, S4, S5, S8 and S10, decision 040's [5] and [11], and the grep's three hits; does not establish that the design meets each constraint.
**Legibility-target:** for-orchestrator-synthesis

- The glosses match `docs/constraints.md`.
- `docs/decisions/040-questions-doc-owner-only.md:64` and `:70` hold the two pruned candidates.
- The grep at `:300` returns FP-184, FP-212 and FP-213. FP-213 matches only in its `ref:`.
- Grep run at about 17:06, exit 0; output shown in the session, not saved to a file.

**Evidence:** `docs/failure-patterns.md:326`, `:354-355`; `docs/constraints.md:6-23`

---

## Claim 26: Remaining gotchas: Q-485 reads clean while its last fix came after the last pass; Q-487's branch adds two paths to GATE_CODE and edits the same skill file

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:303`, `:305`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two branches as they stand; does not establish merge conflicts for the draft.
**Legibility-target:** for-orchestrator-synthesis

- Q-485: STAMP 1aa2088d, then aa7838c0 (107 insertions, 54 deletions outside the excluded paths).
- Q-487's GATE_CODE gains `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`, and `S/floor.log` lists `M skills/dev-cycle/SKILL.md`.

**Evidence:** `S/table.log`, `S/floor.log`; `git diff 48f27327...b6bbb898 -- scripts/lib/dev-cycle-read.sh`

---

## Claims Requiring Attention

### Incorrect
- **Claim 5** (`docs/working/research-2026-12-22-single-live-option-entries.md:100`): Q-486's rubric defers six rows besides A1, plus two Won't-Fix rows, not "a wording row and a token-saving row". C1 (large binary diffs slow the script; about 280 MB reaches its timeout) fits the test's own "limit in how the merged result behaves". List and dismiss the omitted rows, or flag Q-486 and change the 5/21/6 counts.

### Stale
- **Claim 17** (`docs/working/research-2026-12-22-single-live-option-entries.md:112`): the draft now says a merged non-main parent counts, but this bullet still lists it as unseen, the test row at `:93` omits it, and no drafted command shows one.

### Mostly Accurate
- **Claim 8** (`docs/working/research-2026-12-22-single-live-option-entries.md:71`): Q-442 was held by the same review-file rule as the four "by choice" entries. The difference is that its brief required editing another branch's rubric.
- **Claim 23** (`docs/working/research-2026-12-22-single-live-option-entries.md:205-246`): no contradiction found, but three spots lack one clear reading: merged parents, the docs-only `none` wording, and "[3] is only recorded" against step 10's `capped-` entry.

### Unverifiable
- None.

A Verified claim with a residue worth a clause: **Claim 14** (`:82`). True for the entries, but Q-490's brief, where the wrong reason was written, landed at 12:57, before the 13:52 install.

## Goal-Alignment Note

- **Success criterion:** "a code-fact-check report (standard schema) covering all eight "claims that particularly need checking" and any other checkable claim."
- **Answered:** all eight. Item 1: Claims 1-3, 7-9. Item 2: 4-6. Item 3: 11, 15. Item 4: 7, 12-15. Item 5: 16. Item 6: 24. Item 7: 20-22. Item 8: 19, 23.
- **Out of scope:** whether option 6 is the right pick; the "real alternative" readings, which the doc labels one reader's; a live `--merge --approved` run.
- **Escalate:** Claim 5 first, since it can change the doc's headline counts. Then Claim 17, since the gap sits in text that a later unit will copy into the skill.
- **Decisions I made:** I took STAMP from the newest rubric each entry cites, as the draft says. I did not write to `docs/reviews/hallucination-patterns.md` (the checkout is read-only and nothing qualifies). The checkout was clean at the end, and my probes ran in the foreground, nearly all under `timeout`; none is left running.
