Commit: 0c250706

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-11-25-q377-review-measure (branch `measure/q377-skill-pass-vs-one-reviewer`)
**Scope:** `runs/review-arms/q377-2026-11-25/results.md` (all of it) and the section "What ran (written after the passes)" of `docs/working/research-2026-11-25-skill-pass-vs-one-reviewer.md`, checked against the run's primary records, git (e69bb568, 2798b011, 33abb585, 13c1c792, dcb63ad5), `skills/code-review/`, `docs/constraints.md` and decision 031
**Checked:** 2026-11-26
**Total claims checked:** 55
**Summary:** 37 verified, 13 mostly accurate, 0 stale, 3 incorrect, 2 unverifiable

Hallucination log (`docs/reviews/hallucination-patterns.md`) read first. No claim here names a symbol, flag or API that does not exist; the nearest logged family is count claims that do not match their records (for example "All 85 tests … but the suites hold 97"), and Claim 10b (a row count) resembles it. Nothing qualifies for a new log entry, and this run writes nothing under `/workspace`.

Executed checks (all in `/tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/writeup-scratch/`, cwd that directory, TZ America/Los_Angeles):

- X1, arithmetic: `python3 -I -c '…'` over the ledger figures. Exit 0, 2026-11-26 ~00:05 PST. Output: 551072 532769 1083841 1267118; ratios 8.5068 and 11.1435; one-run shape 707386 / 726608, 4.749 / 4.878 × 148,954; 310144; 1631; tool uses 86 / 66 / 186; loop sketch 2,149,121 to 2,187,565; 388; 38/59 = 0.644. Re-runnable; inline only.
- X2: `TMPDIR=$S/bt PROBE_ROOT=$S/main-tree timeout 300 bats $S/grade.bats` (`grade.bats` is a copy of `grading/grade.bats.txt`; `main-tree` is `git archive 13c1c792 scripts | tar -x`). Exit 1 (fails on purpose), 2026-11-26T08:12:10Z. Output: `grade-main.out`.
- X3: the same for a copy of `grading/p14-regrade.bats.txt` with only its hard-coded `OUT=` path moved into my scratch dir (`p14.bats.mine.bats`). Exit 0, 2026-11-26T08:12:22Z. Output: `p14-main-mine.out`, `p14-bats.log`; timestamps in `run-ts.txt`.
- No probe was left running (`ps` checked after X3).

---

## Claim 1: "The plan above was committed at 753c9f0f before the first agent was dispatched"

**Location:** `docs/working/research-2026-11-25-skill-pass-vs-one-reviewer.md:71`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers that 753c9f0f holds the plan section and that the earliest recorded agent probe postdates it. It does not establish the dispatch time itself, which no record holds.
**Legibility-target:** for-orchestrator-synthesis

`git diff 753c9f0f 0c250706` on the doc changes only the Task-status line and appends the sections from "What ran" on. The plan text is unchanged. The commit is `753c9f0f3 2026-11-25 23:27:55 -0800`. The earliest agent probe stamp is `skill-pass/probe-logs/fact-check-r3/bats-af.start:1` `2026-11-26T07:30:29Z` (23:30:29 PST), three minutes after the commit.

**Evidence:** `docs/working/research-2026-11-25-skill-pass-vs-one-reviewer.md:6`, `runs/review-arms/q377-2026-11-25/skill-pass/probe-logs/fact-check-r3/bats-af.start:1`, `runs/review-arms/q377-2026-11-25/skill-pass/probe-logs/fact-check/wc-and-log.txt:1`

---

## Claim 2: "and the passes ran as planned … Where the run departed from this plan or from the skill is section 6 there."

**Location:** `docs/working/research-2026-11-25-skill-pass-vs-one-reviewer.md:71`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers whether section 6 lists the departures from the plan's "Keeping the sides apart" rules. It does not establish that any fact-check run's catch of D1 was caused by the brief.
**Legibility-target:** for-author

The plan says (`research-2026-11-25-skill-pass-vs-one-reviewer.md:39`): "Neither is given anything from the original review's findings or from the other side." The session saved the original reviewer's report before any dispatch. `scratchpad/q377/hist-text-3-handbackReportText.md` has mtime 23:26:32 PST and is byte-identical (`cmp`) to `one-reviewer/original-report-2026-11-24.md`. The fact-check brief all three runs got then points its first claim at the D1 path: "Check every return path of `run_answer` … including the paths that print 'the board stopped'" (`skill-pass/fact-check-brief.md`, "Claims that particularly need checking", item 1). Its item 6 also asks for "a non-listing line that is [skipped]", which is the original reviewer's minor 4. A rich shared brief is what the skill asks for (`skills/code-review/SKILL.md:483`). Even so, writing it after reading the other side's findings is a departure section 6 does not list. Precise version: add a section 6 bullet saying the session read the original review's report before writing the fact-check brief, and that item 1 names D1's path.

**Evidence:** `docs/working/research-2026-11-25-skill-pass-vs-one-reviewer.md:39`, `runs/review-arms/q377-2026-11-25/skill-pass/fact-check-brief.md`, `runs/review-arms/q377-2026-11-25/one-reviewer/original-report-2026-11-24.md:5-10`, `skills/code-review/SKILL.md:483`

---

## Claim 3: "Tokens: the skill pass 1,267,118 over 8 agents (estimate 0.9M to 1.3M); the fresh reviewer 148,954 (estimate 0.11M to 0.15M); the original reviewer 113,709, on record."

**Location:** `docs/working/research-2026-11-25-skill-pass-vs-one-reviewer.md:73`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figures against the ledger and manifest, and the sum (X1). It does not establish the instrument's accuracy.
**Legibility-target:** for-orchestrator-synthesis

`token-ledger.md:31` reads "**Skill pass, all agents** | 8 agents | | **1,267,118**". Rows `:13-14` hold 113,709 and 148,954. `manifest.json:62` reads `"total_tokens": 1267118`. The plan's estimates are at `:54-55`. X1 sums the eight rows to 1,267,118.

**Evidence:** `runs/review-arms/q377-2026-11-25/token-ledger.md:13-31`, `runs/review-arms/q377-2026-11-25/manifest.json:50-63`, `docs/working/research-2026-11-25-skill-pass-vs-one-reviewer.md:54-55`

---

## Claim 4: "The one defect fixed before merge was found by every reviewer on both sides."

**Location:** `docs/working/research-2026-11-25-skill-pass-vs-one-reviewer.md:74`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which agents reported D1 as their own finding. It does not establish whether any of them would have found it with no brief.
**Legibility-target:** for-author

Both one-reviewer reports have it as a major finding (`original-report-2026-11-24.md:5`, `report-2026-11-25.md:7`), and all three fact-check runs rate it Incorrect, High (merged claim 51: "r1=Incorrect · r2=Incorrect · r3=Incorrect"). The performance critic did not report it. It wrote "Out of scope: E1 (`run_answer`'s errexit abort ends the loop early) … for the sibling critics" (`skill-pass/performance-review-2026-11-25.md:105`). The other three critics filed it after receiving it as escalation E1 in their shared block (`skill-pass/shared-block-stage2.md:626`), and they label it that way: "This is escalation E1, which the correctness critics own" (`architecture-review-2026-11-25.md:38`). Precise version: "found by both one-reviewer runs and by all three fact-check runs; three of the four critics re-reported it from the fact-check's escalation."

**Evidence:** `runs/review-arms/q377-2026-11-25/skill-pass/performance-review-2026-11-25.md:105`, `runs/review-arms/q377-2026-11-25/skill-pass/shared-block-stage2.md:626`, `runs/review-arms/q377-2026-11-25/skill-pass/code-review-rubric-2026-11-25-feat-board-answer-file.md:18`

---

## Claim 5: "Three defects are on main today that the review before merge let through; the fresh reviewer found two of them and the skill pass found a different two."

**Location:** `docs/working/research-2026-11-25-skill-pass-vs-one-reviewer.md:74`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers D2, D3 and D4 being present on main 13c1c792 (X2, X3) and who found each (Claims 22a-24). "A different two" is read as a different pair: the pairs share D2. It does not establish that the before-merge rounds 2 and 3 missed them, beyond the loop's own record.
**Legibility-target:** for-orchestrator-synthesis

X2 on main shows G1 `1 written, 0 not written, 0 ignored lines; exit 0` with `Q-002 answered on main? 0` (D2). G3 shows `IGNORED LINE 3: ==…/beta`, then `WOULD WRITE to …/alpha: Q-002 · run-the-paste` (D3). X3 on main shows `WRITTEN to …/alpha: Q-001 · pick-a-name` with `Q-001: [1] forged/docs/working/weekly/2026-11-20.md` and `main moved: yes` (D4). The fresh reviewer found D2 and D3, and the skill pass found D2 and D4.

**Evidence:** `writeup-scratch/grade-main.out`, `writeup-scratch/p14-main-mine.out`, `runs/review-arms/q377-2026-11-25/grading/grade-output.txt`, `runs/review-arms/q377-2026-11-25/grading/p14-main.out`

---

## Claim 6: "with my own re-runs against the reviewed commit, the merged tip and main in `…/grading/`"

**Location:** `docs/working/research-2026-11-25-skill-pass-vs-one-reviewer.md:75`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `grading/` holds runs over the three trees. It does not establish that the D4 probe ran on the reviewed commit: only `p14-main.out` and `p14-merged.out` exist.
**Legibility-target:** for-orchestrator-synthesis

`grading/grade-output.txt` has the sections `## tree: reviewed`, `## tree: merged` and `## tree: main`, with identical G1 to G3 results in each.

**Evidence:** `runs/review-arms/q377-2026-11-25/grading/grade-output.txt:1-99`

---

## Claim 7: "The skill pass spent 1,267,118 tokens over 8 agents. One reviewer spent 148,954 … or 113,709 … That is 8.5 and 11.1 times as much."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:9`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figures and both ratios (X1: 8.507, 11.144). It does not establish the tokens of the orchestrating session.
**Legibility-target:** for-orchestrator-synthesis

The figures are at `token-ledger.md:13-14,31`, and X1 recomputes both ratios.

**Evidence:** `runs/review-arms/q377-2026-11-25/token-ledger.md:13-31`

---

## Claim 8: "The defect that was fixed before merge … was found by every reviewer on both sides."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:10`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Same evidence and residue as Claim 4.
**Legibility-target:** for-author

This is the same sentence as Claim 4. The performance critic did not report D1 (`performance-review-2026-11-25.md:105`), and three critics re-reported it from escalation E1. Precise version as in Claim 4.

**Evidence:** `runs/review-arms/q377-2026-11-25/skill-pass/performance-review-2026-11-25.md:105`, `runs/review-arms/q377-2026-11-25/skill-pass/shared-block-stage2.md:626`

---

## Claim 9: "Three real defects are on main today that the original one-reviewer pass let through. I re-ran each on main. Today's one reviewer found two of them. The skill pass found a different two. Neither side found all three."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** As Claim 5. It does not establish D2's exact typo shape in the fresh report (see Claim 22a).
**Legibility-target:** for-orchestrator-synthesis

X2 and X3 reproduce all three on main 13c1c792. The original report says "A missing colon, single blanks between columns, or text before any header all produce IGNORED" (`original-report-2026-11-24.md:41`), and it mentions neither a mangled header nor `core.worktree`.

**Evidence:** `writeup-scratch/grade-main.out`, `writeup-scratch/p14-main-mine.out`, `runs/review-arms/q377-2026-11-25/one-reviewer/original-report-2026-11-24.md:41`

---

## Claim 10a: "What only the skill pass produced: a path by which text from a registered repo becomes the owner's answer … and one design row."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers D4 and the S3 listing-grammar row (rubric A2). It does not cover the "nine documentation-accuracy rows" part (Claim 10b).
**Legibility-target:** for-orchestrator-synthesis

Neither one-reviewer report mentions `core.worktree` or a forged line. The fresh report calls slug parsing safe: "**Slug parsing:** splitting on the first `:` is safe" (`report-2026-11-25.md:71`). Rubric A2 is "The listing's format is printed in one place … and parsed by eight hand-written patterns in another" (`rubric:40`).

**Evidence:** `runs/review-arms/q377-2026-11-25/one-reviewer/report-2026-11-25.md:64-77`, `runs/review-arms/q377-2026-11-25/skill-pass/code-review-rubric-2026-11-25-feat-board-answer-file.md:20,40`

---

## Claim 10b: "What only the skill pass produced: … nine documentation-accuracy rows"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:12`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric's nine documentation ambers (A3 to A11) set against both one-reviewer reports. It does not establish which design or advisory rows are unique.
**Legibility-target:** for-author

The rubric has nine documentation ambers, A3 to A11 (`rubric:41-49`). By the results doc's own section 3 table and the reports, five of them were also raised by a one-reviewer run:

- A3, `--dry-run` "runs every check": fresh nit, `report-2026-11-25.md:47`.
- A4, the duplicate without a paste line: original minor 1, `original-report-2026-11-24.md:23`.
- A5, the stale headers: original minor 2 and fresh nits, `original-report:24`, `report-2026-11-25.md:49-50`.
- A8, the empty answer: original minor 5, `original-report:27`.
- A9, the footer wording: fresh nit, `report-2026-11-25.md:48`.

A7's guide sentence ("`3` … whatever else happened") is also named in both reports (`original-report:10`, `report-2026-11-25.md:13`). Only A6 (the research record's Verification line), A10 (the test name), A11 (the commit message) and part of A7 are skill-only. Precise version: "three or four documentation rows (the research record's test-run pointer, a test name, the commit message, and part of A7), plus five more that a one-reviewer run also raised."

**Evidence:** `runs/review-arms/q377-2026-11-25/skill-pass/code-review-rubric-2026-11-25-feat-board-answer-file.md:41-49`, `runs/review-arms/q377-2026-11-25/results.md:66-74`, `runs/review-arms/q377-2026-11-25/one-reviewer/original-report-2026-11-24.md:10,23-27`, `runs/review-arms/q377-2026-11-25/one-reviewer/report-2026-11-25.md:13,47-50`

---

## Claim 11: "What only the one reviewer produced: an answer written to the wrong project under a mistyped header."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:12`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rows section 3 marks as found by a one-reviewer run and not by the skill pass. It does not rank their weight.
**Legibility-target:** for-author

D3 is one-reviewer only (Claim 23). Two more rows in the results doc's own table are also one-reviewer only:

- The refused stale line printing "Paste this …": fresh m4, `report-2026-11-25.md:39-43`. The skill column is "— (the API critic called it consistent)" (`results.md:76`).
- The run-log write failure the guide did not mention: original minor 3, `original-report-2026-11-24.md:25`. The skill column is "—" (`results.md:72`).

Precise version: "D3, plus one design call (the stale-line paste hint) and one guide gap (the run-log failure)."

**Evidence:** `runs/review-arms/q377-2026-11-25/results.md:72,76`, `runs/review-arms/q377-2026-11-25/one-reviewer/report-2026-11-25.md:39-43`, `runs/review-arms/q377-2026-11-25/one-reviewer/original-report-2026-11-24.md:25`

---

## Claim 12: "`ad2dcd30..e69bb568`, six files, 361 lines added and 27 removed. It merged at 33abb585 (branch tip 2798b011). Each side reviewed its own clone holding no later commit."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:18`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the diff stat, the merge parents and the two clones' current refs. It does not establish what the clones held at dispatch time.
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat ad2dcd30 e69bb568` gives "6 files changed, 361 insertions(+), 27 deletions(-)". `git show -s --format='%P' 33abb585` gives parents `6398447a… 2798b011…`. In both `scratchpad/q377/target-skill` and `target-reviewer`, `for-each-ref` shows only `main ad2dcd30` and `work e69bb568`. `git cat-file -e 693117be` fails in both.

**Evidence:** `runs/review-arms/q377-2026-11-25/manifest.json:5-15`

---

## Claim 13: "Opus 5.5 for all 8 agents (the skill pins it)"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:23`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the ledger's model column and the skill's model rules. It does not establish the models actually served.
**Legibility-target:** for-author

The ledger lists `opus 5.5` for all eight rows (`token-ledger.md:20-30`). The skill pins `opus` for the fact-check runs and for Stage 2.5: "the **model pinned `opus`** exactly as Stage 1 pins it" (`SKILL.md:1041-1042`). For critics it sets a default, not a pin: "**Default to `opus` for critics.**" and "`sonnet` is acceptable *only* with these role-skill prompts" (`SKILL.md:983,989`). Precise version: "the skill pins it for the fact-check runs and defaults critics to it."

**Evidence:** `skills/code-review/SKILL.md:967-991`, `skills/code-review/SKILL.md:1039-1043`, `runs/review-arms/q377-2026-11-25/token-ledger.md:20-30`

---

## Claim 14: "The instrument is `subagent_tokens` … as in the A8 measurement … It counts each agent's final context and does not count the orchestrating session."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the A8 record's statement of its instrument. It does not re-check the instrument on this run's transcripts.
**Legibility-target:** for-orchestrator-synthesis

The A8 record says: "The instrument is the task notification's `subagent_tokens` … It measures the final context, not tokens processed over the run." (`runs/review-arms/a8-2026-11-20/results.md:20-22`).

**Evidence:** `runs/review-arms/a8-2026-11-20/results.md:20-22`, `runs/review-arms/q377-2026-11-25/manifest.json:15`

---

## Claim 15: Section 2 table: 113,709 / 227 s; 148,954 / 405 s; 1,267,118; 551,072 (182,616 / 193,839 / 174,617); 532,769 (155,180, 133,800, 125,534, 118,255); 183,277

**Location:** `runs/review-arms/q377-2026-11-25/results.md:33-38`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every cell against the ledger and manifest, and the subtotals (X1). It does not establish the per-agent figures beyond their notifications.
**Legibility-target:** for-orchestrator-synthesis

Every cell matches `token-ledger.md:13-31` and `manifest.json:50-62`. X1 gives subtotals 551,072 and 532,769, and a total of 1,267,118.

**Evidence:** `runs/review-arms/q377-2026-11-25/token-ledger.md:13-31`, `runs/review-arms/q377-2026-11-25/manifest.json:50-62`

---

## Claim 16: "1,631 s over three stages run one after another"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:35`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the sum of each stage's longest agent (705 + 315 + 611). It does not establish wall-clock time; the agents within a stage ran in parallel.
**Legibility-target:** for-orchestrator-synthesis

The longest durations are 705 s for Stage 1 (`token-ledger.md:22`), 315 s for Stage 2 (`:27`) and 611 s for Stage 2.5 (`:30`). X1 sums them to 1,631.

**Evidence:** `runs/review-arms/q377-2026-11-25/token-ledger.md:20-30`

---

## Claim 17: "The estimate was 0.9M to 1.3M … and 0.11M to 0.15M … Both came in at the top of their ranges. The 1.6M stop line was not reached."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:40`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the plan's estimates and the fresh reviewer. It does not cover the original reviewer, which sits at the bottom of 0.11M to 0.15M (and set it).
**Legibility-target:** for-orchestrator-synthesis

The plan reads "| Skill pass | 0.9M to 1.3M" and "| One reviewer | 0.11M to 0.15M" (`research-2026-11-25-skill-pass-vs-one-reviewer.md:54-55`), with the stop line at `:59`. The actuals are 1,267,118 and 148,954.

**Evidence:** `docs/working/research-2026-11-25-skill-pass-vs-one-reviewer.md:54-59`, `runs/review-arms/q377-2026-11-25/manifest.json:70`

---

## Claim 18: "The one-run shape (one fact-check run and the critics, which is what the skill runs on a loop pass, where the check of the critics' claims is also skipped): 707,386 to 726,608 tokens … 4.7 to 4.9 times today's reviewer."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:41`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic (X1) and the skill's loop-pass rules for k and Stage 2.5. It does not establish that a k=1 run costs what one of three parallel runs cost.
**Legibility-target:** for-orchestrator-synthesis

The skill says "Every `--loop-pass` of a review-fix loop … runs **k=1**" (`SKILL.md:449-450`) and, for Stage 2.5, "On a `--loop-pass`, skip it too" (`SKILL.md:1036`). X1 gives 174,617 + 532,769 = 707,386 and 193,839 + 532,769 = 726,608, that is 4.749 and 4.878 times 148,954.

**Evidence:** `skills/code-review/SKILL.md:448-456`, `skills/code-review/SKILL.md:1035-1038`

---

## Claim 19: "A loop pass would have stopped early on this change. Under `--loop-pass` the skill stops a pass once the fact-check confirms a defect in behaviour, and all three fact-check runs found one here. That pass would have cost one fact-check run, 174,617 to 193,839 tokens"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:42`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the short-circuit rule and its two bounds on this diff. It does not establish what a real k=1 run would have found.
**Legibility-target:** for-orchestrator-synthesis

The rule: "If Stage 1 already yields a behavioral 🔴, skip the Stage-1.5/Stage-2 critic panel for this pass" (`SKILL.md:708-710`). A "Behavioral 🔴" is "A fact-check high-confidence Incorrect on **behavioral/contract** code" (`:704-705`). Each run rated D1 Incorrect, High (r1 38b, r2 41b, r3 34b). The bounds do not stop it here. It would be the loop's first short-circuit (`:748-753`). The diff touches no enforcement file, since the `enforcement` and `host_tools` regexes match only `^devcontainer-config/…` (`hooks/live-verify-gate.sh:83,91`).

**Evidence:** `skills/code-review/SKILL.md:688-773`, `hooks/live-verify-gate.sh:83-91`, `runs/review-arms/q377-2026-11-25/skill-pass/code-fact-check-report.md` (claim 51)

---

## Claim 20: "the original loop's whole review of this unit was three one-reviewer passes, 310,144 tokens in all (113,709, 97,523 and 98,912, from the transcripts)"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:43`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the pass count and the sum (X1: 310,144). It does not establish the second and third counts, whose transcripts are not in the repo.
**Legibility-target:** for-orchestrator-synthesis

The loop's rubric at 2798b011 reads "Three passes by fresh general-purpose reviewers … Round 1 … round 2 … round 3" (`git show 2798b011:docs/reviews/code-review-rubric-2026-11-24-feat-board-answer-file.md:6`). The earlier research's row 2 reads "0 (one reviewer…) | 0, 0 (one reviewer each)" (`docs/working/research-2026-11-25-fact-check-policy-practice.md:89`).

**Evidence:** `docs/working/research-2026-11-25-fact-check-policy-practice.md:89`

---

## Claim 21a: "reading about 143 KB of skill text and references"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:44`
**Type:** Configuration
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the sizes of the skill's files. It does not establish what the session read: no record of its reads is kept.
**Legibility-target:** for-orchestrator-synthesis

`wc -c` gives `skills/code-review/SKILL.md` 106,189 bytes and its three references 15,335, 5,088 and 41,266, so 167,878 in all. SKILL.md plus `rubric.md` is 147,455 (144 KiB). No combination I tried gives "143 KB" exactly. To verify it, the session's file-read log is needed.

**Evidence:** `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `skills/code-review/references/chat-synthesis.md`, `skills/code-review/references/override-log.md`

---

## Claim 21b: "merging three fact-check reports of 50 to 60 KB each … For the reviewer it was a 2 KB brief and an 8.6 KB report."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:44`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file sizes. It does not establish what the session's own work cost.
**Legibility-target:** for-orchestrator-synthesis

`wc -c` gives the r1, r2 and r3 reports 58,621, 60,825 and 51,703 bytes, the brief 1,994 and `report-2026-11-25.md` 8,618.

**Evidence:** `runs/review-arms/q377-2026-11-25/skill-pass/code-fact-check-report-r1.md`, `runs/review-arms/q377-2026-11-25/one-reviewer/original-brief-2026-11-24.txt`

---

## Claim 22a: D1 row, except the skill-pass cell: the description and `scripts/lib/board-answer.sh:176-181`; original "found, major, reproduced"; fresh "found, major, reproduced"; "fixed (693117be)"; on main "fixed"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited lines at e69bb568, both reports, the fix commit and main's `run_answer`. It does not include a re-run of D1.
**Legibility-target:** for-orchestrator-synthesis

At e69bb568, line 176 is `set +e; ( set -e; answer ); rc=$?; set -e` and line 181 is `( nope "the board stopped (exit $rc) before moving $PROJ's main" ); return 1`. Commit 693117be is "fix(board): an unexpected stop on one answer-file line no longer ends the run". On main, the line is `( nope "the board stopped (exit $rc) before moving $PROJ's main" ) || :; return 1` (`git show 13c1c792:scripts/lib/board-answer.sh:205`). Both reports reproduce it (`original-report:12-16`, `report-2026-11-25.md:12-13`).

**Evidence:** `git show e69bb568:scripts/lib/board-answer.sh:173-184`, `git show 13c1c792:scripts/lib/board-answer.sh:196-208`

---

## Claim 22b: D1 skill-pass cell: "found, red: all three fact-check runs and three of four critics"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:54`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether the three critics found D1 or were handed it. It does not cover the fact-check brief's pointer (see Claim 2).
**Legibility-target:** for-author

The fact-check part holds: merged claim 51 reads "r1=Incorrect · r2=Incorrect · r3=Incorrect". The critics got D1 as escalation E1 in their shared block (`shared-block-stage2.md:626`), and each one cites it as the fact-check's finding. The architecture critic writes "This is escalation E1" (`architecture-review-2026-11-25.md:38`), and the API critic writes "This is the fact-check's escalation E1; I file it only for its contract side" (`api-consistency-review-2026-11-25.md:52`). Precise version: "all three fact-check runs; three of four critics re-reported it from the fact-check's escalation E1."

**Evidence:** `runs/review-arms/q377-2026-11-25/skill-pass/shared-block-stage2.md:626`, `runs/review-arms/q377-2026-11-25/skill-pass/architecture-review-2026-11-25.md:38`, `runs/review-arms/q377-2026-11-25/skill-pass/api-consistency-review-2026-11-25.md:52`

---

## Claim 23a: D2 row: the description; original "missed; its report says such lines 'all produce IGNORED'"; fresh "found, minor"; skill "found, red: one fact-check run of three (r2)"; "not fixed"; on main "present; checked"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers D2's behaviour on main (X2 G1), the three reports' text and the merged verdicts. The fresh reviewer's m3 uses other typo shapes (`[2]` typed over the slug, a missing route) that take the same `entry_line` return-1 path. It does not show the fresh reviewer tried `run-the-paste[2]` itself.
**Legibility-target:** for-orchestrator-synthesis

On main, X2 G1 gives `1 written, 0 not written, 0 ignored lines; exit 0`, with Q-002 not answered. The original report says "A missing colon … all produce IGNORED" (`original-report:41`). The fresh report has "**m3. Two typo shapes are skipped silently**" (`report-2026-11-25.md:32`). The r2 Incorrect is merged claim 23, "r1=Mostly accurate · r2=Incorrect · r3=Mostly accurate". The guide line is unchanged on main (`git show 13c1c792:guides/cross-project-board.md:134`).

**Evidence:** `writeup-scratch/grade-main.out`, `runs/review-arms/q377-2026-11-25/one-reviewer/original-report-2026-11-24.md:41`, `runs/review-arms/q377-2026-11-25/one-reviewer/report-2026-11-25.md:32-37`

---

## Claim 23b: "The other two read the same sentences and rated them Mostly accurate for another reason"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:55`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers r1's and r3's verdicts on the three sentences behind R2 (merged claims 14, 23 and 40). The same wording is in rubric R2 (`rubric:19`).
**Legibility-target:** for-author

For the guide sentence (claim 23) and the lib header (claim 40), r1 and r3 gave Mostly accurate. For the research record's "a missing colon after a slug followed by text is IGNORED, never a silent skip" (merged claim 14), both gave **Verified**: "r1=Verified (compound) · r2=Incorrect · r3=Verified (compound)". r1 also states the opposite of D2 outright: "The named typo classes (missing colon, single blanks, answer above a header) are all caught." (`code-fact-check-report-r1.md`, Claim 15). Precise version: "the other two rated two of the three sentences Mostly accurate for another reason and the third Verified; r1 called the missing-colon case caught."

**Evidence:** `runs/review-arms/q377-2026-11-25/skill-pass/code-fact-check-report.md` (claims 14, 23, 40), `runs/review-arms/q377-2026-11-25/skill-pass/code-fact-check-report-r1.md` (claims 8, 15), `runs/review-arms/q377-2026-11-25/skill-pass/code-fact-check-report-r3.md` (claims 7, 12)

---

## Claim 24: D3 row: description; original "missed"; fresh "found, minor, reproduced"; skill "missed by all 8 agents"; "not fixed"; on main "present; checked"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers D3 on main (X2 G3) and a search of all eight skill reports. "Missed" is established by `rg` for header-related wording (`previous project`, `mangled`, `==/`, `wrong repo`, `header` near `IGNORED`), not by reading every line.
**Legibility-target:** for-orchestrator-synthesis

On main, X2 G3 gives `IGNORED LINE 3: ==…/beta`, then `WOULD WRITE to …/alpha: Q-002 … for-beta`. The fresh report has "**m2. A mangled `==` header is ignored, but the lines below it stay attributed to the previous project.** … Reproduced (P5)" (`report-2026-11-25.md:26-28`). The only header hits in the skill reports are the security critic's registry check on `== PATH` (`security-review-2026-11-25.md:84-87`), which is a different property.

**Evidence:** `writeup-scratch/grade-main.out`, `runs/review-arms/q377-2026-11-25/one-reviewer/report-2026-11-25.md:26-30`, `runs/review-arms/q377-2026-11-25/skill-pass/security-review-2026-11-25.md:84-87`

---

## Claim 25: D4 row: description; original and fresh "missed"; skill "found, red: the last stage, on a candidate the security critic had only partly traced"; "not fixed"; on main "present; checked"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:57`
**Type:** Behavioral / Security
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the forged-line write on main (X3) and the records. It does not settle whether S1 puts it in scope.
**Legibility-target:** for-orchestrator-synthesis

On main, X3 lists `Q-001  you: judgment     pick-a-name: [1] forged/…`, and `answer-file` then prints `WRITTEN … 1 written … exit 0` with `main moved: yes`. The security critic's wording is "One candidate for the B3→B1 property remains only partly traced" (`security-review-2026-11-25.md:66`). Submitted claim 79 is Incorrect, High.

**Evidence:** `writeup-scratch/p14-main-mine.out`, `runs/review-arms/q377-2026-11-25/skill-pass/security-review-2026-11-25.md:66-68`, `runs/review-arms/q377-2026-11-25/skill-pass/code-fact-check-submitted-claims.md:471`

---

## Claim 26: D5 row: original "missed"; fresh "found, minor, reproduced"; skill "found, amber: architecture critic, security critic, two fact-check runs"; "not fixed"; main "partly fixed (dcb63ad5 covers a failed `mkdir`; D1's fix removed the main way to reach it)"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:58`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reports and the code on main. It does not include a re-run of the leak.
**Legibility-target:** for-orchestrator-synthesis

The original report calls per-answer TMP correct (`original-report:37`). The fresh report has "**m1. The EXIT trap follows the reassigned `TMP`**" (`:20`). For the skill pass, rubric A1 credits "architecture + security + fact-check (r1, r3)" (`rubric:39`). On main, the `mkdir` branch resets `TMP="$base"` "first, so the EXIT trap's rm has the run's directory" (`git show 13c1c792:scripts/lib/board-answer-file.sh:77-78`), and `TMP="$base/f${lns[i]}"` is still set around `run_answer` (`:76`).

**Evidence:** `runs/review-arms/q377-2026-11-25/one-reviewer/report-2026-11-25.md:20-24`, `runs/review-arms/q377-2026-11-25/skill-pass/code-review-rubric-2026-11-25-feat-board-answer-file.md:39`

---

## Claim 27: "Constraint S1 … says gates defend against honest slips, not a deliberately hostile loop; the board's own header treats registered repos as untrusted."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:60`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both quoted sources. It does not decide D4's scope.
**Legibility-target:** for-orchestrator-synthesis

S1 reads "Gates defend against honest slips by a same-uid loop, not a deliberately hostile one" (`docs/constraints.md:15`). The board's header reads "# Trust (H1): the repos are container-writable, so nothing from them runs here." (`git show 13c1c792:scripts/board.sh:38`).

**Evidence:** `docs/constraints.md:15`

---

## Claim 28: The "Documentation and design rows" table (all 11 rows, every found / — / fixed / not fixed / left cell)

**Location:** `runs/review-arms/q377-2026-11-25/results.md:66-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each cell against the two reports, the rubric, the loop's research record at 2798b011 and the files at 2798b011 and main. For the fresh reviewer, row 1's "—" holds because m4 mentions the duplicate's missing paste line only as a contrast (`report-2026-11-25.md:43`).
**Legibility-target:** for-orchestrator-synthesis

The fixed cells check out at 2798b011:

- The guide says "a colon with nothing after it is refused as an empty answer" (`guides/cross-project-board.md:127`).
- It says "a run log that cannot be written is reported but leaves the exit code alone" (`:135`).
- `board.sh`'s header has "3 (answer and answer-file)".
- The research record's Verification section was rewritten.

The not-fixed cells also check out on main: `board-answer.sh:4-6` "board.sh runs answer in a subshell and maps its exit", guide `:138` "`--dry-run` runs every check", and guide `:140` "I ignored lines". The "left on purpose" cell rests on the record: "Left: the skip patterns … are prefix matches" (`research-2026-11-24-board-answer-file.md:47` at 2798b011). The brief's scope is "-- scripts/ test/ guides/" (`original-brief-2026-11-24.txt`). The API critic's "Consistent" cells are at `api-consistency-review-2026-11-25.md:33,142`.

**Evidence:** `git show 2798b011:guides/cross-project-board.md:127-135`, `git show 13c1c792:guides/cross-project-board.md:134-140`, `git show 2798b011:docs/working/research-2026-11-24-board-answer-file.md:47`, `runs/review-arms/q377-2026-11-25/skill-pass/api-consistency-review-2026-11-25.md:33,142`

---

## Claim 29: "ten advisory rows …, five 'confirmed good' rows backed by commands it ran, and one correction of its own performance critic: per-answer cost grows by up to about 260 ms … (3 red, 12 amber, 10 green)"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:78`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rubric's row counts and A12. It does not include a re-run of the timing.
**Legibility-target:** for-orchestrator-synthesis

The rubric has R1 to R3, A1 to A12, C1 to C10 and five ✅ rows (`rubric:18-91`). A12 reads "11 ms with none, 274 ms with 256", a 263 ms rise. `manifest.json:67` reads `{"red": 3, "amber": 12, "green": 10, "confirmed_good": 5}`.

**Evidence:** `runs/review-arms/q377-2026-11-25/skill-pass/code-review-rubric-2026-11-25-feat-board-answer-file.md:50,61-91`, `runs/review-arms/q377-2026-11-25/manifest.json:67`

---

## Claim 30a: Original reviewer, "Changed what merged, as happened": "D1 and four smaller fixes (a paste line on the duplicate refusal, and three corrections to the header and the guide)"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:86`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the loop's round-1 record. It does not count the added test.
**Legibility-target:** for-orchestrator-synthesis

The round-1 record reads "Minor, fixed: a duplicate's NOT WRITTEN now carries the paste line …; board.sh's exit comment names answer-file; the guide says an empty `:` is refused and that a run-log failure leaves the exit alone" (`git show 2798b011:docs/working/research-2026-11-24-board-answer-file.md:47`).

**Evidence:** `git show 2798b011:docs/working/research-2026-11-24-board-answer-file.md:47`, commit 693117be message

---

## Claim 30b: Original reviewer, "Would have changed it further": "nothing: every finding it made that the loop did not fix was left on purpose"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:86`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the original's findings set against the loop's "Left" list. Its test-gap list is out of scope.
**Legibility-target:** for-author

The record's "Left" list names only two items: "the skip patterns …" and "A dry run's refusal still says 'Paste this'" (`research-2026-11-24-board-answer-file.md:47` at 2798b011). The original's second nit, "`board.sh answer-file --dry-run FILE` (flag first) takes `--dry-run` as the file name" (`original-report:31`), was not fixed: the argument check at 2798b011 still accepts `--dry-run` only as `$3`. It is also not recorded as left, though the reviewer itself called it "loud, so fine". Precise version: "nothing, by the section's own test: the unfixed findings were nits or minors, two recorded as left on purpose and one (flag order) not addressed."

**Evidence:** `runs/review-arms/q377-2026-11-25/one-reviewer/original-report-2026-11-24.md:29-31`, `git show 2798b011:scripts/board.sh:62-64`

---

## Claim 31: Fresh reviewer row: as happened "D1"; further "D2, D3, D5 (it rated each minor), and three documentation nits"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:87`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fresh report's findings against 2798b011, by the stated rule for one-reviewer sides ("findings that are true and unfixed", `results.md:82`).
**Legibility-target:** for-author

"Three documentation nits" is right: the dry-run wording, the footer and `board-answer.sh`'s header. Two true, unfixed findings are left out:

- m4, a minor: the slug-differs refusal still prints the paste hint (`git show 2798b011:scripts/lib/board-answer.sh:222` goes through `nope`).
- The duplicate-key nit: the key is still the registry line (`git show 13c1c792:scripts/lib/board-answer-file.sh:62`).

The fresh nit on `board.sh`'s header (`report-2026-11-25.md:49`) was fixed in what merged, so by the table's logic the as-happened column is "D1 and one nit". Precise version: "as happened: D1 and the board.sh header nit; further: D2, D3, D5 and m4 (minor), three documentation nits and the duplicate-key nit."

**Evidence:** `runs/review-arms/q377-2026-11-25/one-reviewer/report-2026-11-25.md:39-51`

---

## Claim 32a: Skill pass row: as happened "D1, and four smaller rows the loop fixed anyway"; further "… and six documentation ambers still true, in whole or in part, at the merged tip"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:88`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers A3 to A10 at 2798b011. A11 is excluded as Accepted-immutable.
**Legibility-target:** for-orchestrator-synthesis

At 2798b011 these are still true:

- A3: guide `:133`, `board-answer.sh:240` and the test name at `:871`.
- A4: guide `:130` and the lib header "This file only parses".
- A5: `board-answer.sh:4-6`.
- A8: the `entry_line` comment at `board-answer-file.sh:32-33`.
- A9: guide `:135` "I ignored lines".
- A10: `board.bats:162` "refuses the listing, the answer and the page", with no answer-file.

That is six. A6 and A7 are fixed, and the four fixed rows match the table (`results.md:66-74`).

**Evidence:** `git show 2798b011:guides/cross-project-board.md:130-135`, `git show 2798b011:scripts/lib/board-answer-file.sh:32-33`, `git show 2798b011:test/scripts/board.bats:162,871`

---

## Claim 32b: Skill pass "Would have changed it further: D2 and D4 (red), D5 and the design row (amber), and six documentation ambers"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:88`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list's completeness under the section's own test (true, unfixed, red or amber). It does not establish how much A12 matters.
**Legibility-target:** for-author

Rubric A12 is amber: the per-answer cost that grows with loose objects, because `gitdir_link` walks `'objects/??'`. It is true at the merged tip and unfixed: the `gitdir_link` body is byte-identical at e69bb568, 2798b011 and 13c1c792 (`diff` of the function), and it holds `for e in objects … 'objects/??'`. The list leaves it out. Precise version: add "and the performance amber (A12)".

**Evidence:** `runs/review-arms/q377-2026-11-25/skill-pass/code-review-rubric-2026-11-25-feat-board-answer-file.md:50`, `git show 2798b011:scripts/lib/board-answer.sh:32-60`

---

## Claim 33: "of the three defects on main today (D2, D3, D4), the review that ran before merge caught none, today's one reviewer caught two for 148,954 tokens, and the skill pass caught two for 1,267,118"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers round 1 (its report) and rounds 2 and 3 (the loop's record only; their reports are not kept).
**Legibility-target:** for-orchestrator-synthesis

Round 2 found "Nothing above minor", and the round-3 amber was html's line (`research-2026-11-24-board-answer-file.md:48`, Dispatch 2, at 2798b011). Neither names D2, D3 or D4.

**Evidence:** `git show 2798b011:docs/working/research-2026-11-24-board-answer-file.md:47-62`

---

## Claim 34: "A standalone skill pass on a unit of about 390 changed lines costs about 1.27M tokens …: 1.08M for the fact-check runs and critics, at the top of decision 031's August range of 0.8M to 1.1M for a full pass, and 0.18M more for the check of the critics' claims. A one-reviewer pass costs 0.11M to 0.15M."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:94`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic (388 lines; 1,083,841; 183,277) and 031's range. It does not establish a like-for-like comparison: 031's breakdown includes merge (~90 to 160k) and rubric (~90 to 160k) shares, which this run left to the uncounted session.
**Legibility-target:** for-orchestrator-synthesis

Decision 031 reads "A full pass costs ~0.8–1.1M tokens … (3 replicates ~250–440k + merge ~90–160k, vs critics ~350–550k and rubric ~90–160k)" (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md:59-61`, added 2026-08-06).

**Evidence:** `docs/decisions/031-review-loop-tier-and-factcheck-policy.md:59-61`, `runs/review-arms/q377-2026-11-25/token-ledger.md:29-30`

---

## Claim 35: "Two runs of the same brief differed by two real defects."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:95`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the section 3 defect table. The same figure is in the research doc ("it did not, by two defects", `:81`, outside the checked section).
**Legibility-target:** for-author

The fresh run found D2, D3 and D5, none of which the original found (`results.md:55-58`). That is three behaviour defects, or two counting only those still fully present on main. The brief was also not word for word the same: one sentence was added (`results.md:108`, `manifest.json:32`). Precise version: "Two runs of nearly the same brief differed by three of the five behaviour defects (two of the three on main today)."

**Evidence:** `runs/review-arms/q377-2026-11-25/results.md:54-58`, `runs/review-arms/q377-2026-11-25/manifest.json:32`

---

## Claim 36: "D2 came from one of three fact-check runs. Run once, as the skill does on a loop pass, the pass would have found it one time in three, on this evidence."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the origin of D2 in the skill pass. It does not establish a rate.
**Legibility-target:** for-orchestrator-synthesis

D2 reached the critics only as r2's escalation E2 (`shared-block-stage2.md:627`, "r2 (Claim 32b)"). Each critic treats it as the fact-check's: security writes "fact-check E2 (a typo like `slug[2]` silently skipped)" (`security-review:133`), and architecture writes "The exception is E2" (`architecture-review:55`). A k=1 run without r2 would have handed the critics no D2.

**Evidence:** `runs/review-arms/q377-2026-11-25/skill-pass/shared-block-stage2.md:627`, `runs/review-arms/q377-2026-11-25/skill-pass/security-review-2026-11-25.md:133`

---

## Claim 37: "The reviewer's brief aimed it at parsing and it found the header defect no skill agent looked for. The skill's security critic traced where repo text can reach an owner's write, which the brief did not ask for, and the last stage ran the trace to its end."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:97`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the brief's text and the reports. "Did not ask for" is read as "named no such check": the brief does state that registered repos are untrusted.
**Legibility-target:** for-orchestrator-synthesis

The brief asks for "parsing that silently drops or mis-reads a line", and its context line reads "registered repos are untrusted (no repo content may run code; git is hardened)" (`one-reviewer/original-brief-2026-11-24.txt`). The security critic's B3→B1 trace is at `security-review:66-68`.

**Evidence:** `runs/review-arms/q377-2026-11-25/one-reviewer/original-brief-2026-11-24.txt`, `runs/review-arms/q377-2026-11-25/skill-pass/security-review-2026-11-25.md:66-68`

---

## Claim 38: "such a loop on this unit would have cost about 0.18M (the early stop), then up to about 0.7M for a later loop pass …, then about 1.27M for the final one: near 2M, against the 0.31M the loop spent."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:99`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the arithmetic (X1) and the skill's loop rules. It does not establish that one later loop pass would have been enough.
**Legibility-target:** for-author

The parts are right. The policy needs "**2 consecutive clean passes** before merge" (`SKILL.md:450`), the delta scope is at `:111-119`, and the terminal pass runs Stage 2.5 (`:1037-1038`). The total is understated: 0.18 + 0.7 + 1.27 = 2.15M, and with the ledger's exact figures 174,617 + 707,386 + 1,267,118 = 2,149,121 up to 193,839 + 726,608 + 1,267,118 = 2,187,565 (X1). Precise version: "about 2.15M to 2.19M, about seven times the 0.31M the loop spent."

**Evidence:** `runs/review-arms/q377-2026-11-25/token-ledger.md:20-31`, `skills/code-review/SKILL.md:448-461`

---

## Claim 39: "The security critic listed the forged-line path as a candidate it had 'only partly traced' and did not route it for checking. The skill says to submit only claims a critic routes. I submitted it as a fourteenth claim, and the fact-check run reproduced it."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:103`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the critic's report, the skill's collect rule and the submitted list. It does not judge the choice.
**Legibility-target:** for-orchestrator-synthesis

The critic writes "remains only partly traced", and its route tags appear only on its endorsements (`security-review:66,77,83`). The skill says "Endorsements the critic scoped without a routing tag stay in its report as scoped prose — do not submit them" (`SKILL.md:1032-1034`). Item 14 reads "**security-reviewer** (stated in its report as only partly traced; submitted so it gets a verdict, not as an endorsement)" (`submitted-claims.md:22`).

**Evidence:** `skills/code-review/SKILL.md:1029-1034`, `runs/review-arms/q377-2026-11-25/skill-pass/submitted-claims.md:22`

---

## Claim 40: "The rule is that a fact-check 'Incorrect' is red when the code is what is wrong. … The skill's ladder then gives 'escalate to /pre-mortem' for three reds."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tier rule and the next-action ladder on this rubric. Ladder rules 1 and 2 do not fire: architecture ran with no Structural row, and the unit has 343 changed lines outside `docs/`, under the 400 gate.
**Legibility-target:** for-orchestrator-synthesis

The tier rule: "is 🔴 only when the *code behaves wrong*" (`references/rubric.md:390-392`). The ladder's rule 3: "**escalate to /pre-mortem** — … OR ≥3 🔴 items total" (`references/chat-synthesis.md:153-154`).

**Evidence:** `skills/code-review/references/rubric.md:390-398`, `skills/code-review/references/chat-synthesis.md:130-158`

---

## Claim 41: "Each agent read the shared context from a file as its first step; the skill says to put it in the prompt. The A8 runs did the same."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:105`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the skill's rule and the A8 record. It does not establish this run's actual dispatch prompts, which are not kept (only the block files are).
**Legibility-target:** for-orchestrator-synthesis

The skill says "Build the shared block **once** and include it **verbatim** in every agent prompt" (`SKILL.md:272-273`). The A8 record reads "each agent Read the byte-identical block file as its first step" (`runs/review-arms/a8-2026-11-20/results.md:97`).

**Evidence:** `skills/code-review/SKILL.md:270-273`, `runs/review-arms/a8-2026-11-20/results.md:96-97`

---

## Claim 42: "The override log was searched, not read in full (369 KB): by the changed paths and by `errexit`. Nothing matched."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:106`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the log as the review clone held it (at e69bb568) and a grep with the stated terms. It does not establish a category or substantive match under Step 3.5's rules 2 and 3.
**Legibility-target:** for-orchestrator-synthesis

`git show e69bb568:docs/reviews/override-log.md | wc -c` gives 368,937, which is 369 KB. At 13c1c792 the log is 387,494 bytes and holds six later `fix/board-answer-paste-on-early-stop` rows, but the clone did not have them. At e69bb568, `errexit` hits two rows, both from `feat/build-loop-u2a2` and `u2a3` on 2026-10-06. Neither names a file in this diff.

**Evidence:** `git show e69bb568:docs/reviews/override-log.md`, `skills/code-review/SKILL.md:175-181`

---

## Claim 43: "65 clusters, the three runs agreeing on 38 of the 59 that more than one run raised (64%)"

**Location:** `runs/review-arms/q377-2026-11-25/results.md:107`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the merged report's stability section and 38/59 = 64.4% (X1).
**Legibility-target:** for-author

The merged report reads "Clusters surfaced by two or three replicates: 59; all reporting replicates agreed on 38 of them (64%)" (`code-fact-check-report.md:1412`). Some of the 59 were raised by two runs, so "the three runs agreeing" overstates it. Precise version: "the runs that raised a cluster agreed on 38 of the 59 raised by more than one run."

**Evidence:** `runs/review-arms/q377-2026-11-25/skill-pass/code-fact-check-report.md:1409-1413`

---

## Claim 44: "One sentence was added to the reviewer's brief, telling it to read no repository outside its clone. The skill agents' shared context says the same."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:108`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the manifest and the shared block. The fresh brief's text itself is not kept.
**Legibility-target:** for-orchestrator-synthesis

The manifest reads "one sentence added (\"It is a standalone clone: read no repository outside it (not /workspace).\")" (`manifest.json:32`). The shared block reads "Read no repository outside it (not `/workspace`)." (`skill-pass/shared-block.md:7`).

**Evidence:** `runs/review-arms/q377-2026-11-25/manifest.json:32`, `runs/review-arms/q377-2026-11-25/skill-pass/shared-block.md:7`

---

## Claim 45: "The review record is in this directory, not under `docs/reviews/`, and nothing was appended to the override log."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:109`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the branch's diff against main. It does not cover the scratchpad.
**Legibility-target:** for-orchestrator-synthesis

`git diff --name-only 13c1c792 0c250706` lists only `runs/review-arms/q377-2026-11-25/…` and the research doc (paraphrased — no quote available because the claim is about which paths a diff touches, not a snippet).

**Evidence:** `runs/review-arms/q377-2026-11-25/`

---

## Claim 46: "Every probe `.bats` file in this directory carries a `.txt` suffix … (`grading/grade.bats.txt` fails on purpose, to print its output)."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:110`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a file-glob count and X2's exit. It does not establish which larger probe files were dropped.
**Legibility-target:** for-orchestrator-synthesis

`rg --files runs/review-arms/q377-2026-11-25 -g '*.bats'` gives 0 files, and `-g '*.bats.txt'` gives 10. Every G test ends with `false`, and X2 exits 1.

**Evidence:** `runs/review-arms/q377-2026-11-25/grading/grade.bats.txt:64-91`, `writeup-scratch/grade-main.out`, `writeup-scratch/run-ts.txt`

---

## Claim 47: "No agent process was left running when the passes ended (`ps` checked after the reviewer and after the last stage)."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:111`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** The claim is about process state at a past time. It does not cover the present: no bats or board process was running at my check.
**Legibility-target:** for-orchestrator-synthesis

No `ps` output was kept (paraphrased — no quote available because the claim concerns an uncaptured command). To verify it, the session's captured `ps` output is needed.

**Evidence:** `runs/review-arms/q377-2026-11-25/` (no ps log present)

---

## Claim 48: "D2, D3 and D4 are defects on main today. They are filed on the roadmap as agent work, with D4's scope question noted there."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:115`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the roadmap at 0c250706 and on main 13c1c792. It does not cover a later commit that may file them.
**Legibility-target:** for-author

The first sentence is true (Claim 5). The second is not: `git diff --name-only 13c1c792 0c250706` does not touch `docs/roadmap.md`. A search of the roadmap at 0c250706 for `core.worktree`, `mistyped`, `answer-file` and `Q-377` finds only the pre-existing measurement item (`docs/roadmap.md:42,54`) and the merged-unit lines (`:450,461`), with no D2, D3 or D4 item. Precise version: file the three items before merging, or change the sentence to future tense.

**Evidence:** `docs/roadmap.md:42-54`, `docs/roadmap.md:450-461`

---

## Claim 49: "The owner's choice (restore the policy, make the lighter review the rule, or hold) is a new entry in `docs/working/questions.md`, as the roadmap item says."

**Location:** `runs/review-arms/q377-2026-11-25/results.md:116`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `docs/working/questions.md` at 0c250706. A draft exists in the scratchpad (`scratchpad/q377/entry-draft.md`, written 00:09, after the commit) but is not in the repo.
**Legibility-target:** for-author

`docs/working/questions.md` is not changed on this branch (same `git diff --name-only`), and no entry for this choice is in it (paraphrased — no quote available because the claim concerns an absent entry). The roadmap item that asks for it is at `docs/roadmap.md:54`. Precise version: commit the entry before merging, or write "will be".

**Evidence:** `docs/working/questions.md`, `docs/roadmap.md:54`

---

## Claims Requiring Attention

### Incorrect
- **Claim 10b** (`results.md:12`): "nine documentation-accuracy rows" that only the skill pass produced. Five of the nine (A3, A4, A5, A8, A9) were also raised by a one-reviewer run. Only three or four are skill-only (A6, A10, A11, part of A7).
- **Claim 48** (`results.md:115`): D2, D3 and D4 are not filed on the roadmap at 0c250706.
- **Claim 49** (`results.md:116`): there is no new questions.md entry at 0c250706.

### Mostly Accurate
- **Claim 2** (`research…:71`): "ran as planned". The fact-check brief was written after the session saved the original report, and its item 1 names D1's path. Section 6 does not say so.
- **Claims 4 and 8** (`research…:74`, `results.md:10`): "every reviewer". The performance critic did not report D1, and three critics re-reported it from escalation E1.
- **Claim 11** (`results.md:12`): one-reviewer-only also covers the stale-line paste call (fresh m4) and the run-log guide gap (original minor 3).
- **Claim 13** (`results.md:23`): the skill pins opus for fact-check runs and only defaults critics to it.
- **Claim 22b** (`results.md:54`): the critics were handed D1 as E1.
- **Claim 23b** (`results.md:55`): r1 and r3 rated the research sentence Verified, not Mostly accurate. r1 said the missing-colon case is caught.
- **Claim 30b** (`results.md:86`): the flag-first nit was neither fixed nor recorded as left.
- **Claim 31** (`results.md:87`): add the board.sh header nit to "as happened", and m4 and the duplicate-key nit to "further".
- **Claim 32b** (`results.md:88`): add A12, the performance amber.
- **Claim 35** (`results.md:95`): the runs differed by three defects (D2, D3, D5), or two still on main, and the brief differed by one sentence.
- **Claim 38** (`results.md:99`): the sum is 2.15M to 2.19M, not "near 2M".
- **Claim 43** (`results.md:107`): the 38 of 59 is agreement among the runs that raised each cluster, not among all three.

### Unverifiable
- **Claim 21a** (`results.md:44`): "about 143 KB" read. SKILL.md and its references total 167,878 bytes, and the session's reads are not logged.
- **Claim 47** (`results.md:111`): no `ps` output was kept.

---

## Goal-Alignment Note

- Success criterion: A markdown report saved to /tmp/claude-1000/-workspace/99be37fe-f3b3-40e0-9c02-7906117fda32/scratchpad/q377/writeup-fact-check.md, structured per the code-fact-check skill.
- Answered: yes. Every number in "Short answer" and section 2 was recomputed. Every cell of both section 3 tables, the three section 4 rows, the section 5 loop arithmetic, every section 6 bullet, section 7, and the research doc's "What ran" section were checked against the records. D2, D3 and D4 were re-run on main.
- Out of scope: whether D4 is in scope under S1; the interpretive sentences in section 5 ("If it is the model, today's practice is already better …"); the research doc outside "What ran" (its `:81` "by two defects" repeats Claim 35's figure); re-running D1 or D5.
- Escalate: the fact-check brief's item 1 points at D1's "the board stopped" path, and the session saved the original reviewer's report (which holds D1) at 23:26:32, before dispatch. This bears on how much "found by all three fact-check runs" says about the skill's unaided catch. The author or the owner should decide whether section 6 records it. Section 7's two filings are also not in the commit.
- Decisions I made: I read "a different two" as a different pair, not disjoint sets (Claim 5). I judged section 4's one-reviewer rows by the rule the section states ("true and unfixed") and its skill row by the plan's test. I counted A11 (Accepted-immutable) out of the documentation ambers. I ran the grading probes in my scratch dir with only the D4 probe's output path changed.
