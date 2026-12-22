Commit: b16bad91

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-single-live-option-entries (claude-workflows)
**Scope:** `docs/working/research-2026-12-22-single-live-option-entries.md` at b16bad91 (`git diff 48f27327...HEAD`; `docs/reviews/` files not under review and not read)
**Checked:** 2026-12-22 (UTC)
**Total claims checked:** 24
**Summary:** 19 verified, 5 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

`R` = the research doc. `$S` = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-single-live-option-entries/r1` (captured outputs). Every executed command ran with cwd = the checkout, unless a claim says otherwise.
Hallucination log read: no claim matches a logged pattern. The two nearest ("test tally" and "`build-loop.sh --check-answer`") do not recur, because the doc attributes `--check-answer` correctly.

---

## Claim 1: "26 merge entries were opened since 2026-12-09 … 21 answered (20 [1], one [2]), 5 open … 19 filed before the bound and … 7 after"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:10`, `:32-36`, `:69-70`, `:331-336`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers appendix commands A and B, the answers, and the before/after column; does not establish that the "real alternative" readings are the only reasonable ones.
**Legibility-target:** for-orchestrator-synthesis

- Command A as printed gives 26 headings (exit 0, 2026-12-22T00:51:03Z).
- `scripts/questions.sh counts --since 2026-12-09` prints `| merge | 26 | 23 | 22 | 0 | 4 |`, matching the doc's caveat about 23 and 22.
- Command B: Q-441 to Q-480 (19) are before aea56a73. Q-483, 485, 486, 487, 488, 490 and 491 (7) are after, all added on 2026-12-15.

**Evidence:** `$S/heads.txt`, `$S/entries.md`; `docs/working/questions.md`, `docs/working/questions-archive.md` at 48f27327

---

## Claim 2: Table arithmetic: 11 with no alternative (9+2), 5 "none", 21 named in 13 combinations, all 15 with an alternative flagged, 6 flagged without one

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:38-70`, `:104`, `:178`, `:185`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the arithmetic over the table's rows; does not establish each cell (Claims 7a, 7b).
**Legibility-target:** for-orchestrator-synthesis

I parsed the 26 rows by script. There are 5 `none` rows and 14 distinct cells including `none`, so 13 combinations; "(document)" counts as distinct. The six flagged without an alternative are Q-441, 442, 445, 466, 467 and 469.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:40-65`

---

## Claim 3: "`Why it's yours` … In the 26 entries it appears in 8: Q-477 and the 7 filed after aea56a73"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 26 entries only; older merge entries (e.g. Q-380, Q-400) also carry the line.
**Legibility-target:** for-author

A string search finds exactly Q-477, 483, 485, 486, 487, 488, 490 and 491.

**Evidence:** `$S/entries.md`

---

## Claim 4: `approval` lands only on option 1 with the exact heading, never reads the table; `--check-answer` maps [1]/[2]/[3] to keep/drop/done whatever the table says

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:18-19`, `:24`, `:143`, `:276`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `approval` whole, `check_answer` whole and the `dev-cycle.sh` dispatch; does not cover `--merge`'s later refusals.
**Legibility-target:** for-orchestrator-synthesis

`scripts/build-loop.sh:1999` reads `"keep $1") ;;`, and every other word returns 1. `:2006` reads `[[ "$ANSWER_HEADING" == "$1 · $s" ]]` (excerpt ends :2006; `approval()` continues to :2008 — read). `scripts/dev-cycle.sh:243` reads `--check-answer) check_answer "$a" ;;`. Neither function mentions a table (paraphrased — no quote available because this is an absence of code). Claim 14 confirms it by a run.

**Evidence:** `scripts/build-loop.sh:1989-2008`, `scripts/lib/dev-cycle-read.sh:1532-1637`, `scripts/dev-cycle.sh:243`

---

## Claim 5a: The bound reaches Q-465, 466, 467, 480 (review by choice); only the review-file rule refuses anything there; Q-466 also rewrote five shared reports; the other pre-bound five were held by a path rule

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers today's floor and never line over each branch's diff from its merge's first parent; does not establish what the floor printed on the filing date.
**Legibility-target:** for-orchestrator-synthesis

- All four closed briefs carry `review by choice:` (Q-480 is the re-ask of Q-468's brief).
- Q-465, 467 and 480: every refusal is `review`.
- Q-466: the five `M` files are `code-fact-check-report.md`, `-r1`, `-r2`, `-r3` and `code-fact-check-submitted-claims.md`. Three added review files are refused too.
- Q-441 and 445: `scripts/questions.sh : gate`. Q-442: another branch's rubric. Q-460: `docs/decisions/012… : record` plus `workflows/`. Q-469: `skills/code-review/SKILL.md : instr`.

Command: `timeout 300 bash $S/x.sh $S`, between 00:52:43Z and 00:54:39Z. Its output was captured, but its exit code was not recorded separately.

**Evidence:** `$S/x.out`; `docs/working/briefs/closed/2026-12-15-which-code-review-runs.md:28`, `docs/working/briefs/closed/2026-12-15-permission-premises-retest.md:30`, `docs/working/briefs/closed/2026-12-15-mod-gap-probe.md:32`, `docs/working/briefs/closed/2026-12-15-remembered-go-ahead-probe.md:28`

---

## Claim 5b: "their loops named them after the branch"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:71`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refused review files of the four branches; does not affect the count of 4 or the rule that refuses them.
**Legibility-target:** for-author

The cause is right: none of the names ends in the brief's stem, which `ownfile` requires (`"$b" == *"-$2.md"`, `scripts/lib/dev-cycle-read.sh:1053`). But most are not branch names. The rubrics are, while others are named by date or topic:
- Q-466: `security-review-2026-12-15.md`, `tech-debt-triage-review-2026-12-15.md`
- Q-480: `security-review-2026-12-14.md`, `code-fact-check-report-r1-remembered-go-ahead.md`
- Q-467: `code-fact-check-report-2026-12-15-mod-gap-i1.md`

Precise version: "named after the branch, the date or the topic, not the brief".

**Evidence:** `$S/x.out`; `scripts/lib/dev-cycle-read.sh:1049-1054`

---

## Claim 6: "148 answered, 144 with [1] … The four others are Q-288 [3], Q-380 [3], Q-400 [3] and Q-462 [2]"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:72`, `:284`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the script's count and those four answer lines; does not independently re-derive the script's merge class.
**Legibility-target:** for-orchestrator-synthesis

`scripts/questions.sh counts --since 2026-01-01` (exit 0, 2026-12-22T00:55:26Z) prints `| merge | 153 | 148 | 144 | 0 | 8 |`. The four answer lines read [3], [3], [3] and [2].

**Evidence:** `$S/counts.out`; `docs/working/questions-archive.md` at 48f27327

---

## Claim 7a: The "Open points found" column under the seven-point test

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:38-65`, `:88-104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers every named point except Q-490's "limit" (7b), and the absence of unreviewed code or deliverable changes on the five "none" rows; does not establish the column is exhaustive (the doc disclaims that) or settle the judgment on Q-460 below.
**Legibility-target:** for-orchestrator-synthesis

I ran command C for all 26 entries and read all 26 entry texts.

- **"none" rows.** Q-465 and Q-480 have nothing after the stamp. Q-480's merge ac928783 lists no hand-resolved file. Q-486 and Q-491 changed only their research docs, which are not the deliverable. Q-460 changed only its research doc.
- **Document-rule rows.** Q-442 (12 changed lines), Q-466 (60), Q-467 (35), Q-470 (14).
- **Unreviewed code.** Q-450 adc3f68e, Q-453 0e48fbcd, Q-462 43d30b21, Q-464 19b702d5, Q-471 1582896a, Q-483 7de62b97 and 6c54e869, Q-485 aa7838c0, Q-487 8e60e6c2, Q-488 6cfd5a3d, Q-490 333e29d8.
- **departs.** Q-441 (stdout line), Q-445 ("Two departures from the brief"), Q-469 (criterion 2), Q-483 (row C17).
- **review.** Q-453 `open`, Q-468 `unread`, Q-483 and Q-487 `stale`.
- **other.** Q-452 offers two further review rounds.
- **limit.** Q-450, 487 and 488 are each stated in the marker.

One arguable cell: Q-460's branch deleted a conditional checklist gate from `workflows/divergent-design.md` (the "## Hypothesis: this round's claim" item). The cycle record says "the "Round claim" subsection and its checklist gate removed". Read literally, "removes … a check" could hold. The gate served only the retired loop (decision-log row 93), so "none" is defensible, but the test as written does not say so.

Command: `python3 $S/c.py $S`, about 00:52Z.

**Evidence:** `$S/c.out`, `$S/entries.md`; `docs/working/cycles/cycle-2026-12-14.md:666`

---

## Claim 7b: Q-490 — "unreviewed, limit"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:64`, `:95`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "limit" half under row `:95`'s own wording; "unreviewed" is right (333e29d8), and the counts of 21 and 13 do not change (Q-450 and Q-488 share the combination).
**Legibility-target:** for-author

The test says "limit" holds when "**the marker** names … a defect or limit in how the merged result behaves" (`R:95`). The draft says the same: "what the loop's marker says" (`R:220`). Q-490's marker names none. Its body covers what changed, the unreviewed final fixes, the live check and a drafted failure-pattern entry. The limits are only in the entry's own text: "The new prompt for an unreadable taint state is not a gate in bypassPermissions mode", and inputs that "still get no decision".

So under the test as written the cell is "unreviewed", or "unreviewed, other" if the entry's text counts. Either the cell or the test's source for "limit" needs adjusting. It matters for the draft, because a cycle following it would leave these limits off Q-490's line.

**Evidence:** `docs/working/questions.md` at 48f27327 (Q-490); marker commit 86c22052; `docs/working/research-2026-12-22-single-live-option-entries.md:95`, `:220-222`

---

## Claim 8: Motive evidence is second-hand; the cycle record says so; no merge entry since 2026-12-15; the after-bound sample is one day

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:76`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the citations; does not establish what the owner actually said.
**Legibility-target:** for-author

`docs/working/cycles/cycle-2026-12-14.md:597` reads "(the session's wording, not a quote)". All seven after-bound entries were added on 2026-12-15.

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:597`, `:694`; `docs/working/dd-question-entry-beliefs.md:7`

---

## Claim 9a: The floor refuses none of `hooks/guard-trusted-writes.py`, `init-firewall.sh`, `cc-exit-scan.sh`, `install.sh`, though Q-490, Q-491 and Q-487 say it does; Q-487 is still rightly a review entry

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:12`, `:80`, `:300`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's `floor` and never line today; does not hold for `cc-exit-scan.sh` once Q-487 merges, because that branch adds it to GATE_CODE.
**Legibility-target:** for-orchestrator-synthesis

`$S/fl.sh` implements command D. Run over Q-487, 490 and 491 (exit 0, 2026-12-22T00:55:23Z), it prints `ok M` for all four files. Q-487's `scripts/…` paths print `gate`, and its `skills/dev-cycle/SKILL.md` prints `instr`.

Q-490 and Q-491 both say "Paths self-merge's floor refuses, so this is review either way". Q-487 says "the paths self-merge's floor refuses (… and two enforcement files, …)".

Q-487's branch changes GATE_CODE to end `|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`.

**Evidence:** `$S/floor.out`; `scripts/lib/dev-cycle-read.sh:1063`, `:1090-1107`; `scripts/lib/dev-cycle-read.sh:1064` at b6bbb898

---

## Claim 9b: "I ran `floor` … on the changed paths … (command D) … Nothing else on those two branches is held except review files"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:80`, `:340`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers command D as printed on Q-490 and Q-491; the conclusion holds for the gate itself.
**Legibility-target:** for-author

Command D, run "for each changed path", also refuses each branch's own brief:

```
REFUSED M docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md : cycle
REFUSED M docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md : cycle
```

The gate exempts that path before calling `srules`: `[[ -n "$DENY" || -z "$sm" || "$p" == "$a" ]] || srules …` (`scripts/build-loop.sh:1955`; excerpt ends inside `check_line()`, which continues to :1964 — read). So nothing else is held in practice, but someone re-running D sees an extra refusal. Precise version: "for each changed path but the brief itself, which the gate exempts".

**Evidence:** `$S/floor.out`; `scripts/build-loop.sh:1955`

---

## Claim 10: Brief quotes, the Q-477 rule, image 554c19a7, the newest brief's policy, the roadmap Idea

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:82-84`, `:301`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotes, ancestry and dates; does not establish that the Q-490 and Q-491 briefs themselves were written after the install.
**Legibility-target:** for-orchestrator-synthesis

- Both briefs say "Review, not self-merge: it changes an enforcement file" and "It is not held for review by choice."
- Q-477 names "(`hooks/`, `devcontainer-config/install.sh`)" as no longer held.
- aea56a73 is an ancestor of 554c19a7 (13:22 -0800). Q-490 and Q-491 were added at 16:20 -0800. The cycle record says 554c19a7 is the image's manifest commit.
- `2026-12-22-auto-approve-narrowing.md:34` reads `Policy: self-merge`, and its `Paths:` line starts with a `hooks/` file.
- The Idea proposes "a check that runs the floor and the never globs over a review brief's paths" and cites the Q-490 and Q-491 briefs, so Q-487 is a third case.

**Evidence:** `docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md:35`, `docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:28`, `docs/working/cycles/cycle-2026-12-15.md:635`, `docs/roadmap.md:131`, `docs/working/briefs/2026-12-22-auto-approve-narrowing.md:34-35`

---

## Claim 11: "for a review brief `--check` prints no floor verdict"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers review briefs under `--check`; the N rules can still print a `deny` line for one.
**Legibility-target:** for-orchestrator-synthesis

`sm` is set only for self-merge briefs: `[[ "$pol" != self-merge || "$AUTH" == approved ]] || sm=1` (`scripts/build-loop.sh:1902`). `srules`, the only caller of `floor` there, is skipped when `sm` is empty (`:1955`).

`timeout 200 bash scripts/build-loop.sh --check BRIEF BRIEF` on the Q-490 and Q-491 briefs (exit 0, about 00:54:40Z) prints `ok`, `path` and `rubric` lines and no `deny`.

**Evidence:** `$S/chk.out`; `scripts/build-loop.sh:1893-1964`

---

## Claim 12: "Of the 26 branches, 22 changed their own research doc after the last review pass"; Q-466's "60 changed lines … harness commands included"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:102`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers non-merge first-parent commits after the newest rubric's `Commit:`; for Q-452 my script printed no rubric, so that entry is inferred from its log.
**Legibility-target:** for-orchestrator-synthesis

The four without such a change are Q-445, 465, 468 and 480. Q-452 counts as changed: its rubric stamp is 6b5d901e, and a90fd19d ("pass 8 fact-check … brief done") follows it. I did not list that commit's files, so this one entry is medium confidence.

Q-466: 0851751c, "re-runnable harness made safe", has 36 insertions and 24 deletions in the doc, 60 in all.

**Evidence:** `$S/c.out`; commit 0851751c

---

## Claim 13: None of Q-288, 380, 400, 462 would read "none"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four entries' text; does not establish the test's hit rate on other old entries, which the doc says it did not run.
**Legibility-target:** for-orchestrator-synthesis

- Q-288: "**A numbering clash to know about.** … answer this one **[3]** with "renumber …"".
- Q-380: "**My read: do not merge it as it stands.**"
- Q-400: three `open` rubric lines (A10, A11, A13).
- Q-462: removes a check, and "The cycle filed this removal itself".

**Evidence:** `docs/working/questions-archive.md` at 48f27327 (Q-288, Q-380, Q-400, Q-462)

---

## Claim 14: Scratch-repo gate facts (new line passes both; no table still reads; a batch answer reads; `seen` reads as no option)

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:159-170`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `questions.sh check` and `dev-cycle.sh --check-answer`; `approval`'s refusal of a batch heading is from reading only, as the doc says.
**Legibility-target:** for-author

`timeout 120 bash $S/p.sh $S CHECKOUT` ran at 2026-12-22T00:54:39Z in the scratch repo `$S/sc`. `questions.sh check` returned rc 0 and `--check-answer` rc 0:

```
keep Q-901          (new line and table)
drop Q-902          (new line, no table)
keep Q-903          (batch heading)
unrecognized Q-904  (fyi, "seen")
```

**Evidence:** `$S/p.out`; `scripts/build-loop.sh:2006`

---

## Claim 15: "Build loops may merge only main"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:112`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the instruction in the loop's prompt; does not establish that a gate enforces it.
**Legibility-target:** for-author

The loop prompt says "You may merge the default branch, and no other branch, into your own branch" (excerpt ends inside `loop_prompt()`, which continues — read).

**Evidence:** `scripts/build-loop.sh:2470-2495`

---

## Claim 16: The three applied entries (Q-491, Q-488, Q-462)

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:246-269`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers figures, commits, quoted reasons and whether each shows every point I found; does not judge the wording's clarity.
**Legibility-target:** for-orchestrator-synthesis

- **Q-491:** the only file-changing commit after the stamp 0fc972f7 is d57fec3f. It touches only `docs/reviews/`, the brief and the research doc. The marker names no limit in the result.
- **Q-488:** 6cfd5a3d changes `skills/code-review/SKILL.md` and `test/skills/code-review-report-names.bats`, 27+15 = 42 lines. Rubric row A20 supports "though never in their last": "each loop's terminal pass runs the full panel at k=3 and never short-circuits". The brief's reason is "`SKILL.md` files are instruction files", which the example paraphrases fairly.
- **Q-462:** 43d30b21 is 5+5 = 10 lines, a comment in `scripts/lib/rubric-check.sh` plus skill text. The brief has a bare `Policy: review`. The original entry names 43d30b21 only in "The loop reports the full suite passed at 43d30b21". I found no owner answer asking for the removal in `docs/human-author/` or the archive. The marker's one other item is a commit-message error, which the test excludes.

**Evidence:** `$S/c.out`; commits d57fec3f, 6cfd5a3d, 43d30b21, 2461f5f8; `docs/working/briefs/closed/2026-12-15-remove-out-of-loop-check.md:27`; `docs/working/briefs/2026-12-15-critic-report-names.md:42`

---

## Claim 17: The draft's three git commands work under the Rules' pin, including on a hand-resolved merge; fe2dd03c "which a later pass did review"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:212-218`, `:293`, `:338`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Q-487's branch with two stamps and all 26 branches for the listing; does not cover a stamp that is off the first-parent chain.
**Legibility-target:** for-orchestrator-synthesis

`timeout 60 bash $S/g.sh` (exit 0, 2026-12-22T00:55:16Z), on tip b6bbb898:
- **STAMP dffa3867** (before the merge): three commits, and the hand-resolved list prints `scripts/lib/dev-cycle-read.sh`.
- **STAMP fe2dd03c** (the current rubric's): only 8e60e6c2, and an empty hand-resolved list.
- `show --shortstat` on 8e60e6c2: `3 files changed, 9 insertions(+), 2 deletions(-)`.

Commit 92a5a33a holds the "post-merge final confirming pass (iteration 4) artifacts at fe2dd03c".

**Evidence:** `$S/g.sh`, `$S/g.out`

---

## Claim 18: The skill change needed is "the paragraph and the two clauses above" (draft consistent with the rest of the skill)

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:236-237`, `:273`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the draft against step 7, step 10 and the Rules; the conflict exists only if the ban is read as covering the whole entry, which the draft does not rule out.
**Legibility-target:** for-author

The draft says "Never state that the floor or a gate rule holds a path unless a gate line for this TIP says so." The existing step 7 bullet, which the draft keeps, tells the cycle to state exactly that for every review entry:

> a note on each path that is an instruction or prompt file, a dot path or gate code, which self-merge's floor would have refused (`skills/dev-cycle/SKILL.md:924-928`)

For a review brief no gate line ever says so (Claim 11). Read literally, a correct note such as "`skills/code-review/SKILL.md`, which the floor would refuse" would be banned. Limiting the ban to the `**Open points:**` line, or amending the step 7 note, removes the conflict.

That note is also the sentence whose slot carried the false statements in Q-490 and Q-491. A ban limited to the new line would leave that slip possible there. I found no other contradiction with the skill or the entry grammar.

**Evidence:** `skills/dev-cycle/SKILL.md:924-928`; `docs/working/research-2026-12-22-single-live-option-entries.md:236-237`

---

## Claim 19: The bats pin, `docs/audiences/owner.md`'s success test and Register paragraph, the step 10 phrase, and no script changes

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:16`, `:20`, `:243-244`, `:274-276`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the named pins and phrases; I did not apply the draft and run the suite.
**Legibility-target:** for-orchestrator-synthesis

- `test/scripts/build-loop-orchestrator.bats:1595` pins `line (below), and a note on each path`. The proposed clause goes inside that string, so the pin must change.
- `docs/audiences/owner.md`: "From the question line, `If you say no` and the table alone", and "The dev cycle adds the `**If you say no:**` line".
- Step 10 has "a plain line on what each asks (merge entries marked; several open ones …" (`skills/dev-cycle/SKILL.md:1466-1467`). No test pins that phrase (paraphrased — no quote available because the search returned no match).
- `scripts/questions.sh check` and `--check-answer` ignore the new line (Claim 14), and `approval` reads no body (Claim 4).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1595`; `docs/audiences/owner.md`; `skills/dev-cycle/SKILL.md:1466-1467`

---

## Claim 20a: "`git diff STAMP TIP` overstates unreviewed work …: 78 files for Q-480, none from the loop's own commits"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:293`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figure for 67c7415b..822bfd9a; the point it supports (count first-parent commits instead) holds.
**Legibility-target:** for-author

78 is the count only with all of `docs/` excluded, which the doc does not say:

| Pathspec | Files |
|---|---|
| none (the command as written) | 199 |
| the doc's own PATHS (excludes `docs/reviews/`, `docs/working/`) | 82 |
| `docs/` excluded | 78 |

"None from the loop's own commits" is true for the second and third rows. It is false for the command as written, because the loop's commits changed `docs/reviews/` files. Precise version: "78 files outside `docs/`" (or 82 under PATHS).

**Evidence:** `$S/x.out` (first lines); `$S/c.out` (Q-480)

---

## Claim 20b: Remaining gotchas and references: failure-pattern grep and meanings, Q-485's clean rubric, Q-487's two GATE_CODE paths and shared skill file, decision 040's pruned list, constraints H2/H3/H4/S-lines

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:119`, `:141-148`, `:288-294`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the citations; does not assess the option matrix's judgments.
**Legibility-target:** for-author

- The grep returns FP-184, FP-212 and FP-213, the last only through its `ref:`.
- Q-485's rubric line is `clean`, while aa7838c0 follows the stamp 1aa2088d.
- Q-487's branch adds `cc-(exit-scan|gitdir)\.sh` and changes `skills/dev-cycle/SKILL.md` (+12/-7).
- Decision 040 has "[5] generated view" and "[11] shorter entries: wrong measure (clarity, not length)". The doc's quote changes only punctuation.

**Evidence:** `docs/failure-patterns.md:326`, `:354-355`; `docs/decisions/040-questions-doc-owner-only.md:64`, `:70`; `$S/c.out`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 5b** (`docs/working/research-2026-12-22-single-live-option-entries.md:71`): many of the four branches' review files are named by date or topic, not branch; say "not after the brief".
- **Claim 7b** (`docs/working/research-2026-12-22-single-live-option-entries.md:64`, `:95`, `:220`): Q-490's "limit" is in the entry's text, not its marker, but both the test and the draft look only in the marker.
- **Claim 9b** (`docs/working/research-2026-12-22-single-live-option-entries.md:80`, `:340`): command D as printed also refuses the brief's own file; say it is skipped because the gate exempts it.
- **Claim 18** (`docs/working/research-2026-12-22-single-live-option-entries.md:236-237`, `:273`): the draft's "Never state that the floor … holds a path" conflicts, read literally, with step 7's required note on paths the floor "would have refused".
- **Claim 20a** (`docs/working/research-2026-12-22-single-live-option-entries.md:293`): 78 files is the count outside `docs/`; the command as written gives 199, and the doc's PATHS give 82.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** a code-fact-check report (standard schema) covering all eight "claims that particularly need checking" and any other checkable claim.
- **Answered:** all eight. 1 → Claims 1, 2, 5a, 6, 12. 2 → 7a, 7b. 3 → 4, 9a, 11. 4 → 5a, 9a, 9b, 10. 5 → 13. 6 → 19. 7 → 16. 8 → 17, 18. Claims 3, 8, 14, 15, 20a and 20b cover the rest.
- **Out of scope:** the option matrix's judgments, the pick itself, and `docs/reviews/` records (not opened).
- **Escalate:** Claims 18 and 7b affect the text the follow-up unit will paste into the skill. The other three are wording in the doc.
- **Questions I would have asked:** does "Never state that the floor …" cover only the new line or the whole entry?
- **Decisions I made:** I treated Q-460's "none" as defensible and noted the removed checklist gate under 7a. I did not append to the hallucination log: no fabrication was found and the checkout is read-only. My probes ran under `timeout` or to completion, and `git status --short` in the checkout was empty at the end.
