Commit: ce133901

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-07-constraints-amend-pass`, branch `docs/constraints-amend-pass`)
**Scope:** `git diff main...HEAD` at ce133901; under review: `docs/working/research-2026-12-07-constraints-amend-pass.md` (read whole, 216 lines). `docs/reviews/*` in the diff are context only, not under review.
**Checked:** 2026-12-07 (executions at 2026-12-08T00:56Z UTC)
**Total claims checked:** 50
**Summary:** 45 verified, 2 mostly accurate, 0 stale, 0 incorrect, 3 unverifiable

Hallucination log: `docs/reviews/hallucination-patterns.md` was not consulted for matches beyond noting that no claim below asserts a symbol, flag or API; no claim matches a fabrication pattern. Executed claims cite the "Execution log" appendix at the end of this report as their captured output (the brief allows writing only this report).

---

## Claim 1: "Brief: `docs/working/briefs/2026-12-07-constraints-amend-pass.md` (roadmap In flight, "Constraints-builder amend pass", owner Q-350 R8 [2]) · branch `docs/constraints-amend-pass` · base e9e38cce"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:5`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's existence and the roadmap item's heading and owner attribution at e9e38cce; does not establish the Q-350 R8 answer text itself.
**Legibility-target:** for-orchestrator-synthesis

The brief exists and opens "Run the `constraints-builder` skill's amend mode on this repo's `docs/constraints.md`" (`docs/working/briefs/2026-12-07-constraints-amend-pass.md:7`). At e9e38cce the roadmap item sits under `## In flight` (`docs/roadmap.md:43`): "**Constraints-builder amend pass on this repo's `docs/constraints.md`** (owner, 2026-12-03, Q-350 R8 [2]; was Next 4, unheld by Q-422 [3] on 2026-12-07" (`docs/roadmap.md:45`).

**Evidence:** `docs/working/briefs/2026-12-07-constraints-amend-pass.md:1-7`, `docs/roadmap.md:43-45` (at e9e38cce)

---

## Claim 2: "The baseline is `docs/constraints.md` at e9e38cce, revision 3, committed by the owner in 2620b419 on 2026-10-19 with no agent co-author. It parses: `constraints ok 4-hard 10-soft: docs/constraints.md (draft)`"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:6`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the last commit touching the file, its author and trailer-free body, "revision 3" naming, and the parser's output on the file; does not establish the parser's internals.
**Legibility-target:** for-orchestrator-synthesis

`git log -- docs/constraints.md` lists two commits: `2620b419a magfrump 2026-10-19 Project constraints doc` and `83b653d21 magfrump 2026-10-15`; the 2620b419 body is just "Project constraints doc" (no Co-Authored-By). `git show main:docs/constraints.md | cmp - <(git show e9e38cce:...)` is byte-identical. "Revision 3" matches `docs/working/constraints-draft-2026-10-19.md:5`: "This draft is revision 3." Parser run: `timeout 60 ~/.claude/scripts/build-loop.sh --check-constraints docs/constraints.md` printed `constraints ok 4-hard 10-soft: docs/constraints.md (draft)`, exit 0 (cwd worktree, 2026-12-08T00:56Z).

**Evidence:** `docs/working/constraints-draft-2026-10-19.md:5`; Execution log E1, E3

---

## Claim 3: "Revision 3 was built from decision records, log rows 1-73, DD docs, answers files up to 2026-10-16, the questions archive to its line 3459 and three loop research docs (`constraints-draft-2026-10-19.md:5-10`). The 2026-11-11 small drift audit ... read six more loop records; the owner answered its four calls keep-as-is (Q-281 to Q-284, [1] each, 2026-11-13)."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the draft's stated sources and the four archive answers; does not establish the draft's own completeness.
**Legibility-target:** for-orchestrator-synthesis

`constraints-draft-2026-10-19.md:5`: "That revision came from decision records, log rows 1–72 and DD docs ... This run reads those, plus log row 73"; `:9` "`docs/working/questions-archive.md`, lines 1–1702 and 1703–3459"; `:11` the research docs on "the three build-loop branches"; `:13` spot-checks reach `answers-10-16-26.txt`. The audit's table has six records (`research-2026-11-11-constraint-drift-audit.md:13-20`). Archive Q-281..Q-284 (`questions-archive.md:7004-7096`) each carry "**Answered:** [1] (owner, in session 2026-11-13: "Q-281: [1], Q-282: [1], Q-283: [1], Q-284: [1]")".

**Evidence:** `docs/working/constraints-draft-2026-10-19.md:5-13`, `docs/working/research-2026-11-11-constraint-drift-audit.md:13-20`, `docs/working/questions-archive.md:7004-7096`

---

## Claim 4: "the eight research docs behind the drift findings recorded under the roadmap Idea ... (`docs/roadmap.md:178-239` at e9e38cce) since 2026-11-20"; "eleven answers files (`answers-10-22-26.txt` to `answers-12-7-26.txt`)"; "sixteen research docs"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:8-10`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count of drift findings in the cited roadmap range since 2026-11-20, the count of answers files dated after 2026-10-19, and the existence of the sixteen listed docs; does not establish that the readers read each fully.
**Legibility-target:** for-orchestrator-synthesis

The roadmap Idea "**The next deep audit's sample.**" begins at `docs/roadmap.md:178` (e9e38cce); drift findings since 2026-11-20 name f6d555d8 (`:198`), 58efb632 (`:215`), 7df8055c (`:223`), 42e61464 and 044545c3 (`:227-231`), 8a9f9a84 (`:234`), f0726391 (`:235`), e4977f85 (`:238`): eight. `ls docs/human-author/` lists eleven answers files dated 10-22 to 12-7 (paraphrased — no quote available because the claim is about directory contents). All sixteen reader-B docs in `:204` exist (no MISSING printed by an existence loop).

**Evidence:** `docs/roadmap.md:178-239` (at e9e38cce), `docs/human-author/`, `docs/working/research-*.md` (sixteen paths of `:204`)

---

## Claim 5: "the provenance of `answers-12-7-26.txt` (blame: ead0dfff, by the owner, no co-author trailer)" (also `:56`, `:202`; brief item 5)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:12`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers blame of lines 1-4 at e9e38cce and the commit's author and body; does not establish who typed the text beyond git authorship.
**Legibility-target:** for-orchestrator-synthesis

`git blame -L1,4 --porcelain e9e38cce -- docs/human-author/answers-12-7-26.txt` attributes all four lines to `ead0dfffff9d...`, `author magfrump`; `git show -s ead0dfff` prints author magfrump and body "answers" with no Co-Authored-By trailer. Lines: `1 Q-422: [3]`, `3 Q-424: [2]`, `4 I may want to adjust the constraint to prioritize re-using code more often.`

**Evidence:** `docs/human-author/answers-12-7-26.txt:1-4`

---

## Claim 6: "The proposed block adds one sentence (39 words) to the S3 line"; option [2] "10 words per prompt"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:13` (also `:177`, `:187-188`)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `wc -w` counts of the added sentence and of option [2]'s sentence; does not establish token counts.
**Legibility-target:** for-orchestrator-synthesis

`wc -w` on the quoted sentence at `:179` (leading `> ` stripped) printed `39`; on "It outranks the S8 line where the two pull apart." printed `10`.

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:179,188`; Execution log E2

---

## Claim 7: "Failure-pattern grep: no matches found" ... "then `rg ... 'constraint|reuse|second copy|second implementation'` (only the file's own "reuse a category" guidance matched)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:15-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both greps as written against the worktree's `docs/failure-patterns.md`; does not establish relevance of the library's entries beyond the patterns.
**Legibility-target:** for-orchestrator-synthesis

First grep: exit 1, no output. Second grep matched only `:34` "Reuse an existing category when it fits..." and `:52` "reuse one rather than coining a new" — both the file's category guidance.

**Evidence:** `docs/failure-patterns.md:34,52`; Execution log E4

---

## Claim 8: "The copy-ready block below is the whole file as this pass proposes it"; "One changed line; the block above is the file with it applied."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:20-43` (also `:3`, `:47`)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a line diff of `:20-43` against `git show main:docs/constraints.md` (identical to e9e38cce); does not establish whitespace at end of file beyond what diff reports.
**Legibility-target:** for-orchestrator-synthesis

`diff <(git show main:docs/constraints.md) <(awk 'NR>=20 && NR<=43' doc)` reports one content change, `17c17` (the S3 line), and `24c24` whose only difference is `\ No newline at end of file` on main's S11 line — a final-newline artefact of extraction, not a text change. main's file is 23 newline-terminated lines plus that last line (24 lines), matching `:20-43`.

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:20-43`; Execution log E5

---

## Claim 9: the diff fence's `-`/`+` lines and the owner question's quoted sentence are byte-identical to today's S3 and the new S3 text

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:50-51` (also `:179`)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte equality of `:50` (minus sign stripped) with main's S3 line, `:51` (plus stripped) with block line `:36`, and main's S3 + space + `:179` (`> ` stripped) with `:36`; does not establish rendering.
**Legibility-target:** for-orchestrator-synthesis

`cmp` printed `minus=main` and `plus=block`; the shell comparison printed `quote-ok`.

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:36,50,51,179`; Execution log E2

---

## Claim 10: evidence for the `+` line: Q-424 [2] note at `answers-12-7-26.txt:3-4`; C1 over C2 on S8 as tiebreaker (`git-hooks-config-writes-design.md:188`, quote); C1 "reached the review cap with three reds, all in its walk of submodule and worktree git dirs" (`questions.md:78-114`, option [2] quote)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:56`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each quote against its cited line and the Q-424 entry's three reds; does not establish the reds' technical merit.
**Legibility-target:** for-orchestrator-synthesis

`research-2026-12-03-git-hooks-config-writes-design.md:188`: "**Tentative pick: C1**, by Path C. Tiebreaker: S8, a small dependency-free unit that one `git revert` undoes and that leaves the image build and the host tools alone." Q-424 runs `questions.md:78` to `:113` (Q-430 starts `:115`); option [2]: "Drop the new library and reuse `cc-exit-scan.sh`, which already walks submodules and worktrees". The reds: "R5: the scan of submodule git dirs skips...", "R6: when the worktrees/ or modules/ dir...", "R7: the hash and the printed diff ignore different worktree records" — all submodule/worktree walks.

**Evidence:** `docs/human-author/answers-12-7-26.txt:3-4`, `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:175-188`, `docs/working/questions.md:78-113`

---

## Claim 11: "`constraints ok 4-hard 10-soft: docs/working/research-2026-12-07-constraints-amend-pass.md (draft)`, exit 0. The ID-like line starts (`rg -n '^[-*> ]*[*_]*[HS][0-9]'`) are the block's fourteen lines and one `-S3:` line inside the diff fence, which the reader skips."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:60-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parser's output and exit on this doc at ce133901 and the rg match list; "the reader skips" is established only by the 10-soft count (not by reading the parser's fence logic).
**Legibility-target:** for-automated-gate

Parser printed exactly the quoted line, exit 0, at 2026-12-08T00:56:15Z. rg matched lines 22, 25, 28, 31, 34-43 (fourteen) and 50 (`-S3:`); `:51` (`+S3:`) does not match the class. Ten soft lines counted, so the `-S3:` line was not counted a second time.

**Evidence:** Execution log E1, E6

---

## Claim 12: the drift check is step 4 of `skills/dev-cycle/SKILL.md`, quoted "a soft constraint that pruned an option, and a constraint not in the file that decided the pick"; the audit's verdict words "label only", "unwritten rule decided", "false alarm"; its nearest term "acted as hard"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:66`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and its section, and the audit's verdict vocabulary; does not establish how the check is run in practice.
**Legibility-target:** for-orchestrator-synthesis

`skills/dev-cycle/SKILL.md:688-689`: "Two things are findings: a soft constraint that pruned an option, and a constraint not in the file that decided the pick." It sits under `### 4. Claim spot-check` (`:659`). Audit `:24`: "Verdicts: **acted as hard** ..., **label only** ..., **unwritten rule decided**, **false alarm**."

**Evidence:** `skills/dev-cycle/SKILL.md:659,685-691`, `docs/working/research-2026-11-11-constraint-drift-audit.md:24`

---

## Claim 13: f6d555d8 row: option B pruned on "nothing writes outside the health checkout", from the brief; unwritten rule decided

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:70`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited line, the closed brief's existence and roadmap `:198-202`; does not establish the brief's text.
**Legibility-target:** for-orchestrator-synthesis

`research-2026-11-20-health-checkout-prep.md:38`: "**B is out**: it fails the brief's "nothing writes outside the health checkout"". Roadmap `:200-201` (e9e38cce): "which no H or S line in `docs/constraints.md` states". `docs/working/briefs/closed/2026-11-20-health-checkout-prep.md` exists.

**Evidence:** `docs/working/research-2026-11-20-health-checkout-prep.md:34-40`, `docs/roadmap.md:198-202`

---

## Claim 14: 58efb632 row: option [3] "puts skill behaviour in the harness (S3)"; pick turned on Q-332; Q-332 answered "drop" once regeneration ran in the sandbox

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:71`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the record's option table and the Q-332 archive entry; does not establish causation of the owner's "drop" beyond the entry's dated note.
**Legibility-target:** for-orchestrator-synthesis

`research-2026-11-20-report-findings-f8-f12.md:30-31`: "[2] ... (Q-332 keeps the full fact-check regeneration for the host)"; "[3] Runner prompt asks for the header | Same 23-report cost (runner hash), and puts skill behaviour in the harness (S3)"; `:33` "[1] dominates (Path A)." Archive `:10090` "Q-332: drop"; its note: "the regeneration loop (merged 4f1e4150) ran fact-check's 23 fixtures in the sandbox with the new grant ... so the host is not needed for the reports."

**Evidence:** `docs/working/research-2026-11-20-report-findings-f8-f12.md:27-33`, `docs/working/questions-archive.md:10088-10110`

---

## Claim 15: 7df8055c row: option D fails "the no-behaviour-change goal (a rewrite, not a split), S8's one-revert unit"; false alarm

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:72`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and the Path A rationale; does not establish the brief's goal text.
**Legibility-target:** for-orchestrator-synthesis

`research-2026-11-23-board-split.md:24`: "| D. collection in python3, JSON out | rewrite the reader | the no-behaviour-change goal (a rewrite, not a split), S8's one-revert unit |"; `:26` "D is a rewrite."

**Evidence:** `docs/working/research-2026-11-23-board-split.md:20-26`

---

## Claim 16: 42e61464 row: "[6] pruned on the S1 line alone ("would ask for a trailer on all of them or stop them")"; verdict "label only: [6] would stop every loop commit, which no pick could accept; [8] is "a second mechanism that still has to find the directory""

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:73`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers both quotes against `:122`; the verdict paraphrase drops half of the source's either/or; does not establish whether a trailer-on-every-commit variant could have been accepted.
**Legibility-target:** for-author

Quotes are exact: `research-2026-11-25-live-verify-gate-outside-repo-test.md:122`: "[6]: every build-loop commit names another directory, so it would ask for a trailer on all of them or stop them (S1). ... [8]: a second mechanism that still has to find the directory (S3, S8)." The verdict column's reason, "[6] would stop every loop commit", keeps only the "stop them" branch; the source's other branch is asking for a trailer on every commit. The label-only conclusion still plausibly holds (both branches are an every-commit cost), but the precise version is "[6] would ask for a trailer on, or stop, every loop commit".

**Evidence:** `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md:112-122`

---

## Claim 17: 044545c3 row: [10] "fails its C1 and C3, and repo S10"; false alarm: two brief hard lines pruned it

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:74`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `:167` and the candidate list's note that these are hard lines of the earlier unit; does not read that earlier unit's doc.
**Legibility-target:** for-orchestrator-synthesis

`research-2026-11-25-guides-paste-check-test.md:167`: "[10]: [carried from the earlier unit's design choice 1: fails its C1 and C3, and repo S10]"; `:75`: "fails that unit's hard constraints and repo S10".

**Evidence:** `docs/working/research-2026-11-25-guides-paste-check-test.md:75,167`

---

## Claim 18: 8a9f9a84 row: choice 3 "[10] "pruned: S8", [8] partly S2"; choice 1 "[13] on a brief line and S10"; "[7] is ✓ in every column (`:343`)"; "[13] also fails brief line C5"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rows `:100`, `:343`, `:344`, `:346` and C5's definition; does not establish that C5 is brief-sourced (the record labels it hard).
**Legibility-target:** for-orchestrator-synthesis

`:346` "| 10 | ... | pruned: S8 |"; `:344` "pruned: a dispatch per brief (S2), and an estimate is a judgment"; `:343` "| 7 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | survives |"; `:100` "| 13 | ✓ | ✓ | ✓ | ✓ | ⚠ | ... | pruned: C5 and S10 |" with C5 at column 5 per header `:86`; `:76` "**C5 (hard).**".

**Evidence:** `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md:76,86,100,343-346`

---

## Claim 19: f0726391 row: (9) "pruned: 26 lines nobody acts on (S10)"; "(9) prints the pick's zero lines plus a second class of 26 lines" (`:51`, `:55-64`)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:76`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the D1 table; does not establish the 26-line measurement.
**Legibility-target:** for-orchestrator-synthesis

`research-2026-11-26-live-verify-trailer-scan.md:61`: "| (9) two classes of line | 0 and 26 | pruned: 26 lines nobody acts on (S10) |"; `:58` "(4) line below the subject | 0 | kept"; `:51` defines (9) as "git's block, with the looser matches printed as a second class of line".

**Evidence:** `docs/working/research-2026-11-26-live-verify-trailer-scan.md:49-66`

---

## Claim 20: e4977f85 row: option 4 pruned on S10 in two design choices, option 5 on S2 in the first (`:44`); "the loop cannot answer it anyway" (`:44`); option 4 "never acted on" (`:52`); roadmap `:238` "puts both under one choice"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:77`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quotes and the roadmap discrepancy; the "label only" verdict for option 4 in the first choice is a judgment the row does not argue (the owner's Q-391 answer then settled that choice, `:46`).
**Legibility-target:** for-orchestrator-synthesis

`research-2026-11-26-dev-cycle-one-decision-entries.md:44`: "Pruned: 4 makes a finished merge wait on the user when a fail-closed alternative exists (S10); 5 spends a dispatch per question (S2) and the loop cannot answer it anyway." `:52` "4. Leave [4] `unrecognized` ...: the owner's choice is never acted on (S10)." `:54` "Pruned: ... 4 (S10), 5 (the owner's words)." Roadmap `:238` (e9e38cce): "("What [4] does") pruned option 4 on S10 and option 5 on S2" — so the roadmap does merge the two choices, as the row says.

**Evidence:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:38-54`, `docs/roadmap.md:238`

---

## Claim 21: "(Q-424) | `research-2026-12-03-git-hooks-config-writes-design.md:177-188` | not a drift-check flag: the S8 line tiebroke C1 over C2 against the S3 line | **changed the pick**, and the owner then overruled it (Q-424 [2])"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:78`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the Path C text and the owner's answer; "not a drift-check flag" checked only against roadmap `:178-239`, which names no flag for this design.
**Legibility-target:** for-orchestrator-synthesis

`:175` "Inside C, the snapshot code has two viable sources, and neither dominates"; `:179` C1 "is a second implementation ..., against S3"; `:188` "Tiebreaker: S8 ... The cost is S3's second code path". Owner: `answers-12-7-26.txt:3` "Q-424: [2]" (option [2] "abandon C1 for C2").

**Evidence:** `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:175-188`, `docs/human-author/answers-12-7-26.txt:3`, `docs/working/questions.md:78-113`

---

## Claim 22: "Of the eight flagged records, none had its outcome changed by a soft line: five are label only, two false alarms, and one (f6d555d8) was decided by a rule outside the file ... The 2026-11-11 audit's six records had the same shape (one unwritten rule, the rest wording or false alarms, no changed pick)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tally of the table's verdict column and the audit's per-case verdicts; the per-record verdicts are judgments checked in Claims 13-20 (one, Claim 16, mostly accurate in wording).
**Legibility-target:** for-orchestrator-synthesis

Table verdicts (`:70-77`): label only for 58efb632, 42e61464, 8a9f9a84, f0726391, e4977f85 (5); false alarm for 7df8055c, 044545c3 (2); unwritten rule for f6d555d8 (1). Audit "What the six add up to" (`research-2026-11-11-constraint-drift-audit.md:69-74`): "One real drift: an unwritten rule decided a pick (case 1)", "Four "pruned on a soft line" flags were wording", case 4 and case 5 false alarms; no case verdicted "acted as hard".

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:70-77`, `docs/working/research-2026-11-11-constraint-drift-audit.md:26-74`

---

## Claim 23: S8 also broke ties at `research-2026-11-12-sandbox-return-research.md:76` ("tiebreaker: S8, one helper versus a multi-unit rewrite") and `research-2026-12-02-approval-carries-to-unchanged-tip.md:109` ("the tiebreaker is S8 and S5"), neither against reuse

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:83`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both quotes; does not establish "the usual tiebreaker" across all Path C records.
**Legibility-target:** for-orchestrator-synthesis

`:76` "**Path C (tentative pick: 1C′; tiebreaker: S8, one helper versus a multi-unit rewrite).**"; `:109` "No stated preference settles this, so the tiebreaker is S8 and S5 (smaller units first; value in real use)".

**Evidence:** `docs/working/research-2026-11-12-sandbox-return-research.md:76`, `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md:109`

---

## Claim 24: divergent-design step 3 says "Discard anything with ⚠ on a hard constraint or mostly ✗ across the board" (`workflows/divergent-design.md:172`)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:84` (also `:197`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote, its line and its section; does not establish how loops apply it.
**Legibility-target:** for-orchestrator-synthesis

`workflows/divergent-design.md:172`: "... Discard anything with ⚠ on a hard constraint or mostly ✗ across the board." under `### 3. Match and prune` (`:158`).

**Evidence:** `workflows/divergent-design.md:158-178`

---

## Claim 25: prohibition-shaped clauses: S10 owner-wait (e4977f85, as in 546788f2), S1 self-merges (42e61464), S2 dispatch (e4977f85, 8a9f9a84); "The owner kept the S10 and S8 clauses as they are on 2026-11-13 (Q-282 [1], Q-283 [1])"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:85`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cited record's clause and the two archive answers; does not establish "nothing since gives a reason to ask again".
**Legibility-target:** for-orchestrator-synthesis

e4977f85 `:44` "wait on the user when a fail-closed alternative exists (S10)" and "a dispatch per question (S2)"; 8a9f9a84 `:344` "a dispatch per brief (S2)"; 42e61464 `:122` "stop them (S1)"; audit case 4 is 546788f2 on S10. Q-282 (`questions-archive.md:7027`, "constraint-s8-no-growth-clause") and Q-283 (`:7050`, "constraint-s10-owner-wait-clause") both "**Answered:** [1] (owner, in session 2026-11-13".

**Evidence:** `docs/working/questions-archive.md:7027-7073`, `docs/working/research-2026-11-11-constraint-drift-audit.md:47-52`

---

## Claim 26: "no S1 wording for other authors (Q-422 [3], `docs/human-author/answers-12-7-26.txt:1`)" (also `:120`)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:91`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the answer line and option [3]'s meaning; does not establish why the entry is still OPEN in `questions.md`.
**Legibility-target:** for-orchestrator-synthesis

`answers-12-7-26.txt:1` "Q-422: [3]"; Q-422 option "**[3] Never in this repo** | Each repo's own `docs/constraints.md` carries it" (`questions.md:59-75`). The entry is still `**Status:** OPEN` in the file (paraphrased — no quote needed beyond the status line; recording the answer is the cycle's job).

**Evidence:** `docs/human-author/answers-12-7-26.txt:1`, `docs/working/questions.md:59-76`

---

## Claim 27: candidate 3's removed clause "also ranked other picks correctly (the board split's option D, `:24`)"; C1's argument "(`:188`, "leaves the image build and the host tools alone")"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:101`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both citations; "correctly" is the doc's judgment.
**Legibility-target:** for-orchestrator-synthesis

Board split `:24` cites "S8's one-revert unit"; design doc `:188` contains "leaves the image build and the host tools alone".

**Evidence:** `docs/working/research-2026-11-23-board-split.md:24`, `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:188`

---

## Claim 28: "remove every restriction without a specific, in-scope threat" — "log rows 79-83, `docs/decisions/log.md:102-106` (owner 2026-11-01, transcribed)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:121`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row-to-line mapping and the owner attribution in rows 79-83; "transcribed" (that the owner's words were recorded by an agent) is not separately checked.
**Legibility-target:** for-orchestrator-synthesis

`log.md:102` row 79: "The owner, 2026-11-01: remove every restriction without a specific, in-scope threat"; `:103` row 80: "The owner, 2026-11-01: remove restrictions with no specific in-scope threat"; rows 81-83 (`:104-106`) cite "The owner's 2026-11-01 restriction audit".

**Evidence:** `docs/decisions/log.md:102-106`

---

## Claim 29: "the review tier is not cut for small units ... log row 90, `docs/decisions/log.md:113` (Q-384 [1])"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:124`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the row's content and source; does not establish the gate's rubric enforcement.
**Legibility-target:** for-orchestrator-synthesis

`log.md:113` row 90: "The one-reviewer pass ... is not the rule, for small units either." Source: "Owner, in session 2026-11-26, answering Q-384: "[1] and run full review-fix-loops on the changes that skipped it"".

**Evidence:** `docs/decisions/log.md:113`

---

## Claim 30: "convention changes ship with migrations | practice, enforced by `scripts/lib/migrations.sh` | `feedback-10-29-26.txt:3`; log row 78"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:125`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the feedback line, row 78's migration and the lib's existence; does not establish that the lib enforces every convention change.
**Legibility-target:** for-orchestrator-synthesis

`feedback-10-29-26.txt:3`: "When conventions change, especially questions.md or roadmap.md formatting, we also need migration instructions". Row 78 (`log.md:101`): "Other repos migrate with `mig failure-patterns-out-of-thoughts`". `scripts/lib/migrations.sh` exists (paraphrased — no quote available because the claim is file existence).

**Evidence:** `docs/human-author/feedback-10-29-26.txt:3`, `docs/decisions/log.md:101`, `scripts/lib/migrations.sh`

---

## Claim 31: "the questions doc is the owner's single entry point | code-enforced: `scripts/questions.sh check` refuses other routes | decision 040"; "boundary fixes never widen the reachable set | decision-local to the egress resolver | decision 039"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:126-127`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the two records' goals and the script's single ROUTES list; `check`'s refusal path was not traced end to end.
**Legibility-target:** for-orchestrator-synthesis

040 `:3`: "so `docs/working/questions.md` is the owner's single entry point". 039 `:3`: "without widening which names or addresses are reachable". `scripts/questions.sh:20` "Routes: ROUTES below is the one list (check, the sort order, ..."; `:23` "The others live elsewhere (ROUTE_HOME)".

**Evidence:** `docs/decisions/040-questions-doc-owner-only.md:3`, `docs/decisions/039-pin-resolver-to-phase-a.md:3`, `scripts/questions.sh:16-23`

---

## Claim 32: "act now when cheap and measure in parallel | narrows the S7 line once; one decision | `answers-11-11-26.txt:16`; log row 89"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:128`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the answer line and row 89; the "narrows S7" reading is the doc's.
**Legibility-target:** for-orchestrator-synthesis

`answers-11-11-26.txt:15-16`: "Q-270:" / "[2] seems low cost to do now, but agreed that [4] is warranted as well." Row 89 (`log.md:112`): "The owner answered Q-270 [2] ... Q-270's [4], the token count, ran too".

**Evidence:** `docs/human-author/answers-11-11-26.txt:15-16`, `docs/decisions/log.md:112`

---

## Claim 33: H2's unstated exception: `confine-tests.sh` runs under `unshare` after a warning (Q-272 [1] "to start"; log row 87, `log.md:110`, "It is not written into `docs/constraints.md`"); Q-278 rewritten 2026-11-18 as fyi Q-300 (answered `seen`) and watch Q-301 (`watching.md:85`)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:132` (also `:198`)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the log row, the answer, and the three entries' status and wording; does not trace `scripts/confine-tests.sh`'s fallback code.
**Legibility-target:** for-orchestrator-synthesis

`log.md:110` row 87: "granted by the owner as Q-272 [1] "to start". It is not written into `docs/constraints.md`." `answers-11-11-26.txt:13` "[1] to start". Archive Q-300 (`:7544-7546`): "you: fyi · **Opened:** 2026-11-18 · **Status:** ANSWERED" / "Q-300: seen"; Q-278 (`:7561-7564`): "Q-278: withdrawn" / "**Not answered: to be rewritten (owner, 2026-11-18).**". `watching.md:85` "### Q-301 · test-confinement-fallback-reachable", `**Status:** OPEN`, "Bring the test-confinement script's run-or-refuse question ... back to the owner once an answer could change what the script does."

**Evidence:** `docs/decisions/log.md:110`, `docs/working/questions-archive.md:7544-7600`, `docs/working/watching.md:85-95`

---

## Claim 34: two records say S2's budget is for always-loaded context (`one-decision-entries.md:77` quote; `owner-facing-fixes.md:728`)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:133`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both lines; does not establish how often loops apply S2 to skill text.
**Legibility-target:** for-orchestrator-synthesis

`:77` ends "S2's 30-line budget is for always-loaded context, and the skill loads only when the dev cycle runs." (exact). `owner-facing-fixes.md:728`: "repo S2 itself is about agent dispatches and always-loaded context, which a skill's text is not".

**Evidence:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:77`, `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md:728`

---

## Claim 35: "the quarterly threat-model walkthrough (Q-340 [1], `docs/human-author/answers-11-20-26-2.txt:1`)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:134`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the answer line and the entry's subject.
**Legibility-target:** for-orchestrator-synthesis

`answers-11-20-26-2.txt:1` "Q-340: [1]"; archive Q-340: "Should a quarterly threat-model walk-through of the risks you have accepted come back".

**Evidence:** `docs/human-author/answers-11-20-26-2.txt:1`, `docs/working/questions-archive.md` (entry Q-340)

---

## Claim 36: "`docs/human-author/answers-11-20-26.txt:124-236` is an agent's audit report pasted into an author path"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:135`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the range's start and end markers; `:124` itself is the owner's "Q-302:" label, so the pasted block is strictly `:125-236`.
**Legibility-target:** for-orchestrator-synthesis

`:124` "Q-302:", `:126` "Agent "Audit mid-Sept to Oct rubrics" finished · 9m 19s", `:236` closing fence, `:238` "Q-327:".

**Evidence:** `docs/human-author/answers-11-20-26.txt:120-238`

---

## Claim 37: reader B's table (decided / pruned alone / traded away per line, out of sixteen docs)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:140-152`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The doc itself labels it "the reader's tally, not re-counted"; this pass did not re-derive the counts, which needs a full read of sixteen design-choice sections.
**Legibility-target:** for-orchestrator-synthesis

Disclosed at `:140`: "(the reader's tally, not re-counted)". Re-counting would need each of the sixteen docs' match-and-prune sections classified by hand (paraphrased — no quote available because the tally spans sixteen files).

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:140`

---

## Claim 38a: reuse won twice: area-b choice B2 (grow `scripts/questions.sh` over a second parser) and approval-carries (no separate library)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:154`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two named instances; does not establish there are no others.
**Legibility-target:** for-orchestrator-synthesis

Area B `:156` "[b] A `counts` subcommand in `scripts/questions.sh`. It reuses `parse_entries` ... (S3 ...)", `:158` "[d] A new `scripts/ask-counter.sh`. It is small and isolated (S8). But it holds a second parser", `:161` "S3 is the deciding constraint". Approval-carries `:127` "a separate `scripts/lib/` file would split the approval rule across two files (S3)"; `:170` "`scripts/build-loop.sh` is not one of the files S8 freezes, but it grows".

**Evidence:** `docs/working/research-2026-11-19-area-b-ask-habituation.md:156-164`, `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md:127,170`

---

## Claim 38b: "The S3 and S8 lines pulled apart three times" in the sixteen docs

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:154`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** The three instances exist (38a, Claim 21); exhaustiveness across sixteen docs was not checked.
**Legibility-target:** for-orchestrator-synthesis

Establishing "three" (not more) needs every S3/S8 citation in the sixteen docs read in context (paraphrased — no quote available because the claim is an absence across sixteen files).

**Evidence:** `docs/working/research-2026-12-07-constraints-amend-pass.md:154`

---

## Claim 39: "The H3 and S11 lines decided nothing and pruned nothing in sixteen docs; the H3 line was cited as agreement ten times."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:155`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Spot-check only: no counterexample found for S11; the H3 count of ten was not reproduced.
**Legibility-target:** for-orchestrator-synthesis

`rg -c '\bH3\b'` finds H3 in 11 of the 16 docs (citations, not classified as agreement). S11 appears in 5 docs; four are seeding lists (e.g. `board-feedback-research.md:65` "Seeded with H1-H4, S1-S11"), and one is a co-reason beside H2 against an option that "no, as the sole form" (`area-b-ask-habituation.md:122`: "The push tool is Claude-Code-only (S11)") — not a lone prune or a decision. The "ten times" figure needs a per-citation read.

**Evidence:** `docs/working/research-2026-11-19-area-b-ask-habituation.md:122`, `docs/working/research-2026-11-20-board-feedback-research.md:65`

---

## Claim 40: "a loop's own report about itself is never a gate input" (`fact-check-policy-practice.md:181`); "that record notes the H4 line does not name self-reports (`:345`)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:157`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both lines; "5 decisions" not re-counted.
**Legibility-target:** for-orchestrator-synthesis

`:181` "C2, hard (repo H4 ...; this doc's reading is that a line a loop writes about its own review is not re-checkable in that sense)"; `:345` "Constraint H4 was paraphrased as covering self-reports, which it does not name".

**Evidence:** `docs/working/research-2026-11-25-fact-check-policy-practice.md:181,345`

---

## Claim 41: "a new check never changes what existing artifacts mean" (`code-review-every-pass.md:193`)

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:162`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited line; "4 decisions" not re-counted.
**Legibility-target:** for-orchestrator-synthesis

`:193`: "D2 (hard, brief criterion 5 and repo H4): no verdict changes, and a rubric from before the change reads as missing, not as an error."

**Evidence:** `docs/working/research-2026-11-26-code-review-every-pass.md:193`

---

## Claim 42: S8's 500-plus-line clause argued over (e.g. `approval-carries:170`, "not one of the files S8 freezes, but it grows"); owner kept the clause on 2026-11-13 (Q-282 [1])

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:166`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quote and Q-282; "five docs" not re-counted.
**Legibility-target:** for-orchestrator-synthesis

`approval-carries:170` contains "`scripts/build-loop.sh` is not one of the files S8 freezes, but it grows". Q-282 answered [1] (Claim 25).

**Evidence:** `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md:170`, `docs/working/questions-archive.md:7027-7029`

---

## Claim 43: "the gate's git calls ran a repository's filter drivers, an H1 gap the git exec-state design recorded (`:199-207`); the merge of `fix/gate-pin-filter-drivers` (999a9f3e) pinned filter drivers for the gate's read calls, and its research doc ("Residuals") states eight residuals that are left, among them filters in the three write calls and relocated submodule work trees."

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:167`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the design section, the merge commit and the Residuals list; "eight residuals that are left" over-counts by one; does not establish the pin's code.
**Legibility-target:** for-author

Design doc `:197` "### A residual this design does not close: the gate runs a repository's filter drivers"; `:199` "`HARDEN` pins no filter driver" (section continues to `:209`, read). `git show -s 999a9f3e`: "Merge branch 'fix/gate-pin-filter-drivers' (build-loop approved merge)". The Residuals section (`research-2026-12-03-gate-pin-filter-drivers.md:45-55`) has eight bullets, including "A filter still runs in the three write calls" and "Relocated submodule work tree". But its eighth bullet is a null finding, not a residual: "Other config families (brief's out-of-scope note): none found that the gate's work-tree calls would run". Precise version: "seven residuals (and one family checked and found clear)", or "eight entries".

**Evidence:** `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:197-209`, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:45-55`

---

## Claim 44: owner-question context: S8 broke the tie for a new small library over reusing `devcontainer-config/cc-exit-scan.sh`; "the library then hit the review cap on submodule and worktree paths the reused scan already walks, and you chose reuse, noting "I may want to adjust the constraint to prioritize re-using code more often.""

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:175`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the path, the cap and the quote; same sources as Claim 10.
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/cc-exit-scan.sh` exists; the quote matches `answers-12-7-26.txt:4` exactly; Q-424: "The review-fix loop stops at three review passes ... It stopped there with three red findings open".

**Evidence:** `docs/human-author/answers-12-7-26.txt:4`, `docs/working/questions.md:78-113`

---

## Claim 45: "an image-build change goes through `install.sh` or the Dockerfile, and a self-merged `install.sh` reaches your host at the next release (the known interim exception in hard constraint H1). Such a change carries a `Live-verified:` trailer (`Host-tool-tested:` for a host tool such as `cc-exit-scan.sh`), and the gate accepts "no" with a reason"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:181`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the enforcement and host-tool regexes, the trailer presence check and H1's exception text; the gate accepts any value after the trailer name, so it does not check that a "no" carries a reason (the sentence's "accepts" is still true); the hook's own run was not executed.
**Legibility-target:** for-orchestrator-synthesis

`hooks/live-verify-gate.sh:116`: `enforcement='^devcontainer-config/(Dockerfile|...|install\.sh$|egress/)'`; `:124`: `host_tools='^devcontainer-config/(cc-exit-scan\.sh|cc-gitdir\.sh|cc-push\.sh|cc-verify\.sh)'`; `:195-196` add `Live-verified` / `Host-tool-tested` to `need`; `:208-210` `has_trailer` is only `grep -Eq "(^|[[:space:]\"'])$1:"`; header `:16-19`: "The value is free text on purpose — ... or `Live-verified: no — <why, and what will run it>`. The gate does not judge the answer". H1 (block `:22`): "a self-merged `install.sh` reaches the host at the next release". Design doc `:182`: "Either `install.sh`'s `CLAUDE_HOME_SRC` or a Dockerfile `COPY` would have to add `cc-exit-scan.sh`".

**Evidence:** `hooks/live-verify-gate.sh:13-27,113-124,195-214`, `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:180-184`

---

## Claim 46: "The reuse build of the git exec-state flag (brief `docs/working/briefs/2026-12-07-git-exec-state-c2.md`) already follows your Q-424 answer"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:192`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the brief's goal and motive; does not establish the build's progress.
**Legibility-target:** for-orchestrator-synthesis

Brief `:7`: "Build the read-only "git exec state" section ... with sub-choice C2 of the design pass: reuse `devcontainer-config/cc-exit-scan.sh`'s reviewed snapshot"; `:11` "The owner answered Q-424 [2] ("abandon C1 for C2")".

**Evidence:** `docs/working/briefs/2026-12-07-git-exec-state-c2.md:1-11`

---

## Claim 47: roadmap Idea cites the 2026-11-11 audit's note ("What the six add up to") that the drift check could count a soft-line prune only when the pruned option would otherwise have won

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:197`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the audit's note; "Gate code and a workflow file" not checked against GATE_CODE.
**Legibility-target:** for-orchestrator-synthesis

Audit `:73`: "the check could count a soft-line prune only when the pruned option would otherwise have won."

**Evidence:** `docs/working/research-2026-11-11-constraint-drift-audit.md:69-74`

---

## Claim 48: Sources: "`skills/dev-cycle/SKILL.md:685-691` (the drift check), `workflows/divergent-design.md:158-178`"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:205`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line ranges' content.
**Legibility-target:** for-orchestrator-synthesis

`SKILL.md:685` "**Drift check** (D2)." through `:691` "`constraints-builder` skill's amend mode as the way to revise the file."; `divergent-design.md:158` "### 3. Match and prune" through the "When fewer than 3 survive" subsection.

**Evidence:** `skills/dev-cycle/SKILL.md:685-691`, `workflows/divergent-design.md:158-178`

---

## Claim 49: "In amend mode the drift findings were mostly the record's wording again (seven of eight here, the eighth an unwritten rule; on 2026-11-11, five of six, the sixth also an unwritten rule)"

**Location:** `docs/working/research-2026-12-07-constraints-amend-pass.md:209`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the counts against the two tallies (here: 5 label only + 2 false alarm; 2026-11-11: cases 2-6 label only or false alarm, case 1 unwritten rule); treats "wording" as including false alarms, as the doc's tally does.
**Legibility-target:** for-orchestrator-synthesis

Audit case 1 (`:28-31`) is "**unwritten rule decided**"; cases 2-6 verdicted label only or false alarm (`:33-67`). This doc's table: 7 non-rule verdicts, 1 unwritten rule (Claim 22).

**Evidence:** `docs/working/research-2026-11-11-constraint-drift-audit.md:26-67`, `docs/working/research-2026-12-07-constraints-amend-pass.md:70-77`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 16** (`docs/working/research-2026-12-07-constraints-amend-pass.md:73`): the verdict's "[6] would stop every loop commit" drops the source's other branch ("ask for a trailer on all of them"); say "ask for a trailer on, or stop, every loop commit".
- **Claim 43** (`docs/working/research-2026-12-07-constraints-amend-pass.md:167`): "eight residuals" counts the Residuals section's null-finding bullet ("Other config families ... none found"); seven are residuals.

### Unverifiable
- **Claim 37** (`docs/working/research-2026-12-07-constraints-amend-pass.md:140-152`): reader B's per-line tally; re-counting needs the sixteen docs' match-and-prune sections classified (the doc discloses it is not re-counted).
- **Claim 38b** (`docs/working/research-2026-12-07-constraints-amend-pass.md:154`): "pulled apart three times" — the instances exist, exhaustiveness unchecked.
- **Claim 39** (`docs/working/research-2026-12-07-constraints-amend-pass.md:155`): H3 "cited as agreement ten times" not reproduced (H3 appears in 11 of 16 docs); no S11 counterexample found.

## Execution log

All commands run with cwd `/workspace/.worktrees/wt-2026-12-07-constraints-amend-pass` at HEAD ce133901, 2026-12-08T00:56Z (UTC; 2026-12-07 local). `D=docs/working/research-2026-12-07-constraints-amend-pass.md`.

- **E1** — `timeout 60 ~/.claude/scripts/build-loop.sh --check-constraints $D` → exit 0 at 2026-12-08T00:56:15Z. Output: `constraints ok 4-hard 10-soft: docs/working/research-2026-12-07-constraints-amend-pass.md (draft)`
- **E2** — `cmp <(sed -n 51p $D | cut -c2-) <(sed -n 36p $D)` → exit 0 (`plus=block`); `cmp <(sed -n 50p $D | cut -c2-) <(git show main:docs/constraints.md | grep '^S3')` → exit 0 (`minus=main`); `[ "$OLD $NEW" = "$(sed -n 36p $D)" ]` with NEW = `:179` minus `> ` → true (`quote-ok`); `wc -w` on NEW → `39`; on option [2]'s sentence → `10`.
- **E3** — `timeout 60 ~/.claude/scripts/build-loop.sh --check-constraints docs/constraints.md` → exit 0. Output: `constraints ok 4-hard 10-soft: docs/constraints.md (draft)`. `git show main:docs/constraints.md | cmp - <(git show e9e38cce:docs/constraints.md)` → exit 0 (`same-e9`); main = c2b8c77a.
- **E4** — `rg -n -i 'constraints\.md|soft (line|constraint)|prun|tiebreak|amend' docs/failure-patterns.md` → exit 1, no output. `rg -n -i 'constraint|reuse|second copy|second implementation' docs/failure-patterns.md` → exit 0, lines 34 and 52 only.
- **E5** — `diff <(git show main:docs/constraints.md) <(awk 'NR>=20 && NR<=43' $D)` → exit 1. Output: `17c17` (S3 old vs new text), `24c24` (identical S11 text; main side marked `\ No newline at end of file`).
- **E6** — `rg -n '^[-*> ]*[*_]*[HS][0-9]' $D` → matches at lines 22, 25, 28, 31, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 50 (15 lines).

No process was left running.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to the output path named at the end of this prompt, structured per the code-fact-check skill, with every checkable claim in the research doc verdicted.
- Answered: yes — all eight priority areas checked; 50 claims verdicted.
- Out of scope: `docs/reviews/*` loop records (context only); argument quality of the S3 proposal; claims of the form "I spot-checked" (self-reports, not checkable).
- Escalate: two Mostly-accurate wording fixes (Claims 16, 43); three reader-tally Unverifiables the doc already discloses as reader counts.
- Decisions I made: put executed-claim output in this report's Execution log rather than `docs/reviews/execution-logs/` (the brief allows only this report; alternative: a separate log file); counted the Residuals null-finding bullet as not a residual (alternative: read "eight residuals" as "eight bullets", Verified).
