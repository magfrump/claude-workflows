Commit: aeeb02ee

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-single-live-option-entries (claude-workflows)
**Scope:** `docs/working/research-2026-12-22-single-live-option-entries.md` at aeeb02ee (diff base 48f27327)
**Checked:** 2026-12-22 (UTC)
**Total claims checked:** 33
**Summary:** 30 verified, 2 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Conventions used below:
- **RD** is the research doc. **QA** and **QF** are `docs/working/questions-archive.md` and `docs/working/questions.md` at 48f27327.
- **LOGS** is `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-single-live-option-entries/f2`. It holds the captured output and my scripts.
- Every executed command ran from the checkout above, except the probe in Claim 18, which ran in a throwaway repo.
- No claim matches a logged hallucination pattern. RD names `--check-answer` as `dev-cycle.sh`'s option, which is the correct form of the one near miss in that log.

---

## Claim 1: "26 merge entries … 11 gave no reason … reaches 4 of those 11. Of the 7 entries filed after it, 2 are of this kind."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:10`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with RD's table and the entry list; does not establish that a second reader would call the same 11 "no alternative".
**Legibility-target:** for-orchestrator-synthesis

A script over the table gives 26 rows, 11 "none" (9 before, 2 after), and 19 before / 7 after (paraphrased — no quote available because it is a tally over 26 rows).

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:38-65`

---

## Claim 2: Step 7 fixes the heading, the options and `How it was reviewed`; the Rules add `If you say no`

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 7's ready bullets and the "Attention is the budget" rule; does not establish that past entries obeyed them.
**Legibility-target:** for-orchestrator-synthesis

`skills/dev-cycle/SKILL.md:951-952`: "Every merge entry, and the record under every `merged` line, has one line `**How it was reviewed:** WHAT`". `:115`: "with a line `**If you say no:** WHAT`".

**Evidence:** `skills/dev-cycle/SKILL.md:109-120`, `skills/dev-cycle/SKILL.md:915-972`

---

## Claim 3: `Why it's yours` "appears in 8: Q-477 and the 7 filed after aea56a73"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:17`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 26 listed entries only; older entries (Q-380, Q-400) also carry the line.
**Legibility-target:** for-orchestrator-synthesis

A grep over the 26 entries returns Q-477, 483, 485, 486, 487, 488, 490 and 491 (paraphrased — no quote available because it is a file-list result).

**Evidence:** `docs/working/questions-archive.md`, `docs/working/questions.md`

---

## Claim 4: `approval` lands only on option 1 under the exact heading, and never reads the options table

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all of `approval()`; does not establish `--merge`'s later refusals.
**Legibility-target:** for-orchestrator-synthesis

`scripts/build-loop.sh:1999`: `"keep $1") ;;`. Every other answer returns 1. `:2006`: `[[ "$ANSWER_HEADING" == "$1 · $s" ]]`.

**Evidence:** `scripts/build-loop.sh:1980-2008`

---

## Claim 5: "`--check-answer` maps `[1]`, `[2]`, `[3]` to keep, drop, done whatever the table says"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers [1] and [3] with and without a table; [2] was read in the skill and gate code, not run.
**Legibility-target:** for-orchestrator-synthesis

The probe printed `keep Q-901` for a [1] entry with a table and `done Q-902` for a [3] entry with no table. Provenance is under Claim 18.

**Evidence:** `LOGS/log-probe.txt`, `skills/dev-cycle/SKILL.md:1000-1002`

---

## Claim 6: Owner profile statements (reads the question line, table and recommendation; skips evidence lists; "Is this mine to decide?"; Q-139 pain)

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:20`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the profile says; does not establish the owner's actual behaviour.
**Legibility-target:** for-orchestrator-synthesis

`docs/audiences/owner.md:94`: "Is this mine to decide?". `:108`: "They skip evidence lists". `:120`: "a "why it's yours" that doesn't match the table (Q-139)".

**Evidence:** `docs/audiences/owner.md:94`, `docs/audiences/owner.md:108`, `docs/audiences/owner.md:120`

---

## Claim 7: Command A gives 26 headings; `counts --since 2026-12-09` agrees, with 23 answered and 22 first options

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:32`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both commands on this checkout; does not check the medians.
**Legibility-target:** for-orchestrator-synthesis

- Commands: appendix A, and `bash scripts/questions.sh counts --since 2026-12-09`.
- 2026-12-22 01:08:26 UTC, exit 0.
- Output: 26 headings and `| merge | 26 | 23 | 22 | 0 | 4 |`.

**Evidence:** `LOGS/log-counts.txt`

---

## Claim 8: The 26-row table (answers, before/after, "Open points found")

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:38-65`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers answers, the filed column (each after-row and Q-477/Q-480 by command B, the rest by date), and every "review" and "unreviewed" label by command C and the quoted gate lines. Does not establish that each row lists every point, or Q-486's "none", which Claim 15a covers.
**Legibility-target:** for-orchestrator-synthesis

- Command C for all 26: `bash LOGS/c.sh LOGS`, 2026-12-22 01:08:42 UTC, exit 0.
- Code after the stamp appears exactly for Q-450, 453, 462, 464, 471, 483, 485, 487, 488 and 490, the rows labelled "unreviewed" without "(document)".
- No range lists a file resolved by hand.
- "review" matches the `open`, `unread` and `stale` lines of Q-453, 468, 483 and 487.
- Residue on the other "none" rows: some Deferred or Won't-Fix rows are borderline, not clearly limits of the merged result. They are Q-480's C9 and C23, and Q-460's C10. I read them as not counting.

**Evidence:** `LOGS/log-c.txt`, `docs/working/questions-archive.md`, `docs/working/questions.md`

---

## Claim 9: "21 answered (20 [1], one [2]), 5 open"; "148 answered, 144 with [1]"; the four others are Q-288, Q-380, Q-400 [3] and Q-462 [2]

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:69-72`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and the four IDs; does not re-derive older answers recorded in other formats.
**Legibility-target:** for-orchestrator-synthesis

- Command: `bash scripts/questions.sh counts --since 2026-01-01`, 2026-12-22 01:08 UTC, exit 0.
- Output: `| merge | 153 | 148 | 144 | 0 | 8 |`.
- A scan of the archived merge entries finds exactly those four with a non-[1] answer line.

**Evidence:** `LOGS/log-counts.txt`

---

## Claim 10: The bound reaches Q-465, 466, 467 and 480, where only the review-file rule refuses; Q-466 rewrote five shared files; the other five were held by a path rule

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:71`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `floor` with today's main plus the never line; does not replay the gate as of each filing date.
**Legibility-target:** for-orchestrator-synthesis

- Command: `bash LOGS/floor.sh LOGS`, 2026-12-22 01:08:43 UTC, exit 0.
- The four show only `docs/reviews/*` refusals. Q-466 shows five `M` ones.
- Q-441 and Q-445 are refused as `gate`, Q-469 as `instr`, Q-460 as `record` plus never. Q-442 is refused for a modified review record.

**Evidence:** `LOGS/log-floor.txt`, `scripts/lib/dev-cycle-read.sh:1046-1106`

---

## Claim 11: The evidence is second-hand; "the session's wording, not a quote"; no merge entry since 2026-12-15; 7 entries from one day

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:76`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the cited records and dates; does not establish the owner's view.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/cycles/cycle-2026-12-14.md:597`: "(the session's wording, not a quote)". The seven after-entries were all added on 2026-12-15 (paraphrased — no quote available because it comes from seven commit dates).

**Evidence:** `docs/working/cycles/cycle-2026-12-14.md:597`, `docs/working/dd-question-entry-beliefs.md:7`

---

## Claim 12: The floor does not refuse the files Q-487 (two of them), Q-490 and Q-491 name; on Q-490 and Q-491 only review files are held

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:80`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `floor` from this checkout; does not cover main after Q-487 merges, whose GATE_CODE would refuse `cc-exit-scan.sh`.
**Legibility-target:** for-orchestrator-synthesis

- Same run as Claim 10. `hooks/guard-trusted-writes.py`, `init-firewall.sh`, `cc-exit-scan.sh` and `install.sh` all print `not-refused`.
- Q-487's `scripts/` paths and skill file are refused.
- Q-486 and Q-488 make the same kind of statement about `skills/code-review/SKILL.md`. Theirs is correct (`REFUSED instr`), so RD's list of three is complete among the open entries.

**Evidence:** `LOGS/log-floor.txt`, `docs/working/questions.md` (Q-487, Q-490, Q-491)

---

## Claim 13: Brief quotes; Q-477's rule and its naming of `hooks/`; the rule was in image 554c19a7 when both were filed; the newest such brief is self-merge

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:82`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers ancestry, the cycle record and brief text; the image itself was not inspected.
**Legibility-target:** for-orchestrator-synthesis

- Guard brief `:35`: "Review, not self-merge: it changes an enforcement file … It is not held for review by choice." The firewall brief's `:28` has the same shape.
- aea56a73 is an ancestor of 554c19a7 (13:22 -0800). Both entries were added at 794e9ce9 (16:20 -0800).
- `docs/working/briefs/2026-12-22-auto-approve-narrowing.md:34`: "Policy: self-merge".

**Evidence:** `docs/working/briefs/2026-12-15-guard-taint-check-fail-closed.md:35`, `docs/working/cycles/cycle-2026-12-15.md:635`, `skills/dev-cycle/SKILL.md:1112-1127`

---

## Claim 14: The roadmap Idea runs the floor over a review brief's paths; `--check` prints no floor verdict for a review brief, and the skill gives no command that does

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the code path and recorded output; I did not run `--check` live.
**Legibility-target:** for-orchestrator-synthesis

- `scripts/build-loop.sh:1955` calls `srules` (which calls `floor`) only when `sm` is set. `:1902` sets `sm` only for a self-merge brief.
- Q-462's recorded lines confirm it: gate-code files print as `path`, not `deny`.
- `docs/roadmap.md:131`: "a check that runs the floor and the never globs over a review brief's paths".

**Evidence:** `scripts/build-loop.sh:1902`, `scripts/build-loop.sh:1949-1957`, `docs/roadmap.md:131`

---

## Claim 15a: "(Q-486's rubric also defers a wording row and a token-saving row, which I do not count as limits.)"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:100`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High (on the omission); Medium (on whether C1 must flip the cell)
**Verification mode:** static
**Scope:** Covers the Deferred rows of the rubric at 55d31cfd; does not decide whether the author would count C1 as a limit.
**Legibility-target:** for-author

Besides A1, the rubric defers six rows, not two: A2 (wording), C6 (token saving), and also C1, C2, C4 and C7. C1 describes how the merged script behaves:

> | C1 | `--text` makes a binary file's bytes changed lines: a 50 MB binary took 21.1 s against 0.18 s before 1ed1641f; about 280 MB would reach the 120 s timeout, which falls back to the full read | … | Deferred: override-log row 2026-12-15 (revisit trigger in the row) |

(`docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md` at 55d31cfd, "Consider" table, row C1; cells elided at "…"; rest of the table read.)

This matters because the last edit widened the "departs, limit" test to "a Deferred or Won't-Fix row of the rubric … names … a defect or limit in how the merged result behaves" (RD:95). Read literally, C1 is such a row. Q-484 [2] settled A1 only, and Q-486's entry text never mentions C1. So the "none" for Q-486 rests on an incomplete list.

If C1 counts, these figures move:
- "none" goes from 5 to 4, and named from 21 to 22.
- Label combinations go from 13 to 14 ("limit" alone would be new).
- Entries flagged without an alternative go from 6 to 7.
- "two have no open point" (RD:76) becomes one.

Fix: list the omitted rows and say why C1 does not count, for example that it costs time only and falls back to the full read. Or flag Q-486.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md:30-48` (at 55d31cfd), `docs/reviews/override-log.md:1148` (at 55d31cfd), `docs/working/research-2026-12-22-single-live-option-entries.md:95`

---

## Claim 15b: "Q-484 [2] chose to defer its gap"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:100`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers rubric row A1 only; does not establish that Q-484 settles any other deferred row.
**Legibility-target:** for-orchestrator-synthesis

Q-484 reads "Q-484: [2]", and its [2] row reads "**[2] Merge now, fix later** | Merge with A1 deferred".

**Evidence:** `docs/working/questions-archive.md` (Q-484)

---

## Claim 16: "Of the 26 branches, 22 changed their own research doc after the last review pass"; Q-466's "60 changed lines … harness commands included"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:102`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each brief-stem research doc, first-parent non-merge commits after the stamp; does not weigh how large each change was.
**Legibility-target:** for-orchestrator-synthesis

- Same run as Claim 8, plus a per-doc commit count. All but Q-445, 465, 468 and 480 changed.
- Q-466: `36 insertions(+), 24 deletions(-)`, and the diff edits `run-probe.sh` and `run-all.sh` in the doc's appendix.

**Evidence:** `LOGS/log-c.txt`, `LOGS/own.txt`

---

## Claim 17a: "nothing open on 5 entries … flags 6 … flags all 15"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with RD's table as printed; does not establish Q-486's cell (Claim 15a), which would make it 4 and 7.
**Legibility-target:** for-orchestrator-synthesis

The tally gives 5 none, 21 named, 15 of 15 flagged, and the same six IDs (paraphrased — no quote available because it is a script tally over the table). Q-460's removed checklist gate served the retired loop's round claim, as stated.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:38-65`, `docs/working/cycles/cycle-2026-12-14.md:666`

---

## Claim 17b: "none would read "none"": Q-288, Q-380, Q-400, Q-462

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:104`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the four entries say; Q-462 stays flagged by "unreviewed" even if "removes" is contested (Claim 25b).
**Legibility-target:** for-orchestrator-synthesis

- Q-288: "**A numbering clash to know about.** … answer this one **[3]**".
- Q-380: "**My read: do not merge it as it stands.**"
- Q-400: "with three amber rows open". Its gate lines show A10, A11 and A13.
- Q-462 removes the digest check.

**Evidence:** `docs/working/questions-archive.md` (Q-288, Q-380, Q-400, Q-462)

---

## Claim 18: Gate facts from a scratch repo (new line passes both; no-table entry still read; batch heading approves no tip; `seen` reads as no option)

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:164-170`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `questions.sh check` and `--check-answer`; the batch-heading refusal was read in `approval`, not run, as RD says.
**Legibility-target:** for-orchestrator-synthesis

- Reproduced in a throwaway repo at `LOGS/repo` (since removed), 2026-12-22 01:09:22 UTC, exit 0.
- Commands: `questions.sh check` and `dev-cycle.sh --check-answer Q-901 … Q-905`.
- Output: `structure valid, indexes current`, `keep Q-901`, `done Q-902` (no table), `keep Q-903` (batch), `unrecognized Q-905` (seen).

**Evidence:** `LOGS/log-probe.txt`, `scripts/build-loop.sh:2006`

---

## Claim 19: "Over the 26 entries it would read "none" 5 times and name open points 21 times, in 13 different combinations of the table's labels."

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:185`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count against the table and the draft's wording rules; does not include the effect of Claim 15a.
**Legibility-target:** for-author

21 named and 13 combinations are exact ("(document)" counted as its own label; 12 without it). The "none" count no longer matches the draft's wording for Q-486. RD:235-236 says: "With no point, none "not checked" and none settled, WHAT is "none that the record shows"; with only settled ones, "none open; settled by you: ..."."

Q-486 has a settled point, so its line would use the second form. Precise version: "none that the record shows" 4 times, "none open; settled by you" once, open points named 21 times.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:61`, `docs/working/research-2026-12-22-single-live-option-entries.md:100`, `docs/working/research-2026-12-22-single-live-option-entries.md:231-236`

---

## Claim 20: The draft's three git commands do what the text says

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:212-217`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three commands on the 26 ranges, d6395450 and Q-487's branch; does not cover a branch merged from a side branch other than main.
**Legibility-target:** for-orchestrator-synthesis

- Merges command with `-c log.showSignature=false`, 2026-12-22 01:08:41 UTC, exit 0.
- `d6395450^1..d6395450`: lists `test/auto-approve-allowed-commands.bats` with `--sparse`, nothing without it. For PATHS that merge equals its first parent, so it did keep its own side.
- `dffa3867..b6bbb898`, which includes fe2dd03c: lists `scripts/lib/dev-cycle-read.sh`.
- Five ranges holding other merges (Q-453, 470, 477, 480, 485) list nothing, so `--sparse` gave no false hit.

**Evidence:** `LOGS/log-merges.txt`, `LOGS/log-c.txt`, `LOGS/own.txt`

---

## Claim 21: The draft block fits the skill and the grammar, and each bullet has one meaning

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:205-246`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers contradictions with step 7, step 8, step 10, the Rules and the rubric check's line kinds; does not establish how a cycle would apply the judgment points.
**Legibility-target:** for-author

I found no contradiction:
- `unread` splits cleanly between "a fault in the file" and "a failed read", as `skills/dev-cycle/SKILL.md:920-921` does.
- The "`8.` line" reason exists (`:1125-1126`: "as `(review: REASON)`").
- The [3] text adds to "the answer's note goes back to the loop" and does not conflict with it.

One soft spot: "the newest rubric the gate read" is unclear when the gate's only line for it is `unread … line 25`, as in Q-468. That rubric still has a usable `Commit:` line.

**Evidence:** `skills/dev-cycle/SKILL.md:895-972`, `skills/dev-cycle/SKILL.md:1110-1132`, `scripts/lib/rubric-check.sh:281-361`

---

## Claim 22: The three clauses' anchors, and that the false sentences "sat in this note's place"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:251-253`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the quoted anchors and that `init-firewall.sh` and `guard-trusted-writes.py` are none of the three kinds; does not establish that three kinds are all the floor refuses.
**Legibility-target:** for-author

- `skills/dev-cycle/SKILL.md:926-928`: "and a note on each path that is an instruction or prompt file, a dot path or gate code, which self-merge's floor would have refused (rows 680, 683)".
- The step 10 final message holds "a plain line on what each asks (merge entries marked; several open ones".
- Residue: the floor also refuses records. Q-445's and Q-460's entries named `docs/failure-patterns.md` and `docs/decisions/` as floor-refused. "Those three kinds only" would stop the note from saying so, or could be read as the floor's full list.

**Evidence:** `skills/dev-cycle/SKILL.md:924-928`, `skills/dev-cycle/SKILL.md:1466-1468`, `scripts/lib/dev-cycle-read.sh:1090-1106`

---

## Claim 23: The Q-491 example

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:259-264`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers commits after 0fc972f7, the brief's reason and the rubric's deferred rows; those rows (C2 to C4) concern other records, not the merged comment.
**Legibility-target:** for-orchestrator-synthesis

After the stamp there is only d57fec3f plus the marker. It touches review records, the brief (2 lines) and the research doc. The brief's words match: "it changes an enforcement file under `devcontainer-config/`".

**Evidence:** `docs/working/briefs/2026-12-15-firewall-residual-gradle-front-end.md:28`, `LOGS/log-c.txt`

---

## Claim 24: The Q-488 example

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:266-271`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 42 lines, the two files, row A20 and the brief's reason; the entry's overlap with Q-486's branch is not shown in the example.
**Legibility-target:** for-orchestrator-synthesis

6cfd5a3d is 27+15 in `skills/code-review/SKILL.md` and `test/skills/code-review-report-names.bats`. Rubric A20 supports the loop attribution: "each loop's terminal pass runs the full panel at k=3 and never short-circuits".

**Evidence:** `docs/reviews/code-review-rubric-2026-12-15-critic-report-names.md:58` (at 8386920a), `docs/working/briefs/2026-12-15-critic-report-names.md:42`, `LOGS/log-c.txt`

---

## Claim 25a: The Q-462 example: "10 changed lines … (43d30b21, a comment and skill text)"; gate code "`scripts/dev-cycle.sh` and three other files"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:278`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count, the files and the REASON order; not the "no answer of yours" clause (Claim 25b).
**Legibility-target:** for-orchestrator-synthesis

43d30b21 under PATHS is `2 files changed, 5 insertions(+), 5 deletions(-)`: a header comment in `rubric-check.sh` and step 9 text. The other gate files are `landings.sh`, `rubric-check.sh` and the dev-cycle skill. The heading is `merge-gate-`, so the gate-code reason comes first.

**Evidence:** `LOGS/log-c.txt`, `docs/working/questions-archive.md` (Q-462)

---

## Claim 25b: "the cycle proposed removing this check, and no answer of yours asks for that"

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:278`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the owner answers on the default branch about this check; does not establish that the owner meant to approve removing it.
**Legibility-target:** for-author

No answer requests the removal in so many words, and the owner did choose [2]. But the owner approved the check itself on Q-353 [1], and that entry said it would retire:

> The skill's step 4 files each listed landing as a post-hoc review item and records the count; the step removes itself after ten days of zero.

(QA:9507, inside the "What changes" bullet; whole entry read. Heading `Q-353 · merge-gate-2026-11-20-out-of-loop-landings-93e88269fbd1`, answer `Q-353: [1]`.)

So the absolute wording leaves out the one owner answer that bears on it. Precise version: "the cycle proposed removing this check; your Q-353 [1] approved a step that 'removes itself after ten days of zero', but no answer asks for the digest section to go."

This also matters for the test. A cycle applying "no owner answer asks for it" could read Q-353 [1] as settling the point. That would drop "removes" on the only real [2] the test was written around. The entry would still be flagged by "unreviewed".

**Evidence:** `docs/working/questions-archive.md:9497-9507`, `docs/working/questions-archive.md:14688`

---

## Claim 26: The original Q-462 said "The cycle filed this removal itself" below "If you say no", and named 43d30b21 only for the test suite

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:280`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the entry's text only.
**Legibility-target:** for-orchestrator-synthesis

QA:14688: "The cycle filed this removal itself". The only mention of the commit is "The loop reports the full suite passed at 43d30b21 (2849 of 2849)."

**Evidence:** `docs/working/questions-archive.md:14686-14704`

---

## Claim 27: "What would have to change" (skill, bats pin, owner.md; no script change)

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:284-287`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the named files and pin; does not establish that no other bats case breaks once the text is placed.
**Legibility-target:** for-orchestrator-synthesis

- `test/scripts/build-loop-orchestrator.bats:1595` pins "line (below), and a note on each path".
- `docs/audiences/owner.md:136`: "From the question line, `If you say no` and the table alone".
- `docs/audiences/owner.md:53-54`: "The dev cycle adds the `**If you say no:**` line".
- I found no pin on the step 10 phrase or on "(rows 680, 683)".

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1583-1598`, `docs/audiences/owner.md:51-55`, `docs/audiences/owner.md:136-138`

---

## Claim 28: Gotchas (FP grep; Q-485 clean yet unreviewed; 78 files for Q-480; `--sparse` and d6395450; fe2dd03c; GATE_CODE on Q-487's branch)

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:299-305`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated fact; the git runs are those of Claims 8 and 20.
**Legibility-target:** for-orchestrator-synthesis

- The grep returns FP-184, FP-212 and FP-213, the last only by its `ref:`.
- `git diff --name-only 67c7415b 822bfd9a` outside `docs/` is 78 files.
- Q-487's rubric stamp is fe2dd03c itself, so a pass did review it.
- Its GATE_CODE adds `^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`, which is two paths.

**Evidence:** `docs/failure-patterns.md:326`, `docs/failure-patterns.md:354-355`, `LOGS/log-merges.txt`, `LOGS/log-c.txt`

---

## Claim 29: Follow-ups: the unit's policy is review; the roadmap Idea would not catch Q-487

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:309-312`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the floor result and the Idea's wording; does not establish how the Idea will be built.
**Legibility-target:** for-orchestrator-synthesis

The Idea speaks only "when neither refuses any of them" (`docs/roadmap.md:131`), and Q-487 has refused gate paths. `scripts/lib/dev-cycle-read.sh:1063` holds `^skills/dev-cycle/`.

**Evidence:** `docs/roadmap.md:131`, `scripts/lib/dev-cycle-read.sh:1063`

---

## Claim 30: Appendix commands A to D work as described

**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:338-351`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers A, C and D for the entries stated in Claims 7, 8 and 10; B was run for Q-477, Q-480 and the seven after-entries.
**Legibility-target:** for-orchestrator-synthesis

- All ran at exit 0, 2026-12-22 01:08 UTC.
- A printed 26 headings.
- D works with `ROOT_REAL`, `source`, `resolve_main` and `floor PATH STEM STATUS` as written.
- B gives "before" for Q-477 and Q-480 and "after" for the other seven.

**Evidence:** `LOGS/log-counts.txt`, `LOGS/log-c.txt`, `LOGS/log-floor.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 15a** (`docs/working/research-2026-12-22-single-live-option-entries.md:100`): Q-486's rubric defers six rows besides A1, not two. The omitted C1 (a 50 MB binary takes 21 s; about 280 MB hits the timeout) fits the widened "limit" rule. List it and say why it does not count, or flag Q-486 and move the dependent counts (5→4, 21→22, 13→14, 6→7).

### Stale
- None.

### Mostly Accurate
- **Claim 19** (`docs/working/research-2026-12-22-single-live-option-entries.md:185`): under the draft's own wording, Q-486 reads "none open; settled by you: …", so the plain "none" form appears 4 times, not 5.
- **Claim 25b** (`docs/working/research-2026-12-22-single-live-option-entries.md:278`): the owner's Q-353 [1] approved an entry saying the step "removes itself after ten days of zero". Say so in place of the absolute "no answer of yours asks for that".

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a code-fact-check report (standard schema) covering all eight "claims that particularly need checking" and any other checkable claim.
- **Answered:** all eight. Item 1 is Claims 1, 7, 9, 10, 16, 17a and 19. Item 2 is 8, 15a and 15b. Item 3 is 4, 5 and 14. Item 4 is 10, 12, 13 and 14. Item 5 is 17b. Item 6 is 22 and 27. Item 7 is 23 to 26. Item 8 is 20 to 22.
- **Out of scope:** whether the pick is right, and whether another reader would agree on "real alternative". The repo's hallucination log was not touched, and no Incorrect verdict is a fabrication.
- **Escalate:** Claim 25b bears on the test itself. "No owner answer asks for it" can be read as met by Q-353 [1], on the only real [2] case.
- **Decisions I made:** I read "none" cells as claims of completeness, because RD exempts only the named-point rows in practice. I judged Q-460's C10 and Q-480's C9 and C23 as not limits of the merged result.
