# Pre-Mortem: four owner-facing fixes in the dev-cycle skill

**Proposal:** the diff of `feat/dev-cycle-owner-facing-fixes` against 4e006c48 (`skills/dev-cycle/SKILL.md`, two cases in `test/scripts/build-loop-orchestrator.bats` when this was written; review pass 1 added a third); design in `docs/working/research-2026-11-25-dev-cycle-owner-facing-fixes.md`
**Date:** 2026-11-25
**Upstream what-if analysis:** none

**After dispatch 3 (2026-11-26).** The owner's answer to the merge entry Q-380 took item 1's mechanism (the listing call, the move-aside paste and the `main-checkout-files` entry) out of the skill; one sentence stands in its place. Stories 1, 4 and 5 below are about that mechanism's text, which is gone, and the mitigations they quote are no longer in the skill. What they teach now rests on the iteration that writes the entry by hand: say so when nothing moved, leave an open entry alone while it names the files (the sentence keeps this one: "rewritten only when it does not yet name them"), and look in the worktree the refusal names, which may not be the main one. They are also starting material for the unit that builds the mechanism as a tested script (the research doc's "For the dev cycle", Idea 1). The failures in stories 2, 3, 6 and 7 are still ones the branch guards against, but read their Mitigation lines as written at the time: "the second new bats case" is now the one case this branch adds (the last in `test/scripts/build-loop-orchestrator.bats`), and the sentences stories 2 and 6 quote were reworded by later review passes (step 6's rider clause and the Rules' xargs sentence hold them now).

> ℹ️ **No upstream what-if analysis provided.** Failure narratives are generated directly
> from the proposal. For higher-quality narratives, run `what-if-analysis` first and
> provide its output — this skill is sharpest when seeded with already-mapped assumptions
> and coupling points.

Why this ran: pr-prep's step 1c fallback fired on the mechanical count (781 changed lines, of which 536 are the research doc and 245 are outside `docs/`), with no plan-time pre-mortem. Prior art: `docs/decisions/` holds no record on a held-files paste, a release list or riders (grep for `held-`, `main-checkout`, `At the next release`, `rides with`); the nearest prior consideration is FP-179 in `docs/failure-patterns.md` (a host paste broken into lines), which the design already carries.

Note added in review pass 2 (2026-11-25): the mitigation lines below quote the skill as it stood at 996c2e93, before review. Two review passes then reworded three of them. Story 2's sentence is now in step 6's own text ("a rider its line names that the loop's research doc … says was left out goes back to Ideas as its own line") with a pointer in step 8. Story 5's "MAIN_WT stands here …" became a name of its own, DEF_WT ("DEF_WT is the worktree the refusal is about"), and a test now refuses the old wording. Story 6's xargs sentence gained "(124 or 125 when the call exits 255 or dies of a signal)" after "exit 123". Where a line says "the second new bats case", that case is now the third: the listing call's case was added before it.

It is six months later. Each story below is a way this change was found to have failed. Six of them led to a change in the branch before review; the last section says which.

## Failure narratives

### 1. The paste that said nothing

- **Root cause:** the paste's third word was the main checkout's path as the sandbox sees it (`/workspace`), and the program's `if cd "$1"; then … fi` had no `else`.
- **Chain of consequences:** the owner pasted the block into a host terminal, where the checkout is `~/claude-workflows`. `cd` failed, `sh` printed one line of its own ("can't cd to /workspace"), and the block ended with nothing moved. The entry's text did say to put the host's path in its place, in the middle of a paragraph. The owner read the single line as noise, answered `done`, and the next four iterations retried the merge and were refused for the same file.
- **Observable outcome:** an answered `main-checkout-files` entry, then a second one filed the next day for the same paths; an approved merge two days late, which is the signal this unit was built to remove.
- **Plausibility:** Likely
- **Severity:** Medium
- **Mitigation:** the program word of the paste in `skills/dev-cycle/SKILL.md` step 7 gains an `else echo "nothing moved: this shell cannot enter $1"`, and `test/scripts/build-loop-orchestrator.bats` (the paste case) asserts that line for a directory that is not there. Applied.

### 2. The rider that was attached and then lost

- **Root cause:** step 8's Riders paragraph deletes an Idea from the roadmap when it attaches it to a brief, and the criterion it writes lets the loop leave the rider out past ten changed lines.
- **Chain of consequences:** a loop found its rider needed a new test helper, left it out and said so in its research doc. The brief merged with `Status: done`, step 6 moved it to Done, and nothing read the research doc for the rider's fate. The Idea was now in neither Ideas nor any brief.
- **Observable outcome:** an audit three months on lists two small Ideas that "were attached to a unit" and never built, the same finding as the five riders the 2026-11-25 audit found passed over.
- **Plausibility:** Plausible
- **Severity:** Medium
- **Mitigation:** the Riders paragraph in `skills/dev-cycle/SKILL.md` step 8 ends "When step 6 closes the brief, a rider its loop's research doc … says it left out goes back to Ideas with that reason", pinned in the second new bats case. Applied.

### 3. The asks under the long line

- **Root cause:** the first draft put `**Also at this release:**` below the release paste, an 800-character line that is the last thing the owner reads before switching to a host terminal.
- **Chain of consequences:** the owner copied the paste, ran the install, came back and answered `done`. The asks under the paste were never read. Watch Q-167 (post-install host checks) missed its fourth install, by the mechanism its own note of 2026-11-19 recorded ("the ask was hard to spot").
- **Observable outcome:** an `image-lag` entry closed as met with the record line "ask of watch Q-167 not answered; stays for the next release" four releases running.
- **Plausibility:** Likely
- **Severity:** Medium
- **Mitigation:** `skills/dev-cycle/SKILL.md` step 0.1 now writes the asks "directly above the paste, which stays as it is and stays last", pinned in the second new bats case. Applied.

### 4. An entry rewritten every half hour

- **Root cause:** the first draft rewrote an open `main-checkout-files` entry "from this iteration's refusals" every iteration, and the paste carries the iteration's DATE-HHMM.
- **Chain of consequences:** with the owner away for a weekend, every iteration changed the entry's paste (a new date in it), so every iteration had a questions change to land, a light pass included. The owner came back to an entry whose holding folder name differed from the one in the copy they had pasted on Friday, and to 90 chore lands that differed only in that date.
- **Observable outcome:** `git log --first-parent` on main shows a land every 30 minutes whose only questions change is the date inside one fenced block.
- **Plausibility:** Likely
- **Severity:** Low
- **Mitigation:** step 7 of `skills/dev-cycle/SKILL.md` now reads "an open one is left as it is while its briefs and files are this iteration's, rewritten when they differ", and the date is "the DATE-HHMM of the iteration that writes it"; pinned in the second new bats case. Applied.

### 5. The files were in another worktree

- **Root cause:** the gate's refusal is about "the worktree with the default branch checked out", and the first draft named MAIN_WT for the `ls -d` and for the paste. Other sessions switch the main checkout's branch (a recorded habit of this repo), so the default branch can be checked out in a second worktree.
- **Chain of consequences:** main was checked out in `~/claude-workflows-main`, which held the owner's untracked reports. The cycle ran `ls -d` in MAIN_WT, found none of the files, and filed an entry listing no file, with a paste that would have moved nothing.
- **Observable outcome:** a `main-checkout-files` entry whose file list is empty while its quoted `refuse` line names a file.
- **Plausibility:** Unlikely-but-catastrophic by the label's threshold (under 10%), though the cost is only a wasted entry
- **Severity:** Low
- **Mitigation:** step 7 now says "MAIN_WT stands here for the worktree the refusal is about, the one with the default branch checked out (`git -C MAIN_WT worktree list` shows it when it is another)". Applied.

### 6. A stop read as a check's answer

- **Root cause:** the Rules' new `xargs` form reports 123 for any non-zero exit of the command, the missing-image exit 127 included (checked: `echo a | xargs -r bash /nonexistent.sh` exits 123 with bash's "No such file or directory" line).
- **Chain of consequences:** on an image older than the skill, step 1's `--check-branch` call through `xargs` exited 123. The first draft said to read 123 "as the check's own non-zero exit", which the Rules record and move on from, so the iteration went on past what the Rules call a stop.
- **Observable outcome:** a record whose `1.` line says "`--check-branch` exited non-zero: recorded" on an image with no `d6.sh`.
- **Plausibility:** Plausible
- **Severity:** Medium
- **Mitigation:** the Rules sentence in `skills/dev-cycle/SKILL.md` now ends "xargs' exit 123 stands for the call's own non-zero exit, and its lines say which (a `refuse d6:` line, or `bash`'s line naming d6.sh, is still a stop)", pinned in the second new bats case. Applied.

### 7. The line that called a reviewed unit unreviewed

- **Root cause:** `**How it was reviewed:**` is built from the gate's `rubric` lines alone, and the gate reads only files named `code-review-rubric*` or `*-code-review-rubric*.md` directly in `docs/reviews/`.
- **Chain of consequences:** a loop ran the full review and saved its rubric as `docs/reviews/review-STEM.md`. The gate printed `none`, the merge entry said "no review record is committed that the gate could read", and the owner, reading it as "not reviewed", answered [3] changes needed. The loop was sent back to rename one file.
- **Observable outcome:** a merge entry answered [3] whose note is "where is the review?", for a branch with a rubric under another name.
- **Plausibility:** Plausible
- **Severity:** Low
- **Revisit trigger:** two merge entries in 30 days whose `**How it was reviewed:**` line reads "no review record is committed" while `git diff --name-only main...TIP -- docs/reviews/` lists a file; then the line's wording, or the gate's file-name rule in `scripts/lib/rubric-check.sh`, is revisited. Not mitigated here: the wording already says "that the gate could read", and making the name rule looser is the gate's code, out of this brief's scope.

## Recommendations

- **Must address before proceeding:** narratives 1, 3 and 6. Each defeats the item it belongs to on its first real use. All three are applied in the branch.
- **Worth mitigating:** narratives 2, 4 and 5. Applied as well: each cost one clause.
- **Acknowledged risks:** narrative 7. The line is a quote of the gate's reading, and says so; the owner's open question on what loops should do about review (Q-377) decides whether the gate's rule or the loops' practice moves.
