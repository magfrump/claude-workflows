# Research: how a merge entry shows that only [1] is live

- **Goal**: Decide how a merge entry whose only live option is [1] should show that to the owner, and draft the change, without making it.
- **Problem framing**: A merge entry never says, near its top, which option is a real alternative, so the owner has to infer it from a table that looks the same either way. Considered and discarded: "entries with nothing to decide should not be filed" (how many entries reach the owner is watch Q-381's subject in `docs/working/watching.md`, and the gate needs an answered entry to merge).
- **Project state**: this branch delivers research only · design pass of the roadmap item "show on a merge entry when nothing but [1] is live" · the build that follows waits on Q-487, whose branch changes the same skill file (cite: docs/working/briefs/2026-12-22-single-live-option-entries.md)
- **Task status**: complete (pick made on Path A; the build is a separate unit)

## Summary

- **Motive: real but modest.** 26 merge entries were opened since 2026-12-09. On the text alone, 11 gave no reason to pick anything but [1]. The rule that bounded "review by choice" (aea56a73) reaches 4 of those 11. Of the 7 entries filed after it, 2 are of this kind.
- **Pick: one line on every merge entry**, `**Open points:** WHAT`, right after "If you say no". It names each open point and the option that acts on it, or says "none that the record shows". It always ends with why the owner is asked, so it takes the place of the `Why it's yours` line.
- **Found on the way:** open entries Q-490 and Q-491 say the self-merge floor refuses the files they change, and Q-487 says it of two of its files. The gate's own `floor` function does not refuse any of them. The draft lets the new line name a gate rule only when a gate line shows it.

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
| Q-441 | counts skips an entry | [1] | before | none | departs |
| Q-442 | review of a hand merge | [1] | before | none | unreviewed (document) |
| Q-445 | counts refusal tests | [1] | before | none | departs |
| Q-450 | closing line for file answers | [1] | before | [3]: last fix unreviewed | unreviewed, limit |
| Q-452 | first-open tool | [1] | before | [2] and [3]: two more review rounds offered | limit, other |
| Q-453 | first-open wiring | [1] | before | [3]: security fix unreviewed | review, unreviewed |
| Q-460 | dead-text sweep | [1] | before | none | none |
| Q-462 | remove the out-of-loop check | **[2]** | before | [2]: the cycle's own idea to remove a check | unreviewed, removes |
| Q-464 | baseline arm | [1] | before | [3]: restore five overwritten reports | unreviewed |
| Q-465 | which code-review runs | [1] | before | none | none |
| Q-466 | permission re-test | [1] | before | none | unreviewed (document) |
| Q-467 | mod-gap probe | [1] | before | none | unreviewed (document), limit, not undone by a revert |
| Q-468 | go-ahead probe | [1] | before | [3]: run the untested variant | review |
| Q-469 | fact-check report names | [1] | before | none: a hard constraint rules the others out | departs, limit |
| Q-470 | fix-drift replay | [1] | before | [4] | pick, unreviewed (document) |
| Q-471 | lite-review parser | [1] | before | [3]: hold the instruction-file edit for the host check | unreviewed |
| Q-473 | Sonnet pin | [1] | before | [4] | pick |
| Q-477 | bound review by choice | [1] | before | [4] | pick |
| Q-480 | go-ahead probe, new tip | [1] | before | none | none |
| Q-483 | git exec-state check | [1] | after | [3]: a change made without asking | review, unreviewed, departs, limit |
| Q-485 | range line | [1] | after | [3]: last fix unreviewed | unreviewed, limit |
| Q-486 | override-log pre-filter | open | after | none: Q-484 [2] settled its gap | none |
| Q-487 | exec-state, new tip | open | after | [3]: a new residual | review, unreviewed, limit |
| Q-488 | critic report names | open | after | [3]: last fix unreviewed | unreviewed, limit |
| Q-490 | write guard fails closed | open | after | [3]: last fix unreviewed | unreviewed, limit |
| Q-491 | firewall comment | open | after | none | none |

### The counts

- Answers: 21 answered (20 [1], one [2]), 5 open.
- No real alternative: 11 of 26. That is 9 of the 19 filed before the bound and 2 of the 7 after.
- The bound reaches 4 of the 11: Q-465, Q-466, Q-467 and Q-480, which were review by choice. For these four, the only rule that refuses anything is the one on review files: their loops did not name them after the brief, and Q-466's also rewrote five shared report files. The other pre-bound five (Q-441, Q-442, Q-445, Q-460, Q-469) were held by a path rule (Q-442 by the review-file one: its brief had it edit another branch's rubric), so the same work would be filed again today.
- All merge entries so far: 148 answered, 144 with [1] (`scripts/questions.sh counts --since 2026-01-01`). The four others are Q-288 [3], Q-380 [3], Q-400 [3] and Q-462 [2].

### Is the motive real?

Yes, in a narrow form. The bound did not remove most of these entries. The 5 now open look alike, yet two have no open point (Q-486's one gap is settled, Q-491 has none) and three do. The evidence that the owner has trouble telling them apart is second-hand: `docs/working/dd-question-entry-beliefs.md` states it, and the 2026-12-14 cycle record notes that this is the session's wording, not a quote. No merge entry has been filed since 2026-12-15, so the after-bound sample is 7 entries from one day.

### The floor claim in Q-487, Q-490 and Q-491

Both entries say "Paths self-merge's floor refuses", naming `hooks/guard-trusted-writes.py` and `devcontainer-config/init-firewall.sh`. I ran `floor` from `scripts/lib/dev-cycle-read.sh` on the changed paths of the entries' branches (all but the brief itself, which the gate exempts), and matched the `Self-merge never: workflows/` line by hand (command D). It returns "not refused" for both files. Nothing else on those two branches is held except review files, which are not named after the brief. Q-487 makes the same claim for `devcontainer-config/cc-exit-scan.sh` and `devcontainer-config/install.sh`, which the floor does not refuse either, but its other paths are gate code, so it is rightly a review entry. [observed]

Their briefs say "Review, not self-merge: it changes an enforcement file" and "It is not held for review by choice". But the rule the owner approved in Q-477 [1] says the kind of path is not a reason beyond the floor and the never line, and Q-477's entry named `hooks/` as a path that would no longer be held. The rule was already in the installed image (554c19a7) when both entries were filed, and on the default branch before either brief was written. The newest brief on such a file, `docs/working/briefs/2026-12-22-auto-approve-narrowing.md`, is self-merge.

The roadmap already has an Idea for this, "Flag a review brief that nothing forces to review" (`docs/roadmap.md`, Ideas): a check that runs the floor over a review brief's paths. That is the right fix. The line picked below cannot catch the slip, because for a review brief `--check` prints no floor verdict and the skill gives the cycle no command that does.

## Criterion 2: the test for "only [1] is live"

Only [1] is live when none of these seven points holds for the tip. Each is read from the gate's lines, git, the marker, the brief or the entry's own text.

| Name | Holds when | Points to |
|---|---|---|
| review | a `rubric` line of `--check` reads `open` or `stale`, or `unread` for a fault in the file, or counts paths outside `docs/` with no rubric | [3] |
| unreviewed | a commit after the last review pass changes a path outside `docs/reviews/` and `docs/working/`, or a merge after it was resolved by hand there or brought in a branch other than the default one. When the brief's deliverable is a document under `docs/working/`, that document counts too ("document" in the table above) | [3] |
| pick | the marker names a pick that needs the owner by the Rules' test, so step 7 offers [4] | [4] |
| departs, limit | the marker, a red or amber rubric row closed without a fix (`Acknowledged`, `Deferred`, `Won't-Fix`, `Waived`, `Split`), or the entry's own text names a departure from the brief, or a defect or limit in how the merged result behaves. A flaw only in a commit message, a review record or a comment does not count | [3] |
| removes | the unit removes or loosens a check, a refusal or a review, and no answer of the owner's asks for that removal; an earlier approval that only foresaw it does not settle it | [2] |
| not undone by a revert | the merge leaves something one `git revert` does not undo | [2] or [3] |
| other | the entry's own text gives another reason to prefer [2] or [3] | that option |

A point that an owner answer on the default branch already settles does not count. That is how Q-486 comes out as "none": Q-484 [2] chose to defer its gap. The line still names the settled point, so the owner can object.

**Rubric rows closed without a fix.** The gate prints such a row as closed, so its `clean` says nothing about it. Q-485 is the case that matters: two amber rows on the code that reads approvals, one of them that a wrong digit in a range answers every older open entry the range then spans, and neither the entry nor the marker mentions them. Green rows are left out, to keep the line short. On the two "none" entries with such rows, I counted none as a limit:

- Q-486: one amber is settled (above), one is a wording gap in a skill whose full rule stands two lines below, and one concerns only output size. Its green rows include one with an effect: a diff with a 50 MB binary takes 21 seconds, and a much larger one falls back to the full read.
- Q-465: its ambers are small inexactnesses in a research document.

**Why the document rule.** Of the 26 branches, 22 changed their own research doc after the last review pass. Counting those everywhere would put the same point on almost every entry. Leaving them out everywhere would hide Q-466, where 60 changed lines of the deliverable, harness commands included, came after the last pass.

**Against the record.** The test finds nothing open on 5 entries (Q-460, Q-465, Q-480, Q-486, Q-491), and my reading of the text agrees on all 5. It flags 6 entries I read as having no alternative (Q-441, Q-442, Q-445, Q-466, Q-467, Q-469), which costs a clause or two each. It flags all 15 where I read one. Of the four merge entries ever answered with something other than [1], none would read "none": Q-288 names a numbering clash and suggests [3] itself ("other"), Q-380 advises against merging ("other"), Q-400 has three open rows, and Q-462 removes a check. This is weaker than it looks. I wrote "removes" and "other" knowing these cases, review of this doc changed several points after I had seen the table (the last pass added the rubric rows, and with them "limit" on five entries), and I did not run the test on the answered entries opened before 2026-12-09, apart from those three. "removes" is also a judgment: Q-460 deleted a checklist step that served only a retired loop, which I did not count as a check the owner has.

**Where it would be wrong**

- **The owner wants less, not a fix.** Nothing in the record is open, but they no longer want the unit. Q-462 is the one real case. "removes" catches that shape only; an unwanted addition with a clean record reads "none".
- **The review missed something.** A clean rubric is one sample. "None" repeats its silence.
- **The marker leaves something out.** "pick", "departs" and "limit" depend largely on the loop's own account, and a marker body may be empty. The line says so when it is.
- **The last pass is misdated, or was not a full one.** The rubric's `Commit:` line is written by the loop. A missing or malformed one has to read "not checked", never "none". A wrong but valid one goes unseen, and so does a last pass that skipped its critics.
- **A green rubric row matters after all.** The line does not list them.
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
6. A line on every merge entry naming the open points or "none that the record shows", and why the owner is asked.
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
- **C3** (this brief): a wrong label must not read as clearance. success: the drafted text has no form that says the owner has nothing to decide, and a failed check has its own wording.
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
| 10 | ✓ | ✓ if advisory | ✓ | ✓ | ✓ | ✗ gate script change; most points cannot be computed | yes, as a later step |
| 11 | ⚠ | ✓ | ⚠ | ✓ | ✓ | ✗ | no |
| 12 | ✓ | ✓ | ~ | ✓ | ~ | ~ | no |

Gate facts checked in a scratch repo, with `dev-cycle.sh --check-answer` and `questions.sh check`: an entry with the new line passes both. An entry with no table is still read as an answer, so 3 fails on what it hides, not on the parser. A batch entry's answer is read too, but `approval` compares the whole heading, so it approves no tip (from reading the function, not a run).

### Decision

| Option | Effort | Main risk | Covers |
|---|---|---|---|
| 0 do nothing | none | the open entries keep looking alike | nothing new |
| **6 a line on every merge entry** | about 50 skill lines and one test | the line turns into boilerplate | both kinds of entry |
| 7 a line only where only [1] is live | the same | a missing line is ambiguous | 5 of the 26 |
| 10 the gate prints the points | a gate script change | most points stay a judgment | review and unreviewed only |

**Pick: 6 (Path A).** It beats 7 at the same cost: entries that do hold a choice gain most, since the line says which option carries it, and a forgotten line cannot be mistaken for a verdict. It beats 0 because the bound leaves such entries in place, and three of the five open ones have a point worth finding fast. 10 is a possible follow-up for the "unreviewed" point if the cycle gets that command wrong. Confidence: medium-high. The motive rests on second-hand evidence, but one revert undoes the change.

**Stress test.**

- *Boilerplate:* if every line said the same, the owner would stop reading it. Over the 26 entries it would read "none" 5 times and name open points 21 times, in 14 different combinations of the table's labels. (One of the 5, Q-486, would read "none open; settled by you".)
- *A confident wrong "none":* handled by the wording, by leaning towards flagging, and by the falsifier below.
- *Extra work per entry:* two or three git commands and a re-read of the marker the cycle has already fetched. No agent dispatch.

No question for the owner. The line changes no option and no verdict, and the follow-up reaches them as a merge entry anyway because it edits gate code.

Smaller choices, one line each:

- The line sits after "If you say no" because the owner reads the top of the entry.
- The label is "Open points", not "Your call". "Your call: none" says there is nothing to decide, which C3 rules out, and the skill already uses "owner call" for a decision only the owner can make.
- It replaces `Why it's yours` on merge entries only, and always ends with the reason the owner is asked, because "Is this mine to decide?" is their first question.
- The final message keeps its plain line saying what each entry merges, and adds the open points, and anything not checked, only when there are any. A list of bare "none" lines beside the offer to answer several entries at once would invite approving them unread.

## Criterion 4: the draft

### Text for step 7 of `skills/dev-cycle/SKILL.md`

A new paragraph after "**How it was reviewed.**" (PATHS stands for `':(top)' ':(top,exclude)docs/reviews/' ':(top,exclude)docs/working/'`):

```
**Open points.** Every merge entry has, right after its `**If you say no:**` line, one line
`**Open points:** WHAT. You are asked because REASON.`, in place of the grammar's `**Why it's
yours:**` line. WHAT names each point below that holds for TIP, the weightiest first, in plain
words, with the option that acts on it; a commit named under one point is not named again:
- a `rubric` line reads `open` or `stale`, or `unread` for a fault in the file, or counts paths
  outside `docs/` with no rubric ([3]; the row or the reason stays in `**How it was
  reviewed:**`);
- code no review pass read ([3]). STAMP is the `Commit:` line of the newest rubric a
  `rubric` line names; it must be hex only and an ancestor of TIP. `log --first-parent --no-merges
  --format=%h STAMP..TIP -- PATHS` lists the commits, `show --shortstat --format= SHA -- PATHS`
  gives each one's changed lines, and `log --first-parent --merges --sparse --remerge-diff
  --format= STAMP..TIP -- PATHS` prints a `diff --git` line for each file a merge resolved by
  hand; all with the Rules' `log.showSignature` pin. A side branch merged in counts too: a
  parent after the first in `log --first-parent --merges --format=%P STAMP..TIP` for which
  `merge-base --is-ancestor PARENT DEFAULT-BRANCH` exits 1. PATHS leaves out `docs/reviews/`
  and `docs/working/`; when the brief's deliverable is a file under `docs/working/`, run them
  for that file too. A `none` rubric line leaves no STAMP: the docs-only one is this point, as "no
  review record, docs only", and the other is the point above;
- the loop's pick, when [4] is offered for it ([4]);
- a departure from the brief, or a defect or a limit in how the merged result behaves, that the
  marker ("the loop says ..."), a red or amber rubric row closed without a fix (`Acknowledged`,
  `Deferred`, `Won't-Fix`, `Waived`, `Split`) or the entry's own text names ([3]), but not a flaw
  only in a commit message, a review record or a comment. An empty marker body adds "the loop
  named no departure or limit";
- the unit removes or loosens a check, a refusal or a review, and no owner answer asks for that
  removal ([2]); an earlier approval that only foresaw it is quoted here and settles nothing;
- the merge leaves something one `git revert` does not undo ([2] or [3]);
- the entry's own text gives another reason to prefer [2] or [3].
A point whose source could not be read (no usable STAMP beside a rubric, a failed git call, an
`unread` line naming a failed read, a `--marker` skip) reads "not checked: WHY". A point that an
owner answer on the default branch settles, never one the marker or the branch reports as
settled, reads "settled by you: POINT (Q-NNN [N], PATH:LINE)"; an approval of an earlier tip
settles nothing about code changed since. With no point, none "not checked" and none settled,
WHAT is "none that the record shows"; with only settled ones, "none open; settled by you: ...".
Never say that there is nothing to decide, or that the change is safe.
When a point names [3], the [3] row says what a bare [3] asks for (every point marked [3], if
it says nothing else); when the brief has used its last dispatch, the line says that [3]
starts no new pass.
REASON is the first of these that applies: the gate refused PATH (its `deny` lines stay with the
quoted lines at the end); the approved tip changed, for a re-asked entry; the change edits gate
code (PATH), for a `merge-gate-` heading; this repo's `Build-loop policy:` is review or unset;
the brief's stated reason ("its brief says ..."); the reason in the record's `8.` line ("the
cycle record says ..."); else "its brief says review, without giving a reason". In this line,
never state that the floor or a gate rule holds a path unless a gate line for this TIP shows it;
where a quoted reason claims that, give only the kind of file it names.
The line is the cycle's reading: it changes no verdict and removes no option.
```

Four clauses go elsewhere:

- Step 7, "ready, review" bullet, after "the `**How it was reviewed:**` line (below)": ", the `**Open points:**` line (below)".
- The same bullet's note on paths "which self-merge's floor would have refused (rows 680, 683)" gains " (an enforcement file outside gate code is not one unless a gate line says so)". The false sentences in Q-487, Q-490 and Q-491 sat in this note's place, so the ban above does not reach them.
- Step 10, final message: "a plain line on what each asks" stays, and its parenthesis "(merge entries marked; …" becomes "(merge entries marked, with their open points and anything not checked, if any; …".
- Step 10, the send-back line: today it names an ID only when the answer carries a note or the entry offered [4], so a bare [3] reaches the loop with nothing. After "or that offered [4]" add ", or that is [3] on an entry whose [3] row says what a bare [3] asks for", and after "[4] applies that row's option" add "; a bare [3] asks for what its row says".

The build unit should put one-line specimens of the "not checked", settled and [4] forms in its test case, since the three examples below do not show them.

### Applied to three real entries

**Q-491**, open. No point holds: the one commit after the last pass, besides the marker, changed only the research doc, the brief's status and review records, and the deliverable is the comment in the firewall script.

> Merge the comment-only correction to the firewall's RESIDUAL note on the Gradle name `plugins-artifacts.gradle.org`, at e3316992?
>
> **If you say no:** nothing merges. The note keeps saying the Gradle front ends "refused (403)", with no date and no limit.
> **Open points:** none that the record shows. You are asked because its brief says review: "it changes an enforcement file" (`devcontainer-config/init-firewall.sh`, the sandbox's firewall).

**Q-488**, open. Two points hold.

> Merge per-review names for the critic reports at 8386920a?
>
> **If you say no:** nothing merges. Two branches reviewed on one day keep adding the same report file, and their merges conflict.
> **Open points:** 42 changed lines that no review pass has read (6cfd5a3d, in `skills/code-review/SKILL.md` and one test file); [3] has them reviewed first. The loop also says that review loops already open when this merges may each skip some reviewers in one pass, though never in their last ([3] if you want that closed first). A bare [3] asks for both. You are asked because its brief says review: the change edits a skill's prompt file.

**Q-462**, answered [2]. Two points held.

> Merge the removal of the out-of-loop landings check at 2461f5f8?
>
> **If you say no:** nothing merges. The digest keeps the check for code that landed on main without a build loop.
> **Open points:** this removes a check. You agreed in Q-353 [1] that its step would retire itself after ten days of zero, and the cycle now asks to delete the code too; [2] keeps it. Also, 10 changed lines came after the last review pass (43d30b21, a comment and skill text); [3] has them reviewed. You are asked because the change edits gate code (`scripts/dev-cycle.sh` and three other files).

The original Q-462 said "The cycle filed this removal itself" below its "If you say no" line. It named 43d30b21 only as the commit the test suite passed at, not as one no pass had read.

### What would have to change

- `skills/dev-cycle/SKILL.md`: the paragraph and the four clauses above. It is gate code, so the change reaches cycles at the next image release.
- `test/scripts/build-loop-orchestrator.bats`: one new case pinning the line's place, the seven points, the "not checked" wording, the REASON order, and the ban on naming a gate rule the gate did not print. The existing case that pins the step 7 phrase "line (below), and a note on each path" has to take the new clause, and so does the one that pins step 10's "or that offered [4], given as".
- `docs/audiences/owner.md`: its success test names the question line, "If you say no" and the table, and its Register paragraph names the one line the dev cycle adds to the grammar; add the new line to both.
- No script changes: `scripts/questions.sh`, `--check-answer` and `--approved` do not read the line. The global instructions stay as they are, since the skill overrides one line for merge entries only.

### Falsifier

Read at the first weekly digest with 10 or more merge entries answered after the release that carries the line:

- **Wrong:** an entry whose line said "none" is answered with something other than [1], or rerunning the unreviewed-code commands for a "none" line lists a commit or a file, or its rubric holds a red or amber row closed without a fix that changes how the merged result behaves. One case means the test needs a new point. Two mean the "none" form is removed and only named points stay.
- **Ignored or useless:** the owner says again that they cannot see what an entry asks, or 8 of the first 10 lines say the same thing. Then the line goes, by one revert.
- An all-[1] record proves nothing: 144 of 148 answers were [1] before the line existed.

## Gotchas

- Failure-pattern grep: FP-184, FP-212, FP-213
  - Command: `grep -inE 'merge-entr|read-as-nothing|review-by-choice' docs/failure-patterns.md`. FP-213 matches only by its `ref:` and does not bear on this.
  - FP-184: a missing file was read as "nothing open". A failed check that reads "none" would be the same shape, hence the "not checked" wording.
  - FP-212: the eight by-choice briefs behind the bound.
- The gate's `clean` rubric line does not mean the whole tip was reviewed. Q-485's rubric reads clean while its last fix came after the last pass. [observed]
- `git diff STAMP TIP` overstates unreviewed work when the loop merged main in: 78 files outside `docs/` for Q-480, none from the loop's own commits. Count the loop's first-parent, non-merge commits, and look at merges separately with `--remerge-diff`, which shows only what was resolved by hand, and `--sparse`, without which git skips a merge that kept the branch's own side of every conflict (d6395450 is a real case). `--name-only` would hide a kept binary file and a kept file that the default branch had deleted (checked in a scratch repo), so the draft reads the patch form. In Q-487's branch that finds `scripts/lib/dev-cycle-read.sh` at fe2dd03c, which a later pass did review. [observed]
- Q-487's branch adds two paths to GATE_CODE and edits the same skill file, so the draft may need placing again after it lands. [observed]

## For the dev cycle

1. **Follow-up unit: the `Open points` line.** Paths: `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, `docs/audiences/owner.md`. Policy: review (`skills/dev-cycle/` is gate code, on the floor). Start after Q-487 is answered, since its branch edits the same file. The text is under "Criterion 4".
2. **When that unit merges, file a `trigger` watch** in `docs/working/watching.md` holding the falsifier above, or nothing will read it.
3. **Correct Q-487, Q-490 and Q-491.** Each says the self-merge floor refuses a file it does not refuse (Q-487 for two of its files only). All three can stay open, since their briefs say review. What needs correcting is the reason given: for Q-490 and Q-491 it is the brief's choice, not a gate rule.
4. **The roadmap Idea "Flag a review brief that nothing forces to review" is the mechanical fix for the Q-490 and Q-491 slip.** It would not catch Q-487, whose other paths are refused; that needs a result per path.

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
docs/roadmap.md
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

C. Unreviewed code: `git log --first-parent --no-merges --format='%h %s' STAMP..TIP -- ':(top)' ':(top,exclude)docs/reviews/' ':(top,exclude)docs/working/'`, STAMP from `git show TIP:RUBRIC`. The same with `--merges --sparse --remerge-diff --format=` in place of `--no-merges --format=...` shows files resolved by hand, one `diff --git` line each. For the document rule, the pathspec is the research doc.

D. The floor: in bash, from the checkout's root, set `ROOT_REAL` to it, source `scripts/lib/dev-cycle-read.sh`, call `resolve_main`, then `floor PATH STEM STATUS` for each changed path but the brief itself (exit 0 means refused, the reason in `FLOOR_WHY`).
