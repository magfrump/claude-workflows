# Research: how a merge entry shows that only [1] is live

- **Goal**: Decide how a merge entry whose only live option is [1] should show that to the owner, and draft the change, without making it.
- **Problem framing**: A merge entry never says, near its top, which option is a real alternative, so the owner has to infer it from a table that looks the same either way. Considered and discarded: "entries with nothing to decide should not be filed" (how many entries reach the owner is watch Q-381's subject in `docs/working/watching.md`, and the gate needs an answered entry to merge).
- **Project state**: this branch delivers research only · design pass of the roadmap item "show on a merge entry when nothing but [1] is live" · the build that follows waits on Q-487, whose branch changes the same skill file (cite: docs/working/briefs/2026-12-22-single-live-option-entries.md)
- **Task status**: complete (pick made on Path A; the build is a separate unit)

## Summary

- **Motive: real but modest.** 26 merge entries were opened since 2026-12-09. On the text alone, 11 gave no reason to pick anything but [1]. The rule that bounded "review by choice" (aea56a73) reaches 4 of those 11. Of the 7 entries filed after it, 2 are of this kind.
- **Pick: one line on every merge entry**, `**Your call:** WHAT`, right after "If you say no". It names each open point and the option that acts on it, or says "none that the record shows" and why the entry exists. It takes the place of the `Why it's yours` line.
- **Found on the way:** two open entries, Q-490 and Q-491, say the self-merge floor refuses their files. The gate's own `floor` function does not refuse them. The new line has to quote the rule that holds the branch, which would have shown this.

## What exists

- Step 7 ("Collect") of `skills/dev-cycle/SKILL.md` writes a merge entry for a review brief's ready branch, and for a self-merge brief whose paths the gate refuses. It fixes the heading, the options ([1] merge, [2] drop, [3] changes needed, and [4] for a loop's pick) and the line `How it was reviewed`. The Rules bullet "Attention is the budget" adds `If you say no`. [observed]
- `Why it's yours` comes from the global instructions' entry grammar ("omit if obvious") and sits below the table. In the 26 entries it appears in 8: Q-477 and the 7 filed after aea56a73. [observed]
- `--approved` in `scripts/build-loop.sh` (function `approval`) lands a merge only when the answer reads as option 1 and the entry's heading is exactly `Q-NNN · merge-STEM-SHA12` (or `merge-gate-…`). It never reads the options table. [observed]
- `--check-answer` maps `[1]`, `[2]`, `[3]` to keep, drop, done whatever the table says. [observed]
- The owner's reader profile, `docs/audiences/owner.md`: they read the question line, the table and the recommendation, skip evidence lists, and ask first "Is this mine to decide?". One of its listed pains is a "why it's yours" that does not match the table (Q-139). [observed]

## Invariants

- One heading per merge entry, in the form above, with [1] meaning merge at the named tip. [observed]
- The words come from the cycle, a model, so they may inform and never gate (constraint H4 in `docs/constraints.md`: a model's judgment is a detector, never an enforcement step). [observed]
- An entry holds one decision and reads from one screen (the skill's "One decision per entry" rule). [observed]

## Criterion 1: the motive

### The entries

Rule for the list: every heading `### Q-NNN · merge-…` in the two questions files at 48f27327 whose `Opened:` is 2026-12-09 or later (command A in the appendix). `scripts/questions.sh counts --since 2026-12-09` agrees: 26 merge entries opened. (Its 23 answered and 22 first options also count entries opened earlier.)

Rule for "real alternative": the entry's text gives a reason specific to this unit for picking that option. Template wording ("your note goes back to the loop") is not one. This is my reading, one reader, not a measurement.

"Before" and "after" compare the commit that added the entry to the default branch with aea56a73 (command B). The last column lists the points of criterion 2's test that I found, not necessarily every one that holds.

| Entry | About | Answer | Filed | Real alternative on the text | Open points found |
|---|---|---|---|---|---|
| Q-441 | counts skips an entry | [1] | before | none | pick |
| Q-442 | review of a hand merge | [1] | before | none | none |
| Q-445 | counts refusal tests | [1] | before | none | pick |
| Q-450 | closing line for file answers | [1] | before | [3]: last fix unreviewed | unreviewed |
| Q-452 | first-open tool | [1] | before | [2] and [3]: two more review rounds offered | pick |
| Q-453 | first-open wiring | [1] | before | [3]: security fix unreviewed | gate, unreviewed |
| Q-460 | dead-text sweep | [1] | before | none | none |
| Q-462 | remove the out-of-loop check | **[2]** | before | [2]: the cycle's own idea to remove a check | unreviewed, removes |
| Q-464 | baseline arm | [1] | before | [3]: restore five overwritten reports | unreviewed |
| Q-465 | which code-review runs | [1] | before | none | none |
| Q-466 | permission re-test | [1] | before | none | none |
| Q-467 | mod-gap probe | [1] | before | none | not undone by a revert |
| Q-468 | go-ahead probe | [1] | before | [3]: run the untested variant | gate |
| Q-469 | fact-check report names | [1] | before | none: a hard constraint rules the others out | pick |
| Q-470 | fix-drift replay | [1] | before | [4] | pick |
| Q-471 | lite-review parser | [1] | before | [3]: hold the instruction-file edit for the host check | unreviewed |
| Q-473 | Sonnet pin | [1] | before | [4] | pick |
| Q-477 | bound review by choice | [1] | before | [4] | pick |
| Q-480 | go-ahead probe, new tip | [1] | before | none | none |
| Q-483 | git exec-state check | [1] | after | [3]: a change made without asking | gate, unreviewed, pick |
| Q-485 | range line | [1] | after | [3]: last fix unreviewed | unreviewed |
| Q-486 | override-log pre-filter | open | after | none: Q-484 [2] settled its gap | none |
| Q-487 | exec-state, new tip | open | after | [3]: a new residual | gate, unreviewed, pick |
| Q-488 | critic report names | open | after | [3]: last fix unreviewed | unreviewed |
| Q-490 | write guard fails closed | open | after | [3]: last fix unreviewed | unreviewed |
| Q-491 | firewall comment | open | after | none | none |

### The counts

- Answers: 21 answered (20 [1], one [2]), 5 open.
- No real alternative: 11 of 26. That is 9 of the 19 filed before the bound and 2 of the 7 after.
- The bound reaches 4 of the 11: Q-465, Q-466, Q-467 and Q-480, which were review by choice with no other rule holding the work. The other pre-bound five (Q-441, Q-442, Q-445, Q-460, Q-469) were held by a path rule, so the same work would be filed again today.
- All merge entries so far: 148 answered, 144 with [1] (`scripts/questions.sh counts --since 2026-01-01`). The four others are Q-288 [3], Q-380 [3], Q-400 [3] and Q-462 [2].

### Is the motive real?

Yes, in a narrow form. The bound did not remove most of these entries. The 5 now open look alike, while one of them has a settled gap, one has nothing open and three have an open point. The evidence that the owner has trouble telling them apart is second-hand: `docs/working/dd-question-entry-beliefs.md` states it, and the 2026-12-14 cycle record notes that this is the session's wording, not a quote. No merge entry has been filed since 2026-12-15, so the after-bound sample is 7 entries from one day.

### The floor claim in Q-490 and Q-491

Both entries say "Paths self-merge's floor refuses", naming `hooks/guard-trusted-writes.py` and `devcontainer-config/init-firewall.sh`. I ran `floor` from `scripts/lib/dev-cycle-read.sh` on the changed paths of the entries' branches, and matched the `Self-merge never: workflows/` line by hand (command D). It returns "not refused" for both files. Nothing else on those two branches is held except review files, which are named after the branch rather than the brief. [observed]

Their briefs say "Review, not self-merge: it changes an enforcement file" and "It is not held for review by choice". But the rule the owner approved in Q-477 [1] says the kind of path is not a reason beyond the floor and the never line, and Q-477's entry named `hooks/` as a path that would no longer be held. The rule was already in the installed image (554c19a7) when both entries were filed. The newest brief on such a file, `docs/working/briefs/2026-12-22-auto-approve-narrowing.md`, is self-merge.

## Criterion 2: the test for "only [1] is live"

Only [1] is live when none of these six holds for the tip. Each is read from the gate's lines, git, the marker, the brief or the entry's own text.

| Name | Holds when | Points to |
|---|---|---|
| gate | a `rubric` line of `--check` reads `open`, `stale` or `unread`, or counts paths outside `docs/` with no rubric | [3] |
| unreviewed | a commit after the last review pass changes a path outside `docs/`: `git log --first-parent --no-merges STAMP..TIP`, STAMP the newest rubric's `Commit:` line | [3] |
| pick | the marker names a pick, a departure from the brief, or a defect or residual it leaves | [4] or [3] |
| removes | the unit removes or loosens a check, a refusal or a review, and no answer of the owner's asks for that | [2] |
| not undone by a revert | the merge leaves something one `git revert` does not undo | [2] or [3] |
| other | the entry's own text gives another reason to prefer [2] or [3] | that option |

A point an owner answer already settles does not count, and the answer is quoted with its place. That is how Q-486 comes out as "none": Q-484 [2] chose to defer its gap.

**Against the record.** The test finds nothing open on 7 entries (Q-442, Q-460, Q-465, Q-466, Q-480, Q-486, Q-491), and my reading of the text agrees on all 7. It flags 4 entries I read as having no alternative (Q-441, Q-445, Q-467, Q-469), which costs one extra clause each. Of the four merge entries ever answered with something other than [1], none would read "none": Q-288 names a numbering clash and suggests [3] itself ("other"), Q-380 advises against merging ("other"), Q-400 has three open rows, and Q-462 removes a check. This is weaker than it looks. I wrote "removes" and "other" knowing these cases, and I did not run the test on the answered entries opened before 2026-12-09, apart from those three.

**Where it would be wrong**

- **The owner wants less, not a fix.** Nothing in the record is open, but they no longer want the unit. Q-462 is the one real case. "removes" catches that shape only; an unwanted addition with a clean record reads "none".
- **The review missed something.** A clean rubric is one sample. "None" repeats its silence.
- **The marker leaves something out.** "pick" depends on the loop's own account.
- **STAMP is wrong.** The rubric's `Commit:` line is written by the loop. A missing one has to read "not checked", never "none". A wrong one goes unseen.
- **"Settled" is read too widely.** An old answer is taken to cover a new fact, for example an approval at an earlier tip whose code has since changed (Q-487).

**What a wrong "none" costs.** The owner approves unread something they would have stopped. For most units, undoing that is one `git revert`. For gate code it is a revert plus an image release, and until then the flawed gate runs. For something a revert does not undo, such as the personal detail Q-467 reported in a branch's history, it is permanent. A wrong flag costs one clause of reading. So the test leans towards flagging, and the line says "none that the record shows", never "nothing to decide" or "safe".

## Criterion 3: divergent design

Prior pruning grep (`Pruned candidates` sections of `docs/decisions/*.md`, for merge entry, questions, entry, batch): decision 040's list. Carried forward from 040: `[11] shorter entries` ("wrong measure: clarity, not length") and `[5] generated view`.

### Candidates

0. Do as before: rely on the bound of aea56a73 alone (do nothing).
1. A marker at the start of the question line, "(nothing to decide)", only on entries where only [1] is live.
2. A separate block in the final message for those entries.
3. A shorter entry with no options table.
4. One batch entry covering several branches.
5. No entry at all: the cycle merges and reports.
6. A line on every merge entry naming the open points or "none that the record shows".
7. The same, but only on entries where only [1] is live.
8. A different route, `you: fyi`, for them.
9. Drop [2] and [3] from the table when they are not live.
10. The gate computes the points and `--check` prints them (ideal if effort were free).
11. Silence is consent: merge after N days without an answer (feels wrong).
12. Order the questions file so entries with an open point come first.

Health check: 1, 3, 6, 7 and 9 all change the entry's text; 2, 4, 5, 8, 10, 11 and 12 move on other dimensions (message, entry set, route, gate, time, order).

### Constraints

Hard:

- **C1** (repo H2: a gate fails closed): no merge without an answered entry the gate can match. success: `approval` in `scripts/build-loop.sh` accepts the entry unchanged.
- **C2** (repo H4: a model's judgment never enforces): the label changes no verdict. success: no script reads it.
- **C3** (this brief): a wrong label must not read as clearance. success: the drafted text has no form that says "nothing to decide" or "safe", and a failed check has its own wording.
- **C4** (repo H3: hermetic tests): the change is testable by a bats case over the skill's text or a script. success: a case in `test/scripts/build-loop-orchestrator.bats` pins it.

Soft: S10 (spend the owner's attention last), S3 (reuse a mechanism before adding one), S4 (mechanical steps in scripts), S5 (doing nothing is valid), S8 (small and revertable), and the reader profile (the owner reads the top of the entry and the table).

### Match

✓ meets it, ~ partly, ✗ does not, ⚠ makes it worse.

| # | C1 gate | C2 no verdict | C3 wrong label | C4 tests | Attention (S10) | Small (S3, S8) | Kept? |
|---|---|---|---|---|---|---|---|
| 0 | ✓ | ✓ | ✓ | ✓ | ✗ open points stay hard to spot | ✓ | yes |
| 1 | ✓ | ✓ | ⚠ reads as clearance | ✓ | ✓ | ✓ | no |
| 2 | ✓ | ✓ | ~ | ✓ | ~ absent when the owner answers from the file | ✓ | no |
| 3 | ✓ | ✓ | ⚠ hides [2] and [3] | ✓ | ~ | ~ breaks the grammar's table rule (Q-020) | no |
| 4 | ⚠ a heading matches one tip | ✓ | ~ | ✓ | ✓ | ✗ | no |
| 5 | ⚠ `--approved` needs an entry | ⚠ | ⚠ | ✓ | ✓ | ✗ | no |
| 6 | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ replaces a line | yes |
| 7 | ✓ | ✓ | ~ a missing line is ambiguous | ✓ | ~ | ✓ | yes |
| 8 | ⚠ its answer, `seen`, reads as no option | ✓ | ⚠ | ✓ | ✓ | ✗ | no |
| 9 | ✓ | ✓ | ⚠ hides [2], which is always available | ✓ | ~ | ~ | no |
| 10 | ✓ | ✓ if advisory | ✓ | ✓ | ✓ | ✗ gate script change; "pick" and "removes" cannot be computed | yes, as a later step |
| 11 | ⚠ | ✓ | ⚠ | ✓ | ✓ | ✗ | no |
| 12 | ✓ | ✓ | ~ | ✓ | ~ | ~ | no |

Gate facts checked in a scratch repo, with `dev-cycle.sh --check-answer` and `questions.sh check`: an entry with the new line passes both. An entry with no table is still read as an answer, so 3 fails on what it hides, not on the parser. A batch entry's answer is read too, but `approval` compares the whole heading, so it approves no tip (from reading the function, not a run).

### Decision

| Option | Effort | Main risk | Covers |
|---|---|---|---|
| 0 do nothing | none | the open entries keep looking alike | nothing new |
| **6 a line on every merge entry** | about 30 skill lines and one test | the line turns into boilerplate | both kinds of entry |
| 7 a line only where only [1] is live | the same | a missing line is ambiguous | 7 of the 26 |
| 10 the gate prints the points | a gate script change | four of the six points stay a judgment | gate and unreviewed only |

**Pick: 6 (Path A).** It beats 7 at the same cost: entries that do hold a choice gain most, since the line says which option carries it, and a forgotten line cannot be mistaken for a verdict. It beats 0 because the bound leaves such entries in place, and three of the five open ones have a point worth finding fast. 10 is a possible follow-up for the "unreviewed" point if the cycle gets that command wrong. Confidence: medium-high. The motive rests on second-hand evidence, but one revert undoes the change.

**Stress test.**

- *Boilerplate:* if every line said the same, the owner would stop reading it. Over the 26 entries it would read "none" 7 times and name open points 19 times.
- *A confident wrong "none":* handled by the wording, by leaning towards flagging, and by the falsifier below.
- *Extra work per entry:* one or two git commands and a re-read of the marker the cycle has already fetched. No agent dispatch.

No question for the owner. The line changes no option and no verdict, and the follow-up reaches them as a merge entry anyway because it edits gate code.

Smaller choices, one line each:

- The line sits after "If you say no" because the owner reads the top of the entry.
- It replaces `Why it's yours` on merge entries only, because two lines answering "why me" could disagree (Q-139).
- The final message keeps its batch block unchanged, because a block of only "none" entries would invite approving them unread.

## Criterion 4: the draft

### Text for step 7 of `skills/dev-cycle/SKILL.md`

A new paragraph after "**How it was reviewed.**":

```
**Your call.** Every merge entry has, right after its `**If you say no:**` line, one line
`**Your call:** WHAT`, in place of the grammar's `**Why it's yours:**` line. WHAT names each
point below that holds for TIP, the weightiest first, in plain words, with the option that
acts on it:
- a `rubric` line reads `open`, `stale` or `unread`, or counts paths outside `docs/` with no
  rubric ([3]);
- code changed after the last review pass: `log --first-parent --no-merges --format=%h
  STAMP..TIP -- ':(top)' ':(top,exclude)docs/'` lists a commit, STAMP the `Commit:` line of the
  newest rubric the gate read ([3]; give the changed lines, from `show --shortstat` of each
  listed commit over the same paths);
- the marker names a pick, a departure from the brief, or a defect or residual it leaves ([4],
  else [3]);
- the unit removes or loosens a check, a refusal or a review, and no owner answer asks for it
  ([2]);
- the merge leaves something one `git revert` does not undo ([2] or [3]);
- the entry's own text gives another reason to prefer [2] or [3].
A point an owner answer settles is left out, that answer quoted with its PATH:LINE; an approval
of an earlier tip settles nothing about code changed since. A point that could not be read (a
rubric with no STAMP, a failed git call) is named as "not checked: WHY". When no point holds,
WHAT is "none that the record shows; you are asked because REASON", REASON naming the changed
path and the rule that holds it: an instruction or prompt file, a dot path, gate code, a record
or another unit's file the floor refuses, or the `Self-merge never:` glob; else the brief's
`review by choice:` sentence. A re-asked entry adds that the approved tip changed. When no rule
holds a path and the brief gives no such sentence, REASON is "the brief chose review: WHY; no
gate rule holds these paths". Never write "nothing to decide" or "safe": the line reports what
the record shows, changes no verdict and removes no option.
```

Two clauses go elsewhere:

- Step 7, "ready, review" bullet, after "the `**How it was reviewed:**` line (below)": ", the `**Your call:**` line (below)".
- Step 10, final message, after "a plain line on what each asks": "(a merge entry's: its `**Your call:**` line)".

### Applied to three real entries

**Q-491**, open. No point holds.

> Merge the comment-only correction to the firewall's RESIDUAL note on the Gradle name `plugins-artifacts.gradle.org`, at e3316992?
>
> **If you say no:** nothing merges. The note keeps saying the Gradle front ends "refused (403)", with no date and no limit.
> **Your call:** none that the record shows; you are asked because the brief chose review: it changes an enforcement file (`devcontainer-config/init-firewall.sh`, the sandbox's firewall). No gate rule holds these paths.

**Q-488**, open. One point holds.

> Merge per-review names for the critic reports at 8386920a?
>
> **If you say no:** nothing merges. Two branches reviewed on one day keep adding the same report file, and their merges conflict.
> **Your call:** whether to take 42 changed lines that no review pass has read (6cfd5a3d, in `skills/code-review/SKILL.md` and one test file), or have them reviewed first ([3]).

**Q-462**, answered [2]. Two points held.

> Merge the removal of the out-of-loop landings check at 2461f5f8?
>
> **If you say no:** nothing merges. The digest keeps the check for code that landed on main without a build loop.
> **Your call:** whether you still want this check. The cycle proposed removing it, and no answer of yours asks for that; [2] keeps it. Also, 10 changed lines came after the last review pass (43d30b21, a comment and skill text) ([3]).

The original Q-462 said "The cycle filed this removal itself" below its "If you say no" line, and did not mention 43d30b21.

### What would have to change

- `skills/dev-cycle/SKILL.md`: the paragraph and the two clauses above. It is gate code, so the change reaches cycles at the next image release.
- `test/scripts/build-loop-orchestrator.bats`: one new case pinning the line's place, the six points, the "not checked" wording, the REASON list and the ban on "nothing to decide". The existing case that pins the step 7 phrase "line (below), and a note on each path" has to take the new clause.
- `docs/audiences/owner.md`: its success test names the question line, "If you say no" and the table; add the new line.
- No script changes: `scripts/questions.sh`, `--check-answer` and `--approved` do not read the line. The global instructions stay as they are, since the skill overrides one line for merge entries only.

### Falsifier

Read at the first weekly digest with 10 or more merge entries answered after the release that carries the line:

- **Wrong:** an entry whose line said "none" is answered with something other than [1], or rerunning the unreviewed-code command for a "none" line lists a commit. One case means the test needs a new point. Two mean the "none" form is removed and only named points stay.
- **Ignored or useless:** the owner says again that they cannot see what an entry asks, or 8 of the first 10 lines say the same thing. Then the line goes, by one revert.
- An all-[1] record proves nothing: 144 of 148 answers were [1] before the line existed.

## Gotchas

- Failure-pattern grep: FP-184, FP-212, FP-213
  - Command: `grep -inE 'merge-entr|read-as-nothing|review-by-choice' docs/failure-patterns.md`. FP-213 matches only by its `ref:` and does not bear on this.
  - FP-184: a missing file was read as "nothing open". A failed check that reads "none" would be the same shape, hence the "not checked" wording.
  - FP-212: the eight by-choice briefs behind the bound.
- The gate's `clean` rubric line does not mean the whole tip was reviewed. Q-485's rubric reads clean while its last fix came after the last pass. [observed]
- `git diff STAMP TIP` overstates unreviewed work when the loop merged main in: 78 files for Q-480, none from the loop's own commits. Count the loop's first-parent, non-merge commits instead. That leaves out conflict resolutions made inside a merge commit. [observed]
- Q-487's branch adds two paths to GATE_CODE and edits the same skill file, so the draft may need placing again after it lands. [observed]

## For the dev cycle

1. **Follow-up unit: the `Your call` line.** Paths: `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, `docs/audiences/owner.md`. Policy: review (`skills/dev-cycle/` is gate code, on the floor). Start after Q-487 is answered, since its branch edits the same file. The text is under "Criterion 4".
2. **Correct Q-490 and Q-491.** Their line "Paths self-merge's floor refuses" is wrong for the file each names. Both can stay open, since their briefs say review. What needs correcting is the wording: the brief chose review, and no gate rule holds the path.
3. **Watch for the same slip in new briefs.** "An enforcement file" is not a reason for review under Q-477 [1] unless a `Self-merge never:` glob covers it. The live-verify trailer is a separate rule and still applies.

## Files read

Last verified: 2026-12-21
skills/dev-cycle/SKILL.md
scripts/build-loop.sh
scripts/questions.sh
scripts/dev-cycle.sh
scripts/lib/dev-cycle-read.sh
scripts/lib/rubric-check.sh
test/scripts/build-loop-orchestrator.bats
docs/constraints.md
docs/dev-cycle.md
docs/audiences/owner.md
docs/decisions/040-questions-doc-owner-only.md
docs/failure-patterns.md
docs/human-author/answers-12-14-26.txt
docs/working/dd-question-entry-beliefs.md
docs/working/questions.md
docs/working/questions-archive.md
docs/working/watching.md
docs/working/cycles/
docs/working/briefs/

## Appendix: commands

A. The entries (prints 26 headings):

```
git show 48f27327:docs/working/questions-archive.md 48f27327:docs/working/questions.md |
  awk '/^### Q-/ { h = $0 } /^\*\*Needs:\*\*/ && h ~ /· merge-/ { split($0, a, "Opened:\\*\\* "); if (substr(a[2], 1, 10) >= "2026-12-09") print h; h = "" }'
```

B. Before or after the bound: `git merge-base --is-ancestor aea56a73 C`, C the first-parent commit whose diff of `docs/working/questions.md` adds the heading.

C. Unreviewed code: `git log --first-parent --no-merges --format='%h %s' STAMP..TIP -- ':(top)' ':(top,exclude)docs/'`, STAMP from `git show TIP:RUBRIC`.

D. The floor: in bash, from the checkout's root, set `ROOT_REAL` to it, source `scripts/lib/dev-cycle-read.sh`, call `resolve_main`, then `floor PATH STEM STATUS` for each changed path (exit 0 means refused, the reason in `FLOOR_WHY`).
