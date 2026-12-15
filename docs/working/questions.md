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
| [Q-463](#q-463--blocked-2026-12-14-override-log-prefilter-1) | you: judgment | Brief 2026-12-14-override-log-prefilter's build loop asks: how should the override-log pre-filter branch pr... | 2026-12-14 |
| [Q-464](#q-464--merge-2026-12-15-no-workflow-baseline-arm-f594e368f71f) | you: judgment | Merge the no-workflow baseline arm at f594e368? This is your Q-456 [1], "measure first": a test-harness opt... | 2026-12-14 |
| [Q-465](#q-465--merge-2026-12-15-which-code-review-runs-b238ad40be46) | you: judgment | Merge the "which code-review runs" probe at b238ad40? It is a research doc only. Its finding: on Claude Cod... | 2026-12-14 |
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

### Q-463 · blocked-2026-12-14-override-log-prefilter-1
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Brief 2026-12-14-override-log-prefilter's build loop asks: how should the override-log pre-filter branch proceed, now that its review-fix loop has passed its three-iteration cap?

**If you say no:** the branch sits blocked at 1ac03417. Every code-review pass keeps reading the whole override log (`docs/reviews/override-log.md`, about 470 KB), which the loop puts at about 80k tokens a pass that the pre-filter would save.

What the branch is: item A6 of your Duet-audit triage. It adds a script that prints only the override-log rows tied to the diff, and code-review's Step 3.5 falls back to the full read when the script fails. The loop reports that its recall check found 30 of 31 cited rows printed. Nothing changes for reviews until an image release ships the script.

Why it is blocked: `workflows/review-fix-loop.md` caps the loop at three review iterations. The loop says it ran a fourth pass anyway, its own error, and that pass found one more parser problem, R6: a form feed or stray carriage return inside a changed line was skipped while the script still exited 0. R6's fix, 36a87982, is committed with a test, but no review pass has covered it. The loop reports that every problem across the four passes was of that kind: a diff shape the parser did not expect, dropped silently.

The options are the loop's, in its numbers:

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] One more pass, then merge** (the loop's pick) | The loop fixes the leftover doc wording, then a final review covering R6's fix; a clean result comes back as a merge entry | A one-line answer, then a merge entry | Another parser shape surfaces, and the cap question comes back |
| **[2] Merge as it is** | The branch comes back as a merge entry with R6's fix unreviewed and the wording errors in | Reading the rubric's cap section | A parser bug that exits 0 ships, and the full-read fallback does not catch it |
| **[3] Pause for a redesign** | The branch stays; a new unit rewrites how changed lines are read from git | A new brief and loop | The saving waits |
| **[4] Abandon** | The brief closes; reviews keep reading the whole log | None | The saving is lost |

The loop also proceeded past a second question on a tentative pick, which stands unless you say otherwise: leave out the 405 override-log rows whose only path-like text is their branch name, backed by the recall check above.

- **Read:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md` on branch `feat/override-log-prefilter` (its "Cap decision: escalate" section); `docs/working/research-2026-12-14-override-log-prefilter.md` on the same branch.
- **Blocks:** roadmap In flight "Agent: pre-filter the override log instead of reading it whole" (triage A6).
- **Interim:** the branch stays at its blocked marker, and reviews read the whole log.
- **If the answer differs:** [1] uses dispatch 2 of 4; [2] runs the gate's check and files a merge entry; [3] closes this brief and files a new one; [4] closes the brief.

TIP 1ac03417ce48f3e2a6e8993c0d781287e1d6eba2. `--marker`'s lines, as printed (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-14-override-log-prefilter.md 1ac03417ce48f3e2a6e8993c0d781287e1d6eba2
> The review-fix loop on feat/override-log-prefilter hit its three-iteration cap and needs your
> decision before it goes further.
>
> What the branch does: code-review's Step 3.5 used to read the whole override log
> (docs/reviews/override-log.md, about 470 KB, about 117k tokens) on every review pass. A new script,
> scripts/override-log-prefilter.py, prints only the rows its rules tie to the diff: about a quarter
> to a third of the log on recent merges. Any failure exits non-zero and the skill falls back to the
> full read.
>
> Why it is blocked: the cap is three review iterations (workflows/review-fix-loop.md, "Hard cap").
> Iteration 3, the first final pass, still found two problems, and I ran a fourth pass without the
> written cap decision the workflow requires. That was my error. The fourth pass found one more
> problem, called R6 in the rubric: a form feed or a stray carriage return inside a changed line made
> the script skip the rest of the line and still exit 0. Its fix is committed (36a87982) with a test,
> but no review has covered it.
>
> All four passes' problems were the same kind: a diff shape the parser did not expect, silently
> dropped. Each fix has a test that fails without it. The recorded decision is "escalate" because the
> script, its test and the skill text cannot merge apart.
>
> Read: docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md (the "Cap decision:
> escalate" section at the end lists the iterations, what remains and the recommendation) and
> docs/working/research-2026-12-14-override-log-prefilter.md (the design, measurements and recall
> check).
>
> Question: how should this branch proceed?
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | [1] One more pass, then merge | A fifth review iteration: fix the leftover doc wording, then a final review that also covers R6's fix; merge if clean | A one-line answer | Another parser shape may surface and need a further decision |
> | [2] Merge as it is | Merge now; the leftover wording and R6's unreviewed fix ship as the rubric lists them | Reading the rubric's cap section | A parser bug ships; the full-read fallback does not cover a bug that exits 0 |
> | [3] Pause for a redesign | Keep the branch; a new unit rewrites how changed lines are read from git | A new brief and loop | The saving waits a cycle |
> | [4] Abandon | Drop the branch; reviews keep reading the whole log | Nothing | The saving (about 80k tokens per pass) is lost |
>
> Tentative pick: [1]. The selection rules stopped changing after pass 2; only parser shapes remain,
> and they are narrowing.
>
> Also on the branch, not part of this question: the brief's Status line is still "open". The research
> doc's open question about the 405 rows whose only path is their PR ref has a tentative pick, [1]
> leave them out, backed by its recall check (30 of 31 cited rows printed). Nothing about the saving
> takes effect until an image ships the script to ~/.claude/scripts; until then every review reads the
> full log.
>
> This marker replaces d1a1f380, an earlier marker whose body had lines over 300 bytes.

### Q-464 · merge-2026-12-15-no-workflow-baseline-arm-f594e368f71f
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the no-workflow baseline arm at f594e368? This is your Q-456 [1], "measure first": a test-harness option that runs each fixture with no workflow text loaded, plus its first results.

**If you say no:** nothing merges. No baseline exists to say which workflow scaffolding earns its tokens, and the cut decisions from your Duet-audit triage stay unmeasured.

What it changes:
- **Adds a harness arm.** `test/skills/generate-reports.bash` takes `REPORT_ARM=no-workflow`, which sends the same fixture prompt and isolation flags without the skill text. It comes with 8 hermetic tests in `test/generate-reports-arm.bats`. The two older generator suites now clear the variable; the loop reports 62/62 passing.
- **Commits one run.** That is each of the five divergent-design (DD) fixtures once per arm: 10 live calls, 277,767 tokens, 1.69 USD, which the loop reports already spent. The baseline used about 20% of the skill arm's tokens. The skill arm's committed reports and stamps are regenerated, and the DD eval still passes 5/5.
- **What the data says** (the loop's reading, in its research doc): the baseline already put the recommendation first and used a per-option table. So it proposes one cut, trimming DD's display template (triage item W3). The baseline skipped DD's core steps: no options beyond the user's, no do-nothing option, no stated confidence. So the routing layer is not proposed for a cut.
- **Not measured:** the repo has no research-plan-implement fixtures, so every RPI rule is reported as not exercised.
- **Replaces five shared review reports.** The branch overwrites `docs/reviews/code-fact-check-report.md`, its `-r1`, `-r2` and `-r3` copies, and `code-fact-check-submitted-claims.md`. Their last versions on main are an earlier unit's reports (7cdbf844, the k=3 fact-check of `fix/q439-hermetic-git`). Git keeps the old text, but after the merge these paths show this branch's reports.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at f594e368 next iteration; the W3 trim becomes a roadmap item | None more | A reader of those five shared report paths sees this branch's reports, not the q439 ones |
| **[2] drop** | The brief closes and nothing merges; the 1.69 USD run is not kept | None | The triage cuts stay unmeasured |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4), for example to restore the five reports under their old text | Another merge entry | That pass may change more than you asked |

- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md`, 0 red and 11 amber rows, none open. Fact-check runs per pass in that rubric: 1, 1, 3 (the loop's own count, not checked).
- **Read:** the research doc `docs/working/research-2026-12-15-no-workflow-baseline-arm.md` on branch `feat/no-workflow-baseline-arm` (its per-cluster verdicts and "For the dev cycle"); the triage `docs/working/triage-2026-12-14-duet-audits.md`.
- **Blocks:** roadmap In flight "Agent: a no-workflow Opus 5.5 baseline arm before any scaffolding cut".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer.
- **If the answer differs:** [2] closes the brief; [3] re-dispatches it with your note.

TIP f594e368f71f62316581c74e44cc46cdf7d40521. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md f594e368f71f62316581c74e44cc46cdf7d40521 bcc31c3e6268f82f4c8870503d9bbb6e41c905f1
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A docs/reviews/api-consistency-review-2026-12-15.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M docs/reviews/code-fact-check-report-r1.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M docs/reviews/code-fact-check-report-r2.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M docs/reviews/code-fact-check-report-r3.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M docs/reviews/code-fact-check-report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M docs/reviews/code-fact-check-submitted-claims.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A docs/reviews/performance-review-2026-12-15.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A docs/reviews/security-review-2026-12-15.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A docs/working/research-2026-12-15-no-workflow-baseline-arm.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/generate-reports-arm.bats
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/generate-reports-web-grant.bats
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/generate-reports.bats
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.no-workflow.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.no-workflow.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.no-workflow.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.no-workflow.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.no-workflow.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.no-workflow.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.no-workflow.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.no-workflow.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.no-workflow.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.no-workflow.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.no-workflow.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.no-workflow.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.no-workflow.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.no-workflow.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.no-workflow.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/generate-reports.bash
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/runner-contract.bash
> rubric docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md: clean docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md: 0 red and 11 amber rows, none open
> rubric docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md: 1, 1, 3 (the loop's own count, not checked)

The marker body (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md f594e368f71f62316581c74e44cc46cdf7d40521
> Brief docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md is done
> (Status set to done in e161f1ef). Results are in
> docs/working/research-2026-12-15-no-workflow-baseline-arm.md.
>
> What landed:
> - test/skills/generate-reports.bash takes REPORT_ARM=no-workflow. That arm
>   sends the same fixture prompt, tools and isolation flags, but no
>   --system-prompt-file and no fixture_base. It writes
>   <fixture>.no-workflow.* files beside the skill arm's and refuses unknown
>   arm values. The runner's header and usage text name the arm.
> - test/generate-reports-arm.bats: 8 hermetic tests with a strict PATH-shim
>   claude stub. All three generator suites pass 62/62, also with REPORT_ARM
>   exported. scripts/hermeticity-lint --root . passes.
>   scripts/confine-tests.sh --probe exits 3. Its first line:
>   "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."
> - The live run: each divergent-design fixture once per arm, 10 claude -p
>   calls, 277,767 tokens, 1.69 USD. The skill arm took 231,304 tokens and
>   1.47 USD; the baseline 46,463 tokens and 0.22 USD. All 10 runs had
>   is_error false.
>
> Things the owner should know:
> - There are no RPI (research-plan-implement) fixtures in the repo, though
>   the brief assumed them. Only DD (divergent-design) was run. Every
>   RPI-dependent rule is reported as not exercised, and building RPI
>   fixtures is listed as a measurement gap.
> - The data supports one cut unit, in the [S] (scaffolding-audit) cluster
>   "format policing", item W3: trim DD's display template. The [S]
>   clusters are defined in docs/working/triage-2026-12-14-duet-audits.md,
>   "What the [S] clusters contain". The data covers no other cluster, so
>   no other cuts are proposed.
> - The committed skill-arm stamps now warn that the harness hash changed.
>   The warning does not fail, and the DD eval still passes 5/5.
>
> Review: three code-review passes, which is the loop's 3-iteration cap.
> Fact-check runs were 1, 1, 3. Rubric:
> docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md.
> - The loop ended on exit condition 1 (clean convergence): no red rows,
>   and all 11 amber rows are fixed or acknowledged. build-loop.sh --check
>   reports the rubric clean.
> - The final pass found ambers. They were fixed after that pass, so the
>   rubric carries no "Loop closed at" line.
> - Rubric row A7 is acknowledged, not fixed. Commit 3147a00a's body calls
>   a ".failed gap" deferred. Three fact-check runs showed that gap does
>   not exist: a failed run still writes its report file, so the eval
>   fails loudly. 19b702d5's body carries the correction. No unit should
>   be filed for that gap.
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu

### Q-465 · merge-2026-12-15-which-code-review-runs-b238ad40be46
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the "which code-review runs" probe at b238ad40? It is a research doc only. Its finding: on Claude Code 2.1.347, every way of calling `code-review` reaches your harness skill, not the built-in.

**If you say no:** nothing merges. The finding stays only on its branch, and the roadmap item for triage A3 (your Duet-audit triage's question of which `code-review` wins) stays open.

What it found (the loop's report):
- **Every path reaches the harness skill.** That covers the Skill tool, a typed `/code-review` in a headless `claude -p` call, the interactive `/` menu, and the call `workflows/pr-prep.md` makes. Each was told apart by an observable (the skill's base directory line, or the input-token size of its text), not the model's own account.
- **The built-in still exists.** A `--safe-mode` control run shows Claude Code's own `/code-review`; your user-level skill of the same name hides it. So no rename question arises.
- **Scope:** this holds with no project-level `.claude/skills` or `.claude/commands` copy of `code-review` present, which is the case in this repo today. The probes cost about $1.17 of quota.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at b238ad40 next iteration and closes triage A3 as "harness wins on 2.1.347" | None more | A later Claude Code version changes the precedence; the idea log holds a seed to re-probe on version bumps |
| **[2] drop** | The brief closes and nothing merges | None | The result is lost, and A3 stays open |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | Another merge entry | That pass may change more than you asked |

- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md`, 0 red and 13 amber rows, none open. Fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).
- **Read:** the research doc `docs/working/research-2026-12-15-which-code-review-runs.md` on branch `research/which-code-review-runs`.
- **Blocks:** roadmap In flight "Agent: which `code-review` runs, the harness skill or the built-in?".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer.
- **If the answer differs:** [2] closes the brief; [3] re-dispatches it with your note.

TIP b238ad40be4645c39af98c8b7b1fb69ad5a4c91f. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-15-which-code-review-runs.md b238ad40be4645c39af98c8b7b1fb69ad5a4c91f a3c8e788fd8a8f4a7817e52dce894603c8c4331b
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final-r1.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final-r2.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final-r3.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final2-r1.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final2-r2.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final2-r3.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final2.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-i1.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/security-review-2026-12-14-which-code-review-runs-final.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/security-review-2026-12-14-which-code-review-runs-final2.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/security-review-2026-12-14-which-code-review-runs.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md M docs/working/briefs/2026-12-15-which-code-review-runs.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/working/research-2026-12-15-which-code-review-runs.md
> rubric docs/working/briefs/2026-12-15-which-code-review-runs.md: clean docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md: 0 red and 13 amber rows, none open
> rubric docs/working/briefs/2026-12-15-which-code-review-runs.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md: 1, 3, 3 (the loop's own count, not checked)

The marker body (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-which-code-review-runs.md b238ad40be4645c39af98c8b7b1fb69ad5a4c91f
> Result: on Claude Code 2.1.347 every probed call path for code-review reaches the
> harness skill, not the built-in /code-review. The built-in exists (a --safe-mode
> control shows it), but the user-level skill of the same name hides it. Paths: the
> Skill tool, a typed /code-review in headless claude -p, the interactive / menu,
> and the call workflows/pr-prep.md makes (an agent runs it through the Skill tool).
> No owner question: the brief asks one (renaming the skill) only if the built-in wins.
>
> Scope: the user-level skill against the built-in, with no project-level
> .claude/skills or .claude/commands code-review present. That is the case for this
> repo's worktrees today. Probes cost about $1.17 of quota.
>
> Review: three /code-review runs (passes with 1, 3 and 3 fact-check runs).
> Rubric docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:
> 0 red; 13 amber, all fixed or acknowledged with revisit triggers; loop closed at
> 885297cd, iteration 3 of 3. One amber (a comment-only gap in the quoted probe
> script) re-fired after a fix and was acknowledged rather than fixed at the cap.
>
> Research doc: docs/working/research-2026-12-15-which-code-review-runs.md
> (see its For the dev cycle section: close A3, the triage item asking which
> code-review wins; an optional recheck on Claude Code version bumps).
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu
