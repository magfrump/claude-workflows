Commit: 57528709

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-merge-entry-open-points (feat/merge-entry-open-points)
**Scope:** `git diff main...HEAD` (merge base ecc696df), `docs/reviews/` left out; commit messages 95abf87e and 57528709
**Checked:** 2026-12-24 UTC (local 2026-12-23)
**Total claims checked:** 24
**Summary:** 20 verified, 1 mostly accurate, 1 stale, 1 incorrect, 1 unverifiable

No defect found in the skill text or the test. All four non-verified claims are in the research doc. No claim matches a logged hallucination pattern.

**Provenance for every `executed` claim.** Git is 2.39.5. S = `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-22-merge-entry-open-points/r3`. `S/cmd.sh` extracts the command and the filter from the skill text itself, then runs them.

| Run | Command | cwd | Exit | UTC | Output |
|---|---|---|---|---|---|
| E1 scratch repo | `bash S/scratch.sh` | S/repo | 0 | 01:05:40 | `S/out-scratch.txt` |
| E2 real tips | `bash S/tips.sh` | worktree | 0 | 01:05:40 | `S/out-tips.txt` |
| E3 80 merges | `bash S/many.sh` | worktree | 0 | 01:05:40 | `S/out-many.txt` |
| E4 main not moved, and NUL byte | `bash S/extra.sh` | S/repo2 | 0 | 01:05:40 | `S/out-extra.txt` |
| E5 mutations | `bats -f 'Open points line on every merge entry' test/scripts/build-loop-orchestrator.bats` | S/mut (archive of HEAD) | per claim | 01:01:39 | `S/bats-*.txt` |
| E6 suite | `timeout 480 scripts/run-tests.sh --jobs 4 test/scripts/build-loop-orchestrator.bats` | worktree | 0, 76 ok, 0 not ok | 01:05:23 | `S/suite.txt` |
| E7 counts | `scripts/questions.sh counts --since 2026-01-01` over the 782b3b75 questions files | S/q | not recorded | 01:05:40 | `S/out-counts.txt` |

---

## Claim 1: "on merge entries, the `**Open points:**` line in place of `Why it's yours` (step 7 of `skills/dev-cycle/SKILL.md`)"; success test names the line

**Location:** `docs/audiences/owner.md:55-57`, `:138-140`, `:8-9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with step 7 and the grammar, and that both named places were edited; does not establish that an owner can in fact answer from those lines alone.

Step 7 says "in place of the grammar's `**Why it's yours:**` line" (`skills/dev-cycle/SKILL.md:982-984`). The grammar has `- **Why it's yours:** <what only the user can decide — omit if obvious>` (`global-instructions/CLAUDE.md:247`). The `Changes` note names exactly the two places edited.

**Evidence:** `docs/audiences/owner.md:52-57`, `skills/dev-cycle/SKILL.md:982-984`, `global-instructions/CLAUDE.md:247`

---

## Claim 2: F21 row: "bounded only by the cc-isolated container (...), `permissions.deny` and the hooks; ... cc-isolated has no Claude Code sandbox (decision-log rows 53 and 88)"

**Location:** `docs/working/plan-build-loop-handoff.md:149`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers byte identity with the source row and support from log rows 53 and 88; does not establish the container's live openness to each path named.

A `diff` of this row against the F21 row in the refresh doc's "For the dev cycle" 1 is empty. Row 88 says "cc-isolated keeps no Claude Code Bash sandbox" and "The boundary stays as row 53 records it for cc-isolated: `permissions.deny` and the hook, with no sandbox". Row 53 says "a glob spelling gets past both matchers anyway", which supports "Bash can get round them".

**Evidence:** `docs/working/plan-build-loop-handoff.md:149`, `docs/working/research-2026-12-22-threat-model-checks-refresh.md` ("For the dev cycle" 1), `docs/decisions/log.md` rows 53 and 88

---

## Claim 3: "replaces checks C2, C3 and C8, row R2, row R8's trigger and the "4-7 | R2" script line here; read it first"

**Location:** `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md:7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each item listed; does not establish that the list is complete. The refresh doc's opening also retires two clauses that repeat R2's old bound.

The words match the refresh doc's item 3: "(replaces checks C2, C3 and C8, row R2, row R8's trigger and the "4-7 | R2" script line)". The two unlisted places are the clause of §6's "Scope" bullet and the R2 clause of "Worth raising when filing".

**Evidence:** `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md:7,34,40,79`, `docs/working/research-2026-12-22-threat-model-checks-refresh.md:1` and "For the dev cycle" 2 and 3

---

## Claim 4: "Every rule of the draft holds, or its loss is named below", with the departures list

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:18`, `:59-78`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a clause-by-clause comparison of the draft's paragraph and four clauses with the skill; does not establish that every wording change is listed.

I found no lost rule that goes unnamed (paraphrased — no quote available because the comparison spans about 90 lines across two files). Three small unlisted changes lose nothing:
- An earlier approval is "named by its Q-ID", where the draft had it "quoted here".
- `--no-color` is added to the command.
- The `git show 'TIP:PATH'` reading command is added.

**Evidence:** `docs/working/research-2026-12-22-single-live-option-entries.md:203` onward, `skills/dev-cycle/SKILL.md:982-1026`

---

## Claim 5: "H1 to H4 rule out nothing below: no option adds a gate or a script."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:33`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the stated reason only; does not refute the conclusion that H1 to H4 rule out no option, and changes no choice made.

The first table under that sentence has option d, "A script or a gate line that prints them", rejected because "the brief rules out script changes". So one option does add a script or gate line. The accurate form is "no kept option adds a gate or a script". Impact is low: one clause in a working doc.

**Evidence:** `docs/working/research-2026-12-22-merge-entry-open-points.md:33`, option d in the table under choice 1

---

## Claim 6: "`--full-history` stays although removing it changed no output on git 2.39.5"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the new test's fixture on git 2.39.5; does not re-establish the claim on real tips or other git versions.

With `--full-history` cut from a copy of the skill, the new case still passes (E5, exit 0). So no test pins this flag, which fits the doc's account.

**Evidence:** `S/bats-no-full-history.txt`

---

## Claim 7: The tip table's "Printed" column, and "The first five rows and the last were run again with the command and filter the skill now has, with the same result"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:81-94`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all seven rows and that each of the first six STAMPs is the tip's rubric `Commit:` line; does not cover the "not merged" labels (Claim 8).

| Tip | Hashes followed by a `diff --git` line (E2) |
|---|---|
| 8386920a | 6cfd5a3d, 27 insertions and 15 deletions |
| b6bbb898 | 8e60e6c2, 9 and 2 |
| 6f47bd1b | 4365118b, 19 and 14 |
| f1ff9b7e | b74eb930, 7 and 5 |
| e3316992 | none |
| ab6ef295^2 | none; for its research doc alone, 64d62b3d, 49 and 39 |
| d6395450 | itself, one file; nothing at all without `--sparse` |

The command also prints bare hashes with no diff line. The table rightly leaves them out.

**Evidence:** `S/out-tips.txt`; the without-`--sparse` run of d6395450 was seen on the terminal only (0 bytes)

---

## Claim 8: "6f47bd1b (Q-501, not merged)" and "f1ff9b7e (Q-500, not merged)"

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:88-89`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the merge state at ecc696df, which this branch has merged in; does not affect the printed results, which hold with `MERGE^1`.

Both tips are ancestors of ecc696df but not of 782b3b75. They landed on 2026-12-23 as f54d2405 (`feat/cc-mod-check`) and 2105ca8b (`fix/override-log-silent-skips`). Following the table as labelled, with `refs/heads/main`, now prints nothing for either tip. The `MERGE^1` rule stated above the table now applies to them.

**Evidence:** `S/out-tips.txt` (last two blocks); `git merge-base --is-ancestor` for each tip against ecc696df and 782b3b75

---

## Claim 9: "Of the 80 newest build-loop merges, 68 have a rubric with a usable stamp. On all 68 ... named the same commits; 30 had at least one."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers commit and hand-resolved-merge lists for those merges at 782b3b75; does not compare the draft's separate side-branch check.

My own reimplementation printed `merges 80 usable 68 nonempty 30 differing 0`.

**Evidence:** `S/out-many.txt`, `S/many.sh`

---

## Claim 10: "With the skill of 782b3b75, the new case fails at "no single Open points paragraph", and the two updated cases fail at their changed phrase. With `--sparse`, `--remerge-diff` or `--not refs/heads/main` taken out of the command, the new case fails on the hashes."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:98`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers one flag removed at a time and the whole old skill; does not cover removal of `-a` from the filter, which the fixture (no NUL byte) does not exercise.

- **Unmutated:** exit 0.
- **Each of the three flags removed:** exit 1 at the `[ "$got" = ... ]` line, with the "want side ..., code ..., kept ..." message.
- **Old skill, new case:** "no single Open points paragraph".
- **Old skill, the two updated cases:** both fail as `missing:` followed by the changed phrase, one the step 10 clause and one the step 7 bullet.

**Evidence:** `S/bats-base.txt`, `S/bats-no-sparse.txt`, `S/bats-no-remerge-diff.txt`, `S/bats-no-not_refs_heads_main.txt`, `S/bats-old.txt`; the two updated cases' output was seen on the terminal only

---

## Claim 11: "gains 47 lines and 4,146 bytes (52 lines added, 5 removed; 129,448 to 133,594 bytes). The paragraph is 45 lines and 3,924 bytes of that, against the draft's 46 and 3,925."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:100`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all figures, and the earlier "42 lines, 3,565 bytes before review"; does not judge whether the size is justified.

`wc` gives 1540 lines and 129448 bytes at ecc696df, and 1587 and 133594 at HEAD; numstat is 52/5. The paragraph is 46 lines and 3925 bytes with its trailing blank line, so 45 and 3924 without. The draft is 46 and 3925 with no trailing blank. At cbab1902 the paragraph is 43 and 3566 with the blank, so 42 and 3565.

**Evidence:** `skills/dev-cycle/SKILL.md:982-1026`; `git diff --numstat ecc696df HEAD`

---

## Claim 12: "Its one behavioural defect, the missing `--sparse`, is fixed and tested."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:104`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what pass 2 found about how the command and filter behave; does not verify the 32-minute figure (the handoff commit says only "past the 30-minute limit").

`--sparse` is fixed and tested (Claim 10). Pass 2 also found a second, smaller behavioural fault. Rubric row A13 reads "A NUL byte in a patch makes the filter print no hashes, with exit 0". I reproduced it: without `-a`, grep prints only "binary file matches" and exits 0. It is fixed by `grep -aE` but not tested. The precise version is "its one red defect", or name both.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md` rows R1 and A13, `S/out-extra.txt`

---

## Claim 13: "The second dispatch merged main in and ran pass 3, the confirming one; the rubric (...) holds its result."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:104`
**Type:** Reference / Staleness
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the rubric as committed at HEAD; does not establish what pass 3 will conclude or that its result will be written there.

The sentence describes the pass now running. At 57528709 the rubric still reads "Commit: cbab1902", "Fact-check runs: 1, 2" and "INCOMPLETE: pass 2 of at most 3 did not finish". So the sentence is not true yet. Committing the pass 3 rubric settles it; if pass 3 does not finish, the sentence must change. The merge of main half is true (6ba26b0a).

**Evidence:** `docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md:1-14`

---

## Claim 14: "149 of 153 answers were [1] at 782b3b75, before the line existed."

**Location:** `docs/working/research-2026-12-22-merge-entry-open-points.md:129`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the repo's own counter over the 782b3b75 questions files; does not audit how the counter classes each entry.

The counter prints `| merge | 155 | 153 | 149 |` (opened, answered, first option).

**Evidence:** `S/out-counts.txt`

---

## Claim 15: "a `rubric` line reads `open` or `stale`, or `unread` for a fault in the file, or counts paths outside `docs/` with no rubric"; the docs-only `none`; "an `unread` line naming a failed read"

**Location:** `skills/dev-cycle/SKILL.md:988-990`, `:997-998`, `:1008-1009`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every line form `rubric_lines` can print; does not establish that an agent sorts each `unread` reason correctly.

`rubric_lines` (read whole) prints:
- `rubric $a: open $p $id $tier: $st`
- `rubric $a: stale $p: $nfix fix(...) commits on $br follow its last change in ...`
- `rubric $a: none: $br changes $code paths outside docs/ and adds or changes no code-review rubric under docs/reviews/`
- `rubric $a: none: $br changes only docs/, so no rubric is needed`

The `unread` forms fall into the two groups the paragraph uses:
- **File faults:** a bad line, no red or amber table, not a regular file.
- **Failed reads:** could not be read, parsed, sorted or listed.

`build-loop.sh` calls the function as its last step in `--check`.

**Evidence:** `scripts/lib/rubric-check.sh` (`rubric_lines`), `scripts/build-loop.sh:1947`, `:1964`

---

## Claim 16: "each hash followed by a `diff --git` line is one (under a merge, a file resolved by hand)"

**Location:** `skills/dev-cycle/SKILL.md:991-996`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cases below plus Claims 7 and 9, on git 2.39.5; does not cover octopus merges, submodule changes, a valid but wrong STAMP, or a tip main already holds.

In E1, main moved on after the last merge. The result was the expected set and no other:

| Case | Listed as unread? |
|---|---|
| Kept-ours merge | yes |
| Kept-theirs merge | yes |
| Hand-edited conflict | yes |
| Commit touching `docs/working/` and code | yes (only `c.txt` shown) |
| Side-branch commit | yes |
| Binary file; mode-only change | yes, both |
| Records-only commit | no (bare hash) |
| Clean merge of main; clean side merge; empty marker | no (bare hashes) |
| Main's own commits | not printed |

Without `--sparse` only the kept-ours merge is lost. In E4, with main still at the merged commit, it is found even without the flag. That matches the doc's "once main has moved past the merged commit".

**Evidence:** `S/out-scratch.txt`, `S/out-extra.txt`, `S/out-tips.txt`

---

## Claim 17: Borrowed terms: "a `--marker` skip", "an owner answer the Rules name", "its `deny` lines", "for a `merge-gate-` heading", "`Build-loop policy:` is review or unset", "the grammar's `**Why it's yours:**` line"

**Location:** `skills/dev-cycle/SKILL.md:983-984`, `:1008-1010`, `:1018-1020`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that each term exists with the meaning used; does not establish that each REASON case will arise in practice.

- **`deny` lines:** `rows+=("deny $a ${ss[$i]} $shown: $DENY")` (`scripts/build-loop.sh:1957`).
- **`--marker` skip:** `echo "skip $a: its marker could not be read"` and its siblings (`scripts/build-loop.sh:1389-1426`).
- **Owner answer:** the Rules list "a questions file's answer line, an answers file ... or a `docs/decisions/` record naming the owner's call, never a loop's branch or marker" ("One decision per entry"). This matches "WHERE its Q-ID and option, if any, and PATH:LINE".
- **`merge-gate-`:** step 7's own heading rule, keyed on GATE_CODE.
- **Policy unset:** `POLICY_LINE='policy review unset: ...'` (`scripts/build-loop.sh:1232-1239`).
- **`Why it's yours`:** `global-instructions/CLAUDE.md:247`.

**Evidence:** `scripts/build-loop.sh:1232-1239,1389-1426,1957`, `scripts/lib/dev-cycle-read.sh:1064`, `skills/dev-cycle/SKILL.md:121` onward

---

## Claim 18: "the reason on the `8.` line (for a failed check's fix brief, the `10.` line) of the record that wrote the brief"

**Location:** `skills/dev-cycle/SKILL.md:1021-1023`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with steps 8 and 10 as merged from ecc696df; does not establish that past records carry a reason in either place.

Step 8: "the record's `8.` line gives the path or the rule that refuses it, as `(review: REASON)`", and by-choice reasons go there too. Step 10, "The check's result": "its path and any review reason go on the `10.` line, as the `8.` line stays as it landed".

**Evidence:** `skills/dev-cycle/SKILL.md:1185-1191`, `:1532-1545`

---

## Claim 19: "being an enforcement file alone does not put a path there"

**Location:** `skills/dev-cycle/SKILL.md:937-938`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the floor function and one enforcement file; does not list which enforcement files are on the floor for another reason.

`hooks/live-verify-gate.sh:116` lists `init-firewall\.sh` as an enforcement file. The floor tests instruction rules, GATE_CODE, `docs/working/`, `docs/reviews/` and imports, but not the enforcement set. Calling `floor` in the worktree (about 01:06 UTC) gave exit 1 (not refused) for `devcontainer-config/init-firewall.sh`, and exit 0 for `skills/dev-cycle/SKILL.md`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1064`, `:1091-1108`, `hooks/live-verify-gate.sh:116`; output seen on the terminal only

---

## Claim 20: Step 10: "whose answer carries a note for the loop or is a merge entry's [3], or that offered [4] ... a bare [3] asks for what its row says"; "[3] and [4] start no new loop run"

**Location:** `skills/dev-cycle/SKILL.md:1505-1508`, `:1015-1017`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement between steps 7 and 10; does not cover a merge entry filed before this text ships, whose [3] row may not say what a bare [3] asks for.

Step 7 on a merge entry: "`done` re-dispatches it, naming the ID", where 3 reads as `done`. On an entry offering [4], an `unrecognized` answer "re-dispatches as `done`". Step 10 now passes every such [3], so the two agree. The last-dispatch sentence agrees with "A brief `--status` read with DISPATCHED 4 (the cap, D1) or more is never dispatched again".

**Evidence:** `skills/dev-cycle/SKILL.md:1015-1017`, step 7's "A merge entry:" bullet, `:1502-1525`

---

## Claim 21: Final message: "(merge entries marked, with their open points and anything not checked, if any; several open ones also as one block ...)"

**Location:** `skills/dev-cycle/SKILL.md:1565-1567`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the draft's clause and the paragraph's "not checked" form; does not require the final message to repeat settled points.

The draft's text is "(merge entries marked, with their open points and anything not checked, if any; …", and the skill has it word for word.

**Evidence:** `skills/dev-cycle/SKILL.md:1565-1567`, `docs/working/research-2026-12-22-single-live-option-entries.md` ("Four clauses go elsewhere")

---

## Claim 22: The new bats case's comments: "without --sparse git then skips the kept merge"; "Every hash above a "diff --git" line, and no other"; "A specimen of each form no real example showed ... An entry holding one answers as before"

**Location:** `test/scripts/build-loop-orchestrator.bats:1760-1821`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the comments and what the case proves (text pinned, command and filter taken from the skill, three entry forms still answered); does not prove kept-theirs, hand-edited or binary cases, `-a`, `--full-history`, or "the weightiest first".

The suite is green at HEAD, 76 of 76 (E6), and the mutations fail as in Claim 10. The fixture builds the four things its comment lists, in that order: a records-only commit, a code commit, a kept-side merge of main and a side-branch merge. None of the design doc's three examples shows a "not checked", settled or [4] form. Each specimen asserts `keep Q-120` from `--check-answer`.

**Evidence:** `S/suite.txt`, `S/bats-no-sparse.txt`, `test/scripts/build-loop-orchestrator.bats:1760-1821`

---

## Claim 23: 95abf87e: "Without it git skips a merge that kept the branch's own side once main has moved past the merged commit ... The test now moves main on and fails without the flag. The filter reads a patch with a NUL byte as text."

**Location:** commit 95abf87e
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the mechanism, the test, the NUL case and the history it cites; does not independently confirm that the third fact-check hung, beyond the handoff commit and the rubric saying so.

- **Mechanism and test:** Claims 10 and 16.
- **NUL byte:** with `-a` both hashes print; without it, none (E4).
- **"Two fact-check runs of review pass 2 found it":** the rubric's R1 cites r1 18b and r3 24a.
- **"cbab1902's 'keeps every rule'":** that commit says "the paragraph keeps every rule of the design doc's draft".

**Evidence:** `S/out-extra.txt`, `S/bats-no-sparse.txt`, `docs/reviews/code-review-rubric-2026-12-22-merge-entry-open-points.md` row R1

---

## Claim 24: 57528709: "Main now writes a failed health check's fix brief in step 10 and puts its review reason on the 10. line ... the test pins it."

**Location:** commit 57528709
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers step 10 on main and the pin; does not establish that any cycle has yet written such a brief.

For step 10's text see Claim 18. With the parenthesis cut from a copy of the skill, the new case fails: "missing or out of order: (for a failed check's fix brief, the `10.` line) of the record that wrote the brief".

**Evidence:** `skills/dev-cycle/SKILL.md:1541-1544`, `test/scripts/build-loop-orchestrator.bats:1760-1821`; the mutation's output was seen on the terminal only

---

## Claims Requiring Attention

### Incorrect
- **Claim 5** (`docs/working/research-2026-12-22-merge-entry-open-points.md:33`): "no option adds a gate or a script" contradicts option d of the first table. Say "no kept option". Low impact.

### Stale
- **Claim 8** (`docs/working/research-2026-12-22-merge-entry-open-points.md:88-89`): 6f47bd1b and f1ff9b7e are merged (f54d2405, 2105ca8b). The rows now need `MERGE^1`, since `refs/heads/main` prints nothing.

### Mostly Accurate
- **Claim 12** (`docs/working/research-2026-12-22-merge-entry-open-points.md:104`): pass 2 found two behavioural faults, not one. The NUL-byte fault (A13) is fixed but untested.

### Unverifiable
- **Claim 13** (`docs/working/research-2026-12-22-merge-entry-open-points.md:104`): "the rubric holds its result" is not true at HEAD. It becomes true once the pass 3 rubric is committed.

## Goal-Alignment Note

- **Success criterion:** a code-fact-check report on the claims in the branch's diff, structured per the code-fact-check skill, returned as your final message.
- **Answered:** all seven listed areas. The command and filter ran exactly as the skill writes them, on every case asked for and on all seven table rows. They listed every unread code commit and no other.
- **Out of scope:** main's own changes, the `docs/reviews/` records beyond what the claims cite, and the full test suite.
- **Escalate:** nothing blocks. Before the merge entry is filed, the pass 3 rubric has to be committed, or Claim 13's sentence is false.
- **Decisions I made:**
  - Claim 5 is Incorrect rather than Mostly accurate because the skill bars the softer verdict when a stated reason is refuted.
  - No hallucination-log entry: none of the non-verified claims is a fabricated symbol, and this pass is read-only.
  - Mutations ran in an archive copy under my scratch directory. The worktree is unchanged and no process of mine is left running.
  - A few outputs were seen on the terminal and not saved to a file; those claims say so.
