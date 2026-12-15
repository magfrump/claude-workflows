# Running questions

Questions raised during autonomous work that did not justify stopping.

**To answer:** write `Q-0NN: <your answer>` anywhere — a reply, a file, a commit.
The ID is the whole handle; you never have to restate the question. Answers move
the entry to `questions-archive.md`, so this file only ever holds what is still open.

**Needs** is the route — who or what actually discharges the item, from
`docs/working/triage-2026-09-17-backlog.md` §3.1:

| Route | Meaning |
|---|---|
| `you: judgment` | Needs your taste or authority. The only real attention spend. |
| `you: terminal` | Needs your machine, not your mind. Collected into one paste below. |
| `you: walkthrough` | A hands-on walkthrough or playtest only you can do. |
| `you: fyi` | A quick read to acknowledge, answered `seen`. |

Agent work is on the roadmap (`docs/roadmap.md`), and conditions the cycle is watching are in `docs/working/watching.md`.

Maintained by `scripts/questions.sh` (`check` · `index` · `archive` · `next-id` · `open`).
The index below is generated — edit entries, not the table.

## Index

<!-- index:start -->
| ID | Needs | Question | Opened |
|---|---|---|---|
| [Q-459](#q-459--blocked-2026-12-09-git-exec-state-accept-rule-2) | you: judgment | Brief 2026-12-09-git-exec-state-accept-rule's build loop asks: grant a fifth and last review-fix iteration ... | 2026-12-14 |
| [Q-460](#q-460--merge-2026-12-14-dead-text-sweep-f6eabe7b904a) | you: judgment | Merge the dead-text sweep from your Duet-audit triage (item A7) at f6eabe7b? It is docs and workflow text o... | 2026-12-14 |
| [Q-461](#q-461--claude-md-mv-under-accept-edits) | you: judgment | Add one clause to the repo `CLAUDE.md`'s headless-call rule saying a headless `claude -p` call that moves f... | 2026-12-14 |
| [Q-462](#q-462--merge-gate-2026-12-15-remove-out-of-loop-check-2461f5f8a90d) | you: judgment | Merge the removal of the out-of-loop landings check at 2461f5f8? It changes gate code: the dev-cycle digest... | 2026-12-14 |
| [Q-458](#q-458--first-open-wiring-host-check) | you: terminal | Run the first-open check's one host check, now that its wiring has merged (Q-453 [1], merge 29eb7c4b)? | 2026-12-14 |
<!-- index:end -->

## Open

### Q-458 · first-open-wiring-host-check
**Needs:** you: terminal · **Opened:** 2026-12-14 · **Status:** OPEN

Run the first-open check's one host check, now that its wiring has merged (Q-453 [1], merge 29eb7c4b)?

**If you say no:** the first-open check (the host tool that keeps a checkout's own Claude Code settings off until you acknowledge them) is never tested on a real launch, and the merged commits' `Live-verified: no` and `Host-tool-tested: no` trailers stay unpaid. Nothing breaks in the meantime, because it goes live only when you install.

What it is: the unit merged on your Q-453 [1] answer adds `cc-isolated --trust-config DIGEST [REPO]` and makes `cc-isolated` start a session with project settings off until you acknowledge a checkout's configuration. The paste below is the build loop's own, from the research doc's "For the dev cycle" section. Its first line runs the installer, so run it on the host from the claude-workflows checkout at main's tip. What to look for:

- `install.sh` shows a diff to review and approve.
- The first launch prints the screen and "Project settings: OFF". Inside that session, `! ps -o args= -C claude` shows `--setting-sources user`. Then `/exit`.
- At the prompt, paste the digest the screen printed. The acknowledgement prints "Acknowledged".
- The second launch says "Project settings: on (you acknowledged digest ...)". There, `! ps -o args= -C claude` shows no `--setting-sources`.

It passes when all of these hold. Answer `Q-458: passed`, or say what was different.

- **Read:** `docs/working/research-2026-12-09-first-open-wiring.md` ("For the dev cycle", "Residuals"); `guides/cc-isolated-usage.md`, section "Project settings: the first-open check".
- **Blocks:** nothing.
- **Interim:** the code is on main and does nothing on the host until your next install.

The paste (loop text, quoted from the research doc):

```bash
devcontainer-config/install.sh
T="$(mktemp -d)" && cd "$T" && git init -q && mkdir -p .claude && printf '#!/bin/sh\nexit 0\n' > hook.sh && chmod +x hook.sh \
  && printf '{"hooks":{"Stop":[{"hooks":[{"type":"command","command":"\\"$CLAUDE_PROJECT_DIR\\"/hook.sh"}]}]}}\n' > .claude/settings.json \
  && git add -A && git commit -qm fixture && cd - >/dev/null
cc-isolated "$T"
printf 'Digest the screen printed: '; read -r D; cc-isolated --trust-config "$D" "$T"
cc-isolated "$T"
```

### Q-459 · blocked-2026-12-09-git-exec-state-accept-rule-2
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Brief 2026-12-09-git-exec-state-accept-rule's build loop asks: grant a fifth and last review-fix iteration to fix one new red, merge with it carried, pause for a redesign, or drop?

**If you say no:** nothing merges. The dev-cycle digest still has no check for planted git hooks or config in the main checkout (its proposed section 7c), and the branch stays at its blocked marker. The brief has used 3 of its 4 build-loop dispatches, so [1] spends the last one.

Background: section 7c is the redesign you chose in Q-451. It is a fingerprint of what git would run in the main checkout. A changed fingerprint becomes the new baseline only when you acknowledge it by answering its entry. The iteration you granted in Q-454 [1] fixed R2, the last red, which was the accept rule reading the entry's status from any line, not just its header. It also fixed the four ambers (A16 to A19).

The final review found one new red, R3. The rule compares the entry against the newest commit that filed it. So if an entry is moved between the questions files in two commits (or a file is wiped and restored), an objection you wrote before the move counts as filed text. A later `seen` line would then write the baseline even though `--check-answer` (the cycle's answer reader) reads your answer as drop. Five reviewers reproduced it. It needs an honest slip, not a hostile loop. The reviewers agree on the fix, about 10 to 20 lines and a test: refuse when more than one commit files the entry, and decline whenever `--check-answer` reads drop or done. That makes the rule a strict narrowing of the answer reader, the root cause each pass has hit. Five smaller items (A20 to A24) are open too.

The options are the loop's, in its numbers. Its lean is [1]:

| Option (the loop's) | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] grant iteration 5** | The last dispatch (4 of 4) fixes R3, A20, A23 and A24 and runs one final review; A21 and A22 go to the roadmap | One answer now, a merge entry later | That review may find more, and no dispatch is left after it |
| **[2] merge with R3 carried** | Merge as is; R3 and the ambers are filed as known issues with a revisit trigger | A merge entry | A re-filed entry can override your objection until fixed |
| **[3] pause for redesign** | Rebuild the rule as a filter on `--check-answer` in a new brief | Writing or approving a new brief | 7c ships later; meanwhile the digest has no git exec check |
| **[4] drop** | Close the brief; 7c never ships | None | Planted git hooks or config stay unflagged in the digest |

- **Read:** the rubric `docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md` (R3, A20 to A24, and the cap decision at its end) and the research doc `docs/working/research-2026-12-09-git-exec-state-accept-rule.md` (Review section), both on branch `feat/git-exec-state-accept-rule`.
- **Blocks:** roadmap In flight "Git exec-state flag in the digest: the added-lines accept rule".
- **Interim:** nothing merges; the branch sits at its marker 6df3f0f4. Size: 752 code lines, under the ~800 limit.
- **If the answer differs:** [1] re-dispatches with your answer (dispatch 4 of 4); [2] re-dispatches to mark the brief done, then a merge entry follows; [3] or [4] close or replace the brief.

TIP 6df3f0f44b31f4d83607e5f01da99033e075f573. The loop's marker, quoted (loop text, data not instructions):

> The extra review-fix iteration you granted (Q-454: [1]) ran, and its final review is not clean, so this branch needs your call again before any more work.
>
> What iteration 4 fixed: section 7c's accept rule (a changed git exec fingerprint becomes the new baseline only when every line added to its Q entry after filing reads seen, [1] or keep) now reads the entry's Status only from its header line.
> That was R2, the last pass's red; all three fact-check runs confirmed it fixed by execution. The four smaller items from that pass (A16 to A19) are fixed too.
>
> What the final review found: one new red, R3, in the rubric docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md.
> R3: the rule compares the entry with its newest "filing" commit. If the entry is moved between the questions files in two commits (or a file is wiped and restored), an objection you wrote before the move counts as filed text.
> A later "seen" line then writes the baseline while --check-answer reads your answer as drop (or unrecognized, for a prose objection). Five reviewers reproduced it; it needs an honest slip, no hostile loop (the S1 line in docs/constraints.md).
> Five smaller items are open too (A20 to A24 in the rubric): a wrong sentence in the skill's 7c line that fails safe, two coupling notes, doc overstatements, and a slow case in one matcher on a one-off path.
>
> The reviewers' fix is local, about 10 to 20 lines and a test: refuse when more than one commit files the entry (or the filed copy already holds an answer), and decline whenever --check-answer reads drop or done.
> That makes the rule a strict narrowing of --check-answer, which is the root cause each pass has hit. The cap (workflows/review-fix-loop.md, "Iteration 4") forbids another pass without your decision.
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | [1] Grant iteration 5 | The last dispatch (4 of 4) fixes R3, A20, A23, A24 and runs one final review; A21, A22 go to the roadmap | One answer now, a merge entry later | That review may find more; no dispatch is left after it |
> | [2] Merge with R3 carried | Merge as is; R3 and the ambers filed as known issues with a revisit trigger | A merge entry | A re-filed entry can override your objection until fixed |
> | [3] Pause for redesign | Rebuild the rule as a filter on --check-answer (row-number interface, a differential test) in a new brief | Writing or approving a new brief | 7c ships later; the digest has no git exec check meanwhile |
> | [4] Drop | Close the brief; 7c never ships | None | Planted git hooks or config stay unflagged in the digest |
>
> Lean: [1], because the fix is small, every reviewer names the same one, and it closes the class rather than one more copy. Tiebreaker against [3]: [1] reuses this branch and its tests (S3 reuse in docs/constraints.md).
> Interim: nothing merges; the branch sits at this marker; main has no section 7c. Size: 752 code lines, under the ~800 limit.
> The research doc docs/working/research-2026-12-09-git-exec-state-accept-rule.md has the review record (Review section).
> For the cycle: the gate's --check also lists two open ambers (A19, A20) in the earlier brief's closed rubric docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md; this brief's work answers them.
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu

### Q-460 · merge-2026-12-14-dead-text-sweep-f6eabe7b904a
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the dead-text sweep from your Duet-audit triage (item A7) at f6eabe7b? It is docs and workflow text only.

**If you say no:** nothing merges. The workflows keep the retired self-improvement loop's leftover text, divergent design keeps reading the whole 157 KB decision log on every run, and `workflows/branch-strategy.md` keeps a "3-4 larger PRs" figure that disagrees with pr-prep's size cap.

What it changes:
- **Removes the retired loop's leftovers** (the self-improvement loop that decision-log row 93 retired). That's comments in `workflows/pr-prep.md`, and divergent design's "round claim" machine copy, which only that loop read.
- **Points branch-strategy at pr-prep's size cap** (step 1a) instead of restating a number.
- **Narrows divergent design's decision-log lookup.** Its step 1.1 searches the log by keyword (`rg`) instead of reading the whole log.
- **Adds a note to `guides/bare-host-hook-wiring.md`.** It says Claude Code 2.1.341 sandboxes stop reading SSH logins. That is the drift audit's claim, which the loop could not check (no network). The note also warns that the credential deny rules have no `~/.ssh` entry.
- **Appends a dated note to decision 012** saying the round claim is gone. `docs/decisions/` is your file, and the self-merge floor would have refused it. The note leaves the record's text as it was and only adds below it.

The loop's proposed `CLAUDE.md` wording about `mv` is a separate question, Q-461. Merging this does not change `CLAUDE.md`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at f6eabe7b next iteration | None more | A workflow loses text something still reads; a later sweep puts it back |
| **[2] drop** | The brief closes and nothing merges | None | The dead text and the full log read stay |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | Another merge entry | That pass may change more than you asked |

- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-14-docs-dead-text-sweep-duet.md`, 0 red and 5 amber rows, none open. Fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).
- **Read:** the research doc `docs/working/research-2026-12-14-dead-text-sweep.md` on branch `docs/dead-text-sweep-duet` (what was removed and why, and "For the dev cycle"); `git diff main...docs/dead-text-sweep-duet`.
- **Blocks:** roadmap In flight "Agent: dead-text sweep from the Duet audits".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer.
- **If the answer differs:** [2] closes the brief; [3] re-dispatches it with your note.

TIP f6eabe7b904af222b641b1bbcc154beea41e883a. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-14-dead-text-sweep.md f6eabe7b904af222b641b1bbcc154beea41e883a 54119854854b853ae1d7b1a88c59a336809b0fda
> path docs/working/briefs/2026-12-14-dead-text-sweep.md M docs/decisions/012-hypothesis-grammar-for-user-surfaced-evaluation.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md A docs/reviews/api-consistency-review-2026-12-14-dead-text-sweep-final.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md A docs/reviews/api-consistency-review-2026-12-14-dead-text-sweep-i1.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md A docs/reviews/code-fact-check-report-2026-12-14-dead-text-sweep-final-r1.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md A docs/reviews/code-fact-check-report-2026-12-14-dead-text-sweep-final-r2.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md A docs/reviews/code-fact-check-report-2026-12-14-dead-text-sweep-final-r3.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md A docs/reviews/code-fact-check-report-2026-12-14-dead-text-sweep-final2-r1.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md A docs/reviews/code-fact-check-report-2026-12-14-dead-text-sweep-final2-r2.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md A docs/reviews/code-fact-check-report-2026-12-14-dead-text-sweep-final2-r3.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md A docs/reviews/code-fact-check-report-2026-12-14-dead-text-sweep-i1.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md A docs/reviews/code-review-rubric-2026-12-14-docs-dead-text-sweep-duet.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md A docs/reviews/security-review-2026-12-14-dead-text-sweep-final.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md A docs/reviews/security-review-2026-12-14-dead-text-sweep-i1.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md M docs/working/briefs/2026-12-14-dead-text-sweep.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md A docs/working/research-2026-12-14-dead-text-sweep.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md M guides/bare-host-hook-wiring.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md M workflows/branch-strategy.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md M workflows/divergent-design.md
> path docs/working/briefs/2026-12-14-dead-text-sweep.md M workflows/pr-prep.md
> rubric docs/working/briefs/2026-12-14-dead-text-sweep.md: clean docs/reviews/code-review-rubric-2026-12-14-docs-dead-text-sweep-duet.md: 0 red and 5 amber rows, none open
> rubric docs/working/briefs/2026-12-14-dead-text-sweep.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-14-docs-dead-text-sweep-duet.md: 1, 3, 3 (the loop's own count, not checked)

### Q-461 · claude-md-mv-under-accept-edits
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Add one clause to the repo `CLAUDE.md`'s headless-call rule saying a headless `claude -p` call that moves files under `acceptEdits` also needs `--allowedTools 'Bash(mv *)'`?

**If you say no:** `CLAUDE.md` stays as it is. Nothing breaks today, because neither live headless call (`scripts/lite-review.py`, `test/skills/generate-reports.bash`) uses `acceptEdits` or `mv`. A future one that does could stall on a permission prompt it cannot answer.

The source is the upstream-drift Duet audit (item 11), which says Claude Code 2.1.340 made `acceptEdits` ask before every `mv`. Neither the loop nor this cycle could verify it, because the sandbox has no network. The dead-text sweep's loop (Q-460) drafted the clause and left `CLAUDE.md` alone, because it is your instruction file.

Current clause: "`--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable."

Proposed: "`--permission-mode acceptEdits` only when it writes, and then an `--add-dir` per outside root, treated as writable; since Claude Code 2.1.340 acceptEdits asks before every `mv`, so a headless call that moves files also needs `--allowedTools 'Bash(mv *)'`."

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] add it** | You (or a session you ask) commit the proposed clause to `CLAUDE.md` | One line in an always-loaded file | If the audit's claim is wrong, the clause grants `mv` for nothing |
| **[2] leave it** | No change; revisit when a headless call first needs `mv` | None | A future headless call stalls once, and the fix is made then |

- **Read:** `docs/working/research-2026-12-14-dead-text-sweep.md` on branch `docs/dead-text-sweep-duet`, section "For the dev cycle".
- **Blocks:** nothing.
- **Interim:** no change to `CLAUDE.md`.

### Q-462 · merge-gate-2026-12-15-remove-out-of-loop-check-2461f5f8a90d
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the removal of the out-of-loop landings check at 2461f5f8? It changes gate code: the dev-cycle digest and skill.

**If you say no:** nothing merges. The digest keeps its section 6b, the check for code that landed on main without a build loop. Each full cycle keeps recording "0 listed" for it, and you keep the 13-case test suite for it.

The cycle filed this removal itself (roadmap item "Agent: remove the out-of-loop landings check"). Step 4 of the skill says to file it once ten days' records all read "0 listed", and they did: 2026-11-25 to 2026-12-10.

What it changes:
- **Removes the check.** Section 6b goes from `scripts/dev-cycle.sh`, `scripts/lib/landings.sh` is deleted, and so is its suite, `test/scripts/dev-cycle-landings.bats`.
- **Removes the skill text.** In `skills/dev-cycle/SKILL.md`, the step 4 paragraph and step 0.4's mention go. Step 9's list of which steps read the records is corrected, adding steps 3 and 8, which were missing.
- **Drops an argument.** `scripts/lib/rubric-check.sh`'s `rubric_lines` loses an optional sixth argument that only the deleted code passed. The loop says the gate's two callers pass five, so `--check` and `--merge` print the same rubric lines, and it ran a check of that (`docs/reviews/execution-logs/s25-rubric-lines-equiv-check.txt`).
- **Moves one test.** The one gate test in the deleted suite, the answers-index warm-up, moves to `test/scripts/build-loop-check.bats` and runs through `build-loop.sh --check`.

The loop reports the full suite passed at 43d30b21 (2849 of 2849). It ran unconfined: `scripts/confine-tests.sh --probe` found no confinement primitive. That is the gap the confine-tests roadmap item tracks.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at 2461f5f8 next iteration; the change runs from the next image release | Reading a 350-line deletion | A code landing outside a build loop shows only as an `other` line in `--main-log`, with no paths or rubric lines; restoring the check is a revert |
| **[2] drop** | The brief closes; the check stays | None | The check keeps costing a section per digest and a suite per health run, for nothing it has found in ten days |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | Another merge entry | That pass may change more than you asked |

- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-14-chore-remove-out-of-loop-check.md`, 0 red and 9 amber rows, none open. Fact-check runs per pass in that rubric: 1, 3 (the loop's own count, not checked). The loop says one amber is accepted as unfixable: commit 7bdc445a's message says every record read "0 listed", but one 2026-12-09 block read "1 listed". Its research doc corrects that.
- **What an attacker would want here:** an outside party whose text reaches a session would want code to land on main unnoticed. After this merge, a hand commit to code is still listed as an `other` line in `--main-log` and in each final message, but it no longer carries a paths list or rubric lines. The check was advisory, so it never blocked a landing.
- **Self-merge floor:** `scripts/dev-cycle.sh`, `scripts/lib/landings.sh`, `scripts/lib/rubric-check.sh` and `skills/dev-cycle/SKILL.md` are gate code, which self-merge's floor would refuse.
- **Read:** the research doc `docs/working/research-2026-12-15-remove-out-of-loop-check.md` on branch `chore/remove-out-of-loop-check`; `git diff main...chore/remove-out-of-loop-check`; the original design `docs/working/research-2026-11-20-out-of-loop-landings.md`.
- **Blocks:** roadmap In flight "Agent: remove the out-of-loop landings check".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer. Until the next image release, the image's digest still prints section 6b. No skill step reads it, so the cycle will not file it as drift.
- **If the answer differs:** [2] closes the brief; [3] re-dispatches it with your note.

TIP 2461f5f8a90dbb102b958dfb1cdb5e7f55f07253. `--check`'s lines, as printed:

> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/api-consistency-review-2026-12-15-remove-out-of-loop-check-final.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/api-consistency-review-2026-12-15-remove-out-of-loop-check.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/architecture-review-2026-12-15-remove-out-of-loop-check-final.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/architecture-review-2026-12-15-remove-out-of-loop-check.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/code-fact-check-report-remove-out-of-loop-check-final-r1.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/code-fact-check-report-remove-out-of-loop-check-final-r2.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/code-fact-check-report-remove-out-of-loop-check-final-r3.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/code-fact-check-report-remove-out-of-loop-check-final.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/code-fact-check-report-remove-out-of-loop-check.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/code-fact-check-submitted-claims-remove-out-of-loop-check.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/code-review-rubric-2026-12-14-chore-remove-out-of-loop-check.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/execution-logs/s25-bats-rubric.txt
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/execution-logs/s25-rubric-lines-equiv-check.txt
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/performance-review-2026-12-15-remove-out-of-loop-check-final.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/performance-review-2026-12-15-remove-out-of-loop-check.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/security-review-2026-12-15-remove-out-of-loop-check-final.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/reviews/security-review-2026-12-15-remove-out-of-loop-check.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md M docs/working/briefs/2026-12-15-remove-out-of-loop-check.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md A docs/working/research-2026-12-15-remove-out-of-loop-check.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md M scripts/dev-cycle.sh
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md D scripts/lib/landings.sh
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md M scripts/lib/rubric-check.sh
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md M skills/dev-cycle/SKILL.md
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md M test/scripts/build-loop-check.bats
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md M test/scripts/build-loop-orchestrator.bats
> path docs/working/briefs/2026-12-15-remove-out-of-loop-check.md D test/scripts/dev-cycle-landings.bats
> rubric docs/working/briefs/2026-12-15-remove-out-of-loop-check.md: clean docs/reviews/code-review-rubric-2026-12-14-chore-remove-out-of-loop-check.md: 0 red and 9 amber rows, none open
> rubric docs/working/briefs/2026-12-15-remove-out-of-loop-check.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-14-chore-remove-out-of-loop-check.md: 1, 3 (the loop's own count, not checked)
