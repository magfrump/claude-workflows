Commit: 01a51fe6

# Code Fact-Check Report

**Commit:** 01a51fe6
**Replication:** k=3
**Scope:** feat/git-exec-state-accept-rule, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (final confirming pass)
**Checked:** 2026-12-10
**Total claims checked:** 37 clusters (r1 34, r2 37, r3 36 claims), merged from `code-fact-check-report-2026-12-10-git-exec-state-accept-rule-final-r1.md`, `-r2.md` and `-r3.md`; the most severe verdict wins.
**Summary:** 1 Incorrect on behaviour (new), 2 Incorrect and 1 Stale on commit 3797b4fa's message (immutable, known since pass 1), 3 Mostly accurate; the rest Verified, most by execution.

## Claim 1: "write the baseline only when entry ID is ANSWERED on main's commit"

**Location:** `scripts/lib/git-exec-state.sh:197`; also `scripts/dev-cycle.sh:91` ("once Q-NNN is ANSWERED") and `docs/working/research-2026-12-07-git-exec-state-c2.md:175` (rule 1)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Evidence:** check_answer's row 17 (two answers files reading different options) prints its skip before any open/answered test (`scripts/lib/dev-cycle-read.sh:1476-1477`); `ges_baseline`'s case arm at `git-exec-state.sh:212` lets that skip through, and no later step reads the Status. Probe 4 (r1, executed): entry filed OPEN with the current hash, `Q-001: seen` added with Status left OPEN, answers files `Q-001: [1]` and `Q-001: seen` -> `--check-answer` prints the row-17 skip and `--git-exec-baseline` prints `baseline written:`.
**Replicate verdicts:** r1=Incorrect · r2=— · r3=— · single-replicate detection
**Replicate annotations:** r1: "every line the rule reads still had to say seen, [1] or keep, so nothing gets accepted over an objection; the stated precondition is false"
**Verification mode:** executed
**Scope:** establishes that a row-17 skip reaches the write with Status OPEN; does not establish any route past an objecting line.
**Legibility-target:** for-author

## Claim 2: GES_ENTRY_AWK copies ANSWER_AWK's "quoted" refusal

**Location:** `scripts/lib/dev-cycle-read.sh:1163-1164`, `scripts/lib/git-exec-state.sh:122`
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** High
**Evidence:** GES_ENTRY_AWK refuses only this ID's heading in a fence (`git-exec-state.sh:129`); ANSWER_AWK refuses any question heading in a fence (`dev-cycle-read.sh:1194`). Probe: fenced `### Q-002` -> ANSWER_AWK `quoted 7`, GES_ENTRY_AWK reads the entry. r3 E3: a filing commit holding a fenced `### Q-002` heading, fixed on main later, was used as the filed copy and the baseline was written.
**Replicate verdicts:** r1=Mostly Accurate · r2=Mostly Accurate · r3=Mostly Accurate
**Replicate annotations:** r1+r2: "on main this changes nothing: check_answer's broader refusal runs first" · r2: "GES_ADDED_AWK resets Status only when it ends the Needs line (fails closed)" · r3: "fenced lines from another entry can join the filed copy and only hide an added line identical to one of them"
**Verification mode:** executed
**Scope:** establishes the narrowing; does not establish an objection accepted.
**Legibility-target:** for-author

## Claim 3: "merges are not listed, and add no line of their own"

**Location:** `scripts/lib/git-exec-state.sh:172`
**Type:** Behavioral
**Verdict:** Mostly Accurate
**Confidence:** High
**Evidence:** a hand-edited conflict resolution that writes the heading is a line of the merge's own; `-m -G` lists it, plain `-G` does not (r1 probe 2, r2 probe). `ges_filed` then refuses, or with an older filing of the same ID would count from that one (not run).
**Replicate verdicts:** r1=Mostly Accurate · r2=Mostly Accurate · r3=Verified
**Replicate annotations:** r3: "a side-branch filing merged with --no-ff is found; an entry added only by the merge refuses"
**Verification mode:** executed
**Scope:** establishes the wording gap; fails closed in the cases run.
**Legibility-target:** for-author

## Claim 4: commit 3797b4fa's message ("Tests: every A19 example", "Size: 694", "git log -S on the heading")

**Location:** commit 3797b4fa
**Type:** Documentation
**Verdict:** Incorrect
**Confidence:** High
**Evidence:** 5 of 12 shapes at that commit (all 12 since e898d91d); 697 lines; the code now uses `-G`. Known since pass 1 (A6, A9); history cannot be edited, and e898d91d records each correction.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** none
**Verification mode:** executed
**Scope:** commit text only.
**Legibility-target:** for-author

## Verified (summary)

Pass 1's fixes: any `ges_files` fault refuses (exit 1, 3, 137, empty output, an unbound variable: executed); the `(from docs/human-author/answers-...:N)` close matches `scripts/build-loop.sh:3062`'s line (r2: a suffix citing a line that does not exist is also stripped; the rest must still read ok); folding of U+2011, U+00AD, U+2013, U+FF0D; GES_ADDED_AWK's multiset and Status rule; GES_FILE_AWK's continuation and bare `ID:` lines; identical hash lines count once; rows 17 to 19's wording (row 17 tested directly, row 19 implicitly); SKILL.md:447 (a file `seen` stays open, executed) and the rider; research section 8 and the 12-09 doc (grep 33, sizes 697, 699, 723, pre-mortem items); e898d91d's message.

## Escalations

- `git-exec-state.sh:212` row-17 pass-through (Claim 1), r1 -> orchestrator and security-reviewer (routed in the critics' shared context).
- `dev-cycle-read.sh:1163`, `git-exec-state.sh:122` narrowed copy (Claim 2), r1, r2, r3 -> architecture-review.

## Verdict stability

37 clusters; Claim 1 surfaced by r1 alone; Claims 2 and 4 agreed by all three; Claim 3 r1+r2 Mostly Accurate against r3 Verified; every other cluster Verified by all replicates that surfaced it. Agreement on shared clusters: 36/37.
