# Research: an approval carries to a new tip whose change against main is unchanged

Brief: `docs/working/briefs/2026-12-02-approval-carries-to-unchanged-tip.md` (at bf400096). Policy: self-merge. Branch: `research/approval-carries-to-unchanged-tip`. Paths: this doc and the brief's Status line.

Workflow: research-plan-implement (no plan gate), divergent design inline for the one design choice with 3+ options (the definition of "unchanged" and what the gate does with it), a pre-mortem on the pick, then pr-prep's Step 0 and review-fix loop. This unit builds nothing: no `scripts/`, `skills/`, `workflows/` or test change (brief, Out of scope).

Failure-pattern grep: `identity-by-value` (FP-161: two things compared by content where provenance was meant; this design deliberately keys an approval on content, so FP-161 is the shape to guard against), `stale`, `merge`, `textconv`, `repo-local` (FP-188: a hardened git call still honoured repo-local config; the comparison must run under the gate's own config, `gate_git`). No entry records an approval or tip-binding bug.

Probe scripts and their outputs were scratch (session scratchpad), not committed; every number below can be re-run from the commands quoted.

## 1. What the code does today (criterion 1)

Read at bf400096.

- **`--merge BRIEF --expect TIP --approved Q-NNN`** (`scripts/build-loop.sh`, header lines 518-600, code at the `merge)` case near the end and `approval()` near line 1844). `check_line` runs `--check`'s rules on the branch's live tip, refusing when it is not `--expect`'s full id (`refuse BRIEF: the tip of BR is SHA, not the expected EXPECT`). `approval()` then reads Q-NNN from the default branch's commit through `check_answer` (decision D8: an answer only in a working tree counts for nothing), needs option 1 (`keep`), and needs the heading to be exactly `Q-NNN · merge-STEM-SHA12`, or `merge-gate-STEM-SHA12` when the merge changes gate code (GATE_CODE), SHA12 being the tip's first 12 hex digits. Its comment says why: "exactly, so an answer for another brief, an older tip or a merge without the gate's code does not carry".
- **`--check`** computes TREE, the merge of TIP into main by `merge-tree` in the gate's own repository (no repo config, no checkout attributes; one union-merge exception for `docs/reviews/override-log.md`, `UNION_LOGS`), lists changed paths with `diff-tree --no-renames`, and runs the path rules, failure-pattern steps and rubric lines. `--approved` skips the S rules and checkout rule, not the N rules.
- **Step 7 of `skills/dev-cycle/SKILL.md`** (Collect). A review brief's ready tip gets one merge entry headed `merge[-gate]-STEM-SHA12` with the full `TIP:` in its body (row 673). A `keep` answer runs `--merge … --expect TIP --approved Q-NNN`, TIP "the full one the entry names, never the branch's live tip". A refusal for a conflict with main is an **auto send-back**: `Q-NNN=redispatch` on the brief's `Applied:` line, the loop merges main into its branch (F-009's permission) and ends ready at a new tip. Then "Nothing is read as the owner's answer: a review brief's new tip still gets its own merge entry", and in the merge-entry bullet: "`--approved` reads only [1], for one tip, so the new tip gets its own merge entry".
- **`docs/constraints.md`**: quoted in the dispatch; H1-H4 and S1-S11 are applied in section 4.
- **The questions** (`docs/working/questions-archive.md`). Q-349 [1] approved tip 0df118cd of the report-findings branch. Its `--merge` was refused for a conflict with main in `docs/failure-patterns.md`; the cycle sent it back; the loop merged main (3f11e220) keeping both FP lines, ended ready at 82c11016, and the cycle filed Q-361: "The gate only merges the exact tip you approved, so this new tip needs its own answer." The owner answered [1] again. Q-376 line B2 asked "when a branch you approved only merges main in, may your approval carry over without a second entry? It changes what your answer approves"; the owner's recorded words: "B2: yes absolutely."

## 2. Motive (S5): how often, and what the owner gets

Five merge entries in the archive are second asks for a branch the owner had already approved, all after an auto send-back for a conflict with main (found by searching for "approved … earlier tip"):

| Re-ask | Approved | What changed after the approval (per the entry) |
|---|---|---|
| Q-354 | Q-344, 47210f4b | two merges of main; conflict in `skills/dev-cycle/SKILL.md` resolved keeping both sides; one research-doc line |
| Q-361 | Q-349, 0df118cd | one merge of main; conflict in `docs/failure-patterns.md`, both lines kept |
| Q-375 | Q-373, fcc19d63 | merge of main with real code resolution, a new fix commit, a new rubric |
| Q-390 | Q-385, e062a15b | merge of main and two more review passes with code fixes |
| Q-394 | Q-389, d396a36f | merge of main; conflict in `docs/reviews/override-log.md`; a research-doc section |

That is 5 of the 52 merge entries opened from 2026-11-20 to 2026-12-02 (counted by heading and `Opened:` date in both questions files); the owner answered all five [1]. Q-375 and Q-390 carried new code and must still be asked under any definition. So the historical ceiling is 3 asks in those thirteen days (Q-354, Q-361, Q-394), each a re-read of content already approved. **The forward ceiling is 2.** The gate's own union merge of `docs/reviews/override-log.md` (`UNION_LOGS`, merged at f6571bd0, roadmap Next 2(c), Done) already landed before this pass: under it, Q-389's approved tip (and Q-385's) merges clean against its main (re-run by two review replicates: `merge-tree` with only the gate's union attribute exits 0), so a Q-394-shaped send-back no longer happens once that code is installed: it is on main, but the image sessions run today was built from 26824ebe, which predates it, until the owner installs the pending release (Q-392, open). What remains is a conflict a loop resolves by hand, in prose (Q-354, `skills/dev-cycle/SKILL.md`) or in a numbered log the union does not cover (Q-361, `docs/failure-patterns.md`). The owner prefers separate merge entries to batched ones (Q-323 [2]: "reading 1-2 things at a time rather than all in a lump"), so the saving is an entry that repeats one already answered, not a reshaping of entries. The status quo is still a valid outcome, but the owner's call is given (B2), so the question here is which definition, not whether.

## 3. "The change against main is unchanged", defined (criterion 2)

Notation: T1 the approved tip, T2 the new tip, M the default branch's commit at merge time, `mb(T) = merge-base(T, M)`. "The branch's change" is `diff(mb(T), T)`, the diff from the merge base that merge entries name for the owner (as `git diff main...T` in 24 of the 52, as a base-to-tip diff in most others; re-asks name the T1-to-T2 delta instead). It is what an approval approves today too: an approved T1 lands as `merge(T1, M)` against whatever main is at merge time, with no re-ask when main moved cleanly.

Each candidate definition was run over the five pairs above (probe: `git diff -U0 --no-renames --binary` from each tip's merge base, `index` lines dropped, each whole hunk header, git's function-context text included, replaced by `@@`; stripping only the positions leaves Q-354 differing in one header line, because the function context git prints after `@@` follows the surrounding text).

| # | Definition | Carries (of the 5) | What it lets through that the owner did not see |
|---|---|---|---|
| D1 | Same TREE: `merge(T2, M) == merge(T1, M)` | 0: T1 conflicts with M, the reason for the send-back (today's gate, with its override-log union, would merge Q-389's T1 itself, so no T2 would exist) | nothing new; but it never fires on the case it exists for |
| D2 | Same raw records: `diff-tree mb→T` identical, old and new blob per path | 0: in Q-361 both `docs/failure-patterns.md` and the brief itself differ (main edited the brief's `Applied:` line, so its old blob always differs after a send-back) | nothing |
| D3 | Same changed paths, same new blobs (or: every path that differs between T1 and T2 holds main's blob; candidate 4 of `docs/working/research-2026-11-19-generated-file-conflicts.md`) | 0: the resolved file holds both sides, so its blob is neither T1's nor main's | the paths' old content: the branch's blob could silently revert main's change to that file |
| D4 | Same `git patch-id --stable` (3 lines of context) | 0: the kept FP-188 line is now context next to FP-187 | whitespace: patch-id strips it (checked: `+  b` and `+b` give the same id), so an indentation change in Python or YAML passes |
| D5 | Same `-U0` patch with hunk headers reduced to `@@`, compared byte for byte, whole delta | 1 (Q-361) | where in a file the same lines land (placement); see below |
| D6 | D5, but the loop's own research doc `docs/working/research-STEM.md` may differ by added lines only | 3 (Q-354, Q-361, Q-394; 2 going forward, Q-394's case now merging at T1); refuses Q-375 (118 lines differ, a new rubric) and Q-390 (130 lines) | D5's placement, plus new text appended to the research doc |

What D5 and D6 let through, precisely:

1. **Placement.** The same added and removed lines, in the same order and the same hunk grouping, at different line numbers. A loop could resolve a conflict by putting the branch's line above main's instead of below, or (a deliberate act) move an added line into another function. In code, order can matter (two `return`s, two config keys of which the last wins).
2. **Interaction with main's newer content.** A function main renamed that the unchanged branch still calls. The status quo already lands an approved tip against a main that moved, with no re-ask, whenever the merge is clean, but the carry is not that case: it fires only after git found main and the branch editing the same region, and under `-U0` main's side of the resolution is invisible context. The interaction risk is concentrated exactly where the carry applies (the review's security critic, finding F1).
3. **(D6 only) The research doc's new lines.** Appended text, never executed, which the gate reads only for its failure-pattern lines (`fp_gaps` reads `Failure-pattern grep:` and `Failure-pattern skip:` from the tip) and later sessions read as context.

What none of them lets through: a changed or new path, a changed added or removed line (whitespace included, since bytes are compared), a mode, symlink-target or gitlink change (all appear as lines of the `-U0` patch), a binary change (`--binary` encodes it against the old blob, so a different old blob already refuses), a dropped side of a conflict (it shows as a `-` line against M), or a rename (`--no-renames`: both sides compared).

## 4. Divergent design (criterion 3)

**Problem.** After an approved merge is refused for a conflict with main and the loop merges main in, the owner answers a second merge entry for content they already approved. Fix that without approving anything the owner would want to see.

**Pre-generation grep.** The one prior pass is `docs/working/research-2026-11-19-generated-file-conflicts.md`: it deferred "approval carry-over" (its candidate 4, keyed on D3 over generated paths) behind a revisit trigger, and picked the auto send-back that now exists. Q-323 [2] carries forward: separate merge entries stay; no batching option is generated.

**Candidates.**

1. **Status quo**: keep re-asking; re-ask entries already say what changed since the approval (Q-361's "To see only what is new since your approval", the others in their own words).
2. **Carry on landing identity (D1)**: `approval()` accepts T1's entry for T2 when both merge to the same tree.
3. **Carry on blob identity (D2/D3)**.
4. **Carry on patch-id (D4)**.
5. **Carry on a positionless `-U0` patch, whole delta (D5)**.
6. **D5 with the research doc append-only (D6)**.
7. **Gate-side union for the failure-pattern list**: add `docs/failure-patterns.md` to `UNION_LOGS`, so an approved T1 whose only conflict is there lands itself, with no send-back and no carry. `UNION_LOGS`'s admission rule allows it: "Only a log whose rows carry no number, or whose numbers the gate checks for duplicates after the merge, may join" (`scripts/build-loop.sh:1343-1346`), and `fp_gaps` refuses a duplicate FP number the merge causes ("renumber the branch's entry", `:1729`), which is a loop-fixable auto send-back.
8. **Trust the loop's report**: the loop's marker says "byte-identical", and the cycle carries the approval on that line.
9. **Lazy consensus**: file the re-ask as a `you: fyi` that merges unless the owner objects within a day.

**Pruning by constraint** (hard: ✗ prunes; soft: ranks).

| # | H1 gate runs from its own copy | H2 fail closed | H3 hermetic | H4 re-checkable | Soft notes | Result |
|---|---|---|---|---|---|---|
| 1 | ✓ | ✓ | ✓ | ✓ | S10: spends 2 asks per 13 days going forward (3 on record) | survives (baseline) |
| 2 | ✓ | ✓ | ✓ | ✓ | S6: never fires on the send-back case (a send-back exists only because T1 conflicted with main under the gate's own merge): a step that cannot run | ✗ by S6, a soft constraint so strong here it is decisive: 0 of 5 |
| 3 | ✓ | ✓ | ✓ | ✓ | S6 likewise: 0 of 5 | ✗ |
| 4 | ✓ | ✗ whitespace changes pass unseen: an unmodelled input admitted, not refused | ✓ | ✓ | 0 of 5 anyway | ✗ (H2) |
| 5 | ✓ | ✓ | ✓ | ✓ | 1 of 5 | survives |
| 6 | ✓ | ✓ | ✓ | ✓ | 3 of 5 on record, 2 going forward; one more residual (research-doc text) | survives |
| 7 | ✓ | ✓ | ✓ | ✓ | S3: reuses the gate's existing union merge (roadmap Next 2(c), Done at f6571bd0) instead of a new trust rule; covers Q-361 only; a duplicate number refuses and goes back to the loop | survives |
| 8 | ✗ the loop's own words decide a gate | ✓ | ✓ | ✗ a judgment, not a re-checkable fact | | ✗ (H1, H4) |
| 9 | ✓ | ✓ | ✓ | ✓ | S10: a new recurring read; changes an approval to silence-as-consent, which B2 did not grant | ✗ by S10 and by the owner's question as asked |

**Tradeoffs among survivors** (1, 5, 6, with 7 as a complement):

```
                     carries   new residual      size     reversible
                     (forward: of the 5 on record, under main's gate; 6 with the conflict-path rule)
1 status quo           0       none              0        n/a
5 -U0, whole delta     1       placement         ~260     one revert
6 -U0, doc exempt      1       placement + doc   ~280     one revert   (Q-361; Q-354 refused: SKILL.md conflict)
7 union FP list        1*      none new          ~30      one revert   (*no carry: T1 lands)
7 then 6               1       placement + doc   ~310     two reverts  (6 then carries none on record)
```

Going forward, of the five re-asks on record (before the conflict-path rule below): Q-375 and Q-390 changed code (asked under any option); Q-394's case no longer arises (today's override-log union merges its T1); Q-361's case is removed by 7 or carried by 5 and 6; Q-354's case (a prose conflict in `skills/dev-cycle/SKILL.md`, kept both sides, one research-doc line) is carried by 6 alone.

**Decision: Path C, tentative pick "7 now, 6 behind a trigger".** The first draft of this pass picked 6 on Path A, counting 3 carries. The review's fact-check replicates found that the gate's override-log union (Done at f6571bd0, before this pass) already removes Q-394's case, and that 7 removes Q-361's at a tenth of the size and with no change to what an answer approves. What is left for a carry is Q-354's shape: a hand-resolved conflict whose change against main is otherwise unchanged, once in 13 days. And Q-354's conflict was in `skills/dev-cycle/SKILL.md`, gate code and the orchestrator's prompt file: the review's security critic (F1) showed a carry there would land a hand-merge of the gate's own instructions that neither the owner nor a reviewer read, so unit B below refuses a carry whenever a conflicted path is gate code or an instruction or prompt file. With that rule, none of the five re-asks on record would carry. Two things pull apart (the **axis of disagreement**: the owner's stated yes against the measured forward value):

- For building 6 now: the owner answered B2 "yes absolutely", and 6 is fully specified below, so building it later costs no new design.
- For deferring 6: none of the five re-asks on record would carry under the conflict-path rule; about 280 lines and a new trust rule (S1: an approval keyed on content, not tip identity, FP-161's shape) for about one ask in two weeks; S7 asks to measure before budgeting a saving, and 7 changes the count the motive rests on.

No stated preference settles this, so the tiebreaker is S8 and S5 (smaller units first; value in real use): build 7 as the next unit; build 6 when its trigger fires: **within 30 days of 7 merging, 2 or more re-asks for an approved branch whose change against main, outside its research doc, is unchanged by the D6 test and whose conflicted paths include no gate code and no instruction or prompt file** (the cycle can run the D6 test from section 3 by hand on each re-ask). The design below stays the build plan for 6 whenever it is built. Over 5, 6 adds one residual, appended research-doc text, which is the loop's own record of the merge and executes nothing; without it Q-354's case is not carried, since its loop recorded the merge in its research doc (the dispatch prompt asks for a note on each choice; it does not require a merge record).

**The question for the owner** (for the cycle to file): your Q-376 B2 "yes absolutely" asked whether an approval may carry to a tip that only merged main in. Two of the five re-asks since then would not happen under main's gate (live once you install the pending release, Q-392) plus a 30-line change (7). The other three would still be asked even with the carry: two changed code, and one resolved a conflict in the gate's own skill file, which the carry must not approve unseen. Build the carry now anyway, or wait until a case it would actually carry turns up twice?

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] 7 now, carry on trigger** (pick) | The failure-pattern list joins the gate's union merge; the carry is built if 2 carryable re-asks come in 30 days | none on record | a few re-asks you could have skipped |
| **[2] Both now** | 7, then the carry (two review units) | two merge entries for gate code | about 280 lines for a case not yet seen |
| **[3] Carry only** | The carry as designed, no union change | one merge entry | Q-361-shaped re-asks still cost a loop round trip |

Sub-choices (one line each, no 3-option fork):

- **Where T1's full id comes from**: a new `--carry T1` argument the cycle passes (it already reads the entry's full `TIP:`), checked against the heading's SHA12 and by ancestry; not parsed from the entry body, which would add a second reader of entries to the gate.
- **Ancestry**: T1 must be an ancestor of T2 (`merge-base --is-ancestor`), so a rewritten branch never carries; loops never rebase (dispatch rule).
- **Commit shape since T1** (only merges plus empty commits): not required; what lands is the delta, which D6 compares whole, and the research-doc commits of Q-354 and Q-394 are not merges.
- **Hunk boundaries**: kept (`@@` lines stay, positions stripped). Dropping them would add nothing Q-354, Q-361 or Q-394 need, and would let a hunk split differently.
- **Merge bases**: exactly one for each of T1 and T2 against M, else refuse (criss-cross histories are not modelled: H2).
- **Heading class**: today's check stays: GATE_CODE is computed on T2's merge, so a GATE_CODE list that grew since the entry was filed refuses the carry instead of widening it.
- **Code location**: next to `approval()` in `scripts/build-loop.sh`, which owns `gate_git` and VERDICT; a separate `scripts/lib/` file would split the approval rule across two files (S3).

**Falsifiable claim** (for 6, once built). Over the 30 days after it merges, every second ask for an approved branch whose code did not change is replaced by a `merged` line naming the carried approval, and no carried merge is later reverted or questioned by the owner for content added after the approval. Negative outcome: a carried merge the owner says they would have refused, or a re-ask for a branch whose only change was a merge of main.

## 5. Pre-mortem on candidate 6, the carry (criterion 4)

No upstream what-if analysis; narratives come from the design above. Prior art: candidate 4 of `docs/working/research-2026-11-19-generated-file-conflicts.md` noted it "weakens the TIP12 tie". The skill's default output file (`docs/reviews/pre-mortem.md`) is outside this brief's Paths, so the pre-mortem lives here.

**Bypass families** (ways a tip the owner did not see could land on an older approval): (a) content the comparison does not see: placement, the exempt research doc, anything git's diff can be configured to hide (textconv, external diff, `diff.ignoreSubmodules`, prefixes); (b) the wrong baseline: a merge base other than the one the owner's diff used, or several; (c) the wrong approval: another brief's entry, an older tip of the same branch with a different change, an entry whose class (gate or not) no longer matches; (d) history games: a rewritten branch, a T1 that is not an ancestor; (e) caller slips in step 7: passing the live tip as T1, carrying on an answer other than [1], or carrying a `[4] merge with ALT`; (f) the selection effect: the carry applies only where git found overlapping edits, so it concentrates on hand-resolved conflicts, worst in gate code and prompt files (security review F1); (g) the gate's own environment: `git_harden` exports `GIT_LITERAL_PATHSPECS=1`, which turns the research-doc exclusion into a literal file name (F2, fails closed), and the caller's `git -c` and `GIT_CONFIG_COUNT` pairs reach `gate_git` and can set `core.attributesFile`, textconv and `diff.external` (F4); (h) the exempt doc as gate input: an appended `Failure-pattern skip:` line is read by `fp_gaps` at T2 (F5, negligible: it needs fix commits with no net change).

**Narrative 1: the conflict resolved upside down.** Root cause: a send-back conflict in a shell script where both sides add a line at the same place; the loop keeps both but puts the branch's `set -e` guard after main's new early `exit 0`. The `-U0` patch against main is the same added line, so the carry passes. Chain: merged without an entry; the guard never runs on the new path; a later health check passes because no test covers the early exit. Observable: a bug report weeks later traced to a merge no entry described. Plausibility: Unlikely; severity: Medium. Mitigation: in the build plan, the carry's `merged` record line and the final message name every path that had a conflict in `merge(T1, M)` (`merge-tree --write-tree --name-only` of T1 and main lists them; today's refusal line names none, except one override-log path when its union merge is refused), so the owner sees "carried; conflict resolved by the loop in PATH" in the same place they read merged lines, and the send-back line (step 10 of the skill) names the order for logs and prose only ("your lines before the default branch's"); no fixed order is right for code, which narrative 6's rule keeps out of the carry for gate code.

**Narrative 2: a review round smuggled into the research doc.** Root cause: after merging main, a loop runs one more review pass, finds a bug, and records the fix plan in its research doc but puts the code fix in a later dispatch. Chain: the research doc only gains lines, the code delta is unchanged, the approval carries, the merged doc claims a fix that never landed. Observable: a research doc on main describing a change main does not have. Plausibility: Plausible; severity: Low (text only, no behaviour). Mitigation: the carry check refuses when the branch's `docs/reviews/` rubric differs (it is in the compared delta, so this already holds), and `test/scripts/build-loop-merge.bats` gets a case that a rubric-only change refuses the carry.

**Narrative 3: a config that hides the difference.** Root cause: the comparison is run with plain `git diff` in the caller's checkout instead of `gate_git`, and a repo `.gitattributes` names a textconv driver for `*.sh` that prints nothing. Chain: both deltas print as empty for that path, compare equal, and a changed script carries. Observable: none until someone diffs by hand. Plausibility: Unlikely (H1 and FP-188 already push every gate git call through `gate_git`); severity: High. Mitigation: the build plan's `carry_delta` runs only through `gate_git` with `--no-ext-diff --no-textconv --no-color --no-renames --binary --ignore-submodules=none --src-prefix=a/ --dst-prefix=b/`, and a bats case plants a textconv driver and `diff.external` through `GIT_CONFIG_COUNT`/`GIT_CONFIG_KEY_n` pairs (the channel that reaches `gate_git`; the repo's own config and attributes never do, so a test planting them there cannot fail) and asserts the carry still refuses a changed script, then is checked to fail with `--no-textconv` removed.

**Narrative 4: the baseline slides.** Root cause: part of T1's history reaches main through another branch (a shared commit), so `mb(T1)` moves forward and T1's delta shrinks; T2, which also lost those hunks, compares equal. Chain: the carry is correct here (what lands is what was approved, less what main already has), but a variant where several merge bases exist would compare against git's arbitrary pick. Observable: a carry whose recorded base differs from the one the entry's diff used. Plausibility: Unlikely; severity: Low. Mitigation: refuse when `merge-base --all` gives more than one base for either tip (bats case with a criss-cross history), and print both bases on the `merged` line.

**Narrative 5: the cycle carries the wrong answer.** Root cause: step 7 text says "carry from the brief's approved entry", and an orchestrator picks an entry answered `[4] merge with ALT` or an older entry for the same brief. Chain: `--approved` reads only `keep` and the heading binds STEM and T1's prefix, so the gate refuses; the cycle then files a merge entry as today. Observable: a refusal line in the record, no wrong merge. Plausibility: Plausible; severity: Low (fails closed). Mitigation: the skill text names the one entry to use (the ID on the brief's `Applied:` line as `Q-NNN=redispatch`, the item an approved merge's auto send-back writes), and `test/scripts/build-loop-orchestrator.bats` pins that sentence as it pins the GATE_CODE copy.

**Narrative 6: the gate's instructions merged by hand, unseen.** Root cause: a loop sent back after an approved merge resolves a conflict in `skills/dev-cycle/SKILL.md` by keeping both sides, with its sentence placed so it changes what an orchestrator step does; the `-U0` delta matches, step 10 told it to skip review, the carry lands. Chain: the next cycle iteration runs the merged instructions; the `merged` line names the path after the fact. Observable: a cycle doing something no entry described. Plausibility: Plausible (it is Q-354's exact shape); severity: High. Mitigation: `carry_ok` refuses when any path `gate_git merge-tree --write-tree --name-only MAIN T1` lists as conflicted matches GATE_CODE or is an instruction or prompt file the self-merge floor refuses (not `union_git`, which would hide a log conflict), with a bats case per class.

**Recommendations.** Must address before proceeding: narrative 6 (the conflict-path refusal) and narrative 3 (run only through `gate_git` with the flags named; a textconv test that can fail). Worth mitigating: narratives 1, 2 and 4 (record the conflicted paths on the `merged` line; rubric-only and criss-cross refusal tests). Acknowledged: placement within a conflict resolution (narrative 1's residual) and appended research-doc text, both written by an honest same-uid loop under S1, and both shown to the owner on the `merged` line rather than hidden.

## 6. For the dev cycle (criterion 5)

**Build plan, unit A (candidate 7; next):** `scripts/build-loop.sh`: `UNION_LOGS=(docs/reviews/override-log.md docs/failure-patterns.md)` and its header lines (`--check`'s union paragraph names the list); `test/scripts/build-loop-check.bats` and `test/scripts/build-loop-merge.bats`, where the override-log union cases live: the same cases for the new path (two branches each appending an FP line merge clean; a side that changes a line refuses; two sides taking one FP number merge and then refuse as a `fp_gaps` duplicate, which step 7 sends back). About 30 lines. GATE_CODE path, so a `merge-gate-` entry; like unit B it follows the loop now changing `scripts/build-loop.sh`. No skill text changes: step 7's auto send-back already covers the duplicate-number gap. From the security review: the `UNION_LOGS` comment names the coupling that keeps the admission rule true on every caller (`--land-cycle` runs no `fp_gaps`, and is safe only because `cycle_rules` refuses any change to `docs/failure-patterns.md`), with a bats case that `--land-cycle` refuses a chore branch appending an FP line that conflicts with main's (F6); and a bats case recording what happens to a mis-formatted entry (`- **FP-207:**`) that takes main's number, which `fp_nums`' pattern does not count (F7).

**Build plan, unit B (candidate 6, the carry; when its trigger fires or the owner answers [2] or [3]).** One review unit, after the loop now changing `scripts/build-loop.sh` and step 7 merges; GATE_CODE paths, so a `merge-gate-` entry.

1. `scripts/build-loop.sh`
   - Usage and header: `--merge BRIEF --expect SHA [--approved Q-NNN [--carry T1]]`; `--carry` takes a full 40- or 64-hex id, only with `--approved`. Header text (~15 lines) states D6 and its two residuals, as section 3 words them.
   - `carry_delta T`: the normalised delta, `gate_git diff -U0 --no-renames --binary --no-color --no-ext-diff --no-textconv --ignore-submodules=none --src-prefix=a/ --dst-prefix=b/ BASE T -- . ':(exclude,literal)docs/working/research-STEM.md'` with `GIT_LITERAL_PATHSPECS=0` for that call only (`git_harden` exports 1, which reads the exclusion as a file name; precedent `scripts/lib/si-commit.sh:39-41`), `index` lines dropped, each whole hunk header (`@@ -a,b +c,d @@` and the function context after it) rewritten to `@@`. Run under `LC_ALL=C`. About 12 lines.
   - `carry_ok`: T1 matches the heading's SHA12 (the existing `approval()` check, done against T1 instead of the tip); `merge-base --is-ancestor T1 T2`; exactly one merge base for each against MAIN_SHA; `cmp` of the two normalised deltas; the research doc at T2 is T1's with insertions only, by the existing `inserts_only` (numstat), with the same mode and type at both tips (a `-`-line parse would miss a removed `---` rule); no path that `gate_git merge-tree --write-tree --name-only MAIN_SHA T1` lists as conflicted matches GATE_CODE or is an instruction or prompt file the self-merge floor refuses (narrative 6). Each failure sets MERGE_WHY to a line that names it ("does not carry: the change against main differs in PATH…", "T1 is not an ancestor", "N merge bases"), and the cycle then files a merge entry as today. About 55 lines.
   - `approval()`: when CARRY is set, the heading check uses CARRY's prefix and then calls `carry_ok`; the merge message gains a third trailer `Build-loop-carried-from: T1`, which `log_class` must parse (the comment at `gate_msg` says its parser changes with it; without that, every carried merge reads as `other` in `--main-log`). About 20 lines.
   - Argument parsing and usage text: about 8 lines. Script total about 110.
2. `test/scripts/build-loop-merge.bats`: cases for carry merged after a keep-both conflict merge; refused for an extra code commit, a rubric-only change, a deleted research-doc line (a `---` rule among them), a research-doc mode change, a conflict in gate code and one in a prompt file, a whitespace-only change, a binary change, a non-ancestor T1, a criss-cross history, textconv and `diff.external` planted through `GIT_CONFIG_COUNT`; carried under `git_harden`'s environment (the gate's real position, log row 50); `--carry` without `--approved`, a heading for another tip; and the new trailer read by `--main-log`. About 145 lines.
3. `skills/dev-cycle/SKILL.md`
   - Step 7, **Auto send-back**: replace "Nothing is read as the owner's answer: a review brief's new tip still gets its own merge entry" with: a ready tip of a brief whose `Applied:` line holds `Q-NNN=redispatch` from an approved merge entry first runs `--merge BRIEF --expect TIP --approved Q-NNN --carry OLDTIP` (OLDTIP: that entry's full `TIP:`); `merged` adds `Q-NNN@TIP12=merged` and the record and final message say "merged on Q-NNN's approval, carried from OLDTIP12; conflicts resolved by the loop in PATHS"; a `does not carry` refusal files the merge entry as today, quoting it; any other refusal as today. About 8 lines.
   - Step 7, the merge-entry bullet: its "`--approved` reads only [1], for one tip" sits in the clause on a `[4]` answer and stays as it is (a `[4]` never carries); the `keep` sentence before it gains "(or, after an auto send-back, a later tip `--carry` accepts, as above)". 1 line.
   - Step 10, the "Sent back for you" line for a refused approved merge: add "Your approval was at OLDTIP12: if, after merging the default branch in, your change against it outside your research doc is the same as at OLDTIP12 (in a log or prose, keep both sides, your lines before the default branch's; a conflict in gate code or an instruction file never carries), say so in your research doc and run no new review round; the approval then carries. Any other change gets a new merge entry." This also settles the dispatch prompt's general "re-run pr-prep's review-fix loop" for this one case: a re-review of an unchanged change adds a rubric commit, which the carry refuses. About 3 lines.
   - `test/scripts/build-loop-orchestrator.bats` pins the step 7 sentence (~5 lines).

**Size**: unit A about 30 lines. Unit B about 110 lines of script, 150 of tests and 12 of skill text, ~270 in all, under the ~400-line cap (log row 62). `scripts/build-loop.sh` is not one of the files S8 freezes, but it grows; unit B should not grow it past the carry itself. The send-back text is the skill's (step 10), not `--prompt`'s: `--prompt` prints one generic dispatch prompt and reads no `Applied:` line, so no prompt code changes.

**Owner call needed**: the one question above (build the carry now or on its trigger), with [1] as the interim. Unit A needs none: it is the Q-376 B5 "yes" (union-merge the append-only logs) applied to one more append-only log the gate's own rule admits. If the carry is built, a narrower reading of B2 would raise a second question, not asked now: may an approval carry when the loop also appended a note to its research doc (Q-354's case), or only when every file is unchanged (Q-361's)? Default: the doc exemption stands.

## 7. Verification of this unit

- `scripts/hermeticity-lint --root .` and `scripts/health-check.sh` on this branch (criterion 7): results in the commit that sets the brief to done.
- Review: pr-prep's review-fix loop on this doc (a docs-only diff).
