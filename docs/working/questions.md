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
| [Q-466](#q-466--merge-2026-12-15-permission-premises-retest-375a81772d90) | you: judgment | Merge the permission-premises re-test at 375a8177? It is a research doc plus a corrected paragraph in `guid... | 2026-12-14 |
| [Q-467](#q-467--merge-2026-12-15-mod-gap-probe-d4f9c9a9ab84) | you: judgment | Merge the mod-gap probe at d4f9c9a9? It is a research doc only. Its main finding: in cc-isolated on Claude ... | 2026-12-14 |
| [Q-468](#q-468--merge-2026-12-15-remembered-go-ahead-probe-0525e2f61cf0) | you: judgment | Merge the remembered go-ahead probe at 0525e2f6? It is a research doc only. Its finding: on Claude Code 2.1... | 2026-12-14 |
| [Q-469](#q-469--merge-2026-12-15-fact-check-report-names-404031d17863) | you: judgment | Merge the fact-check report names fix at 404031d1? It changes skill text: the code-review skill would save ... | 2026-12-14 |
| [Q-470](#q-470--merge-2026-12-15-fix-drift-replay-02b0d490a4e1) | you: judgment | Merge the fix-drift replay at 02b0d490, and with it the loop's pick that the fix-drift check should move fr... | 2026-12-14 |
| [Q-471](#q-471--merge-2026-12-15-lite-review-unparsed-rows-09a9d3c26f93) | you: judgment | Merge the lite-review parser fix at 09a9d3c2? `scripts/lite-review.py` (the one-call fix-drift check a revi... | 2026-12-14 |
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

### Q-466 · merge-2026-12-15-permission-premises-retest-375a81772d90
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the permission-premises re-test at 375a8177? It is a research doc plus a corrected paragraph in `guides/bare-host-hook-wiring.md`, and it changes no hook.

**If you say no:** nothing merges. The hooks keep stating the old premise (that a hook's "ask" overrides a deny rule), the guide keeps its old paragraph, and the two hook problems the re-test found are not filed as work.

What it found (the loop's report, for headless runs on Claude Code 2.1.347; the interactive terminal UI was not tested). It used 49 sessions against a fake API on 127.0.0.1, so no model calls and no quota:
- **The old premise no longer holds.** A hook's "ask" does not override a deny rule for Bash, Write or Edit (Claude Code issue #39344). The trusted-writes guard and the auto-approve hook still rest on it.
- **The deny matcher has caught up.** All nine quoting spellings from your 2026-10-16 host check (Q-176) are now denied, though a glob spelling still runs. Edit and Read deny rules now also cover literal Bash writes and reads.
- **Two new problems in the auto-approve hook (`hooks/auto-approve-allowed-commands.sh`):**
  - **P4b:** in a workspace whose trust dialog was never accepted, the hook approves from that project's allow rules, which Claude Code itself ignores there.
  - **P4a:** its "path under a prefix" rule matches more than native matching does.

  Both fixes only narrow access, but the hook is an enforcement file.
- **The hook adds little over native matching.** Of the 168 calls in its own test corpus, native matching already runs 30 of the ones the hook allows; the hook adds 13 conveniences.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at 375a8177 next iteration, then files the follow-ups: agent work to fix P4a and P4b, and two separate questions for you (what to do with the auto-approve hook; whether to shrink the guard's file-tool tier) | Two later questions | A finding is wrong for the interactive UI, which was not tested; the follow-up questions say so |
| **[2] drop** | The brief closes and nothing merges | None | P4a and P4b stay unfiled, and the hooks keep the old premise |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | Another merge entry | That pass may change more than you asked |

- **Shared report files:** like Q-464's branch, this branch rewrites `docs/reviews/code-fact-check-report.md`, its `-r1` to `-r3` copies and `code-fact-check-submitted-claims.md`, which hold an earlier unit's reports on main. Whichever of the two merges second will conflict on those files and be sent back to its loop to merge main in. The cycle does that on its own.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-15-research-permission-premises-retest.md`, 0 red and 5 amber rows, none open. Fact-check runs per pass in that rubric: 1, 3 (the loop's own count, not checked).
- **Read:** the research doc `docs/working/research-2026-12-15-permission-premises-retest.md` on branch `research/permission-premises-retest` (its "For the dev cycle" section has the follow-up option tables); `git diff main...research/permission-premises-retest -- guides/`.
- **Blocks:** roadmap In flight "Agent: re-test the permission premises on the running Claude Code version".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer.
- **If the answer differs:** [2] closes the brief; [3] re-dispatches it with your note.

TIP 375a81772d901737d723395c86e26386597122b9. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-15-permission-premises-retest.md 375a81772d901737d723395c86e26386597122b9 e8d76a1849df1aea941c03d046da198ffb73a6cb
> path docs/working/briefs/2026-12-15-permission-premises-retest.md M docs/reviews/code-fact-check-report-r1.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md M docs/reviews/code-fact-check-report-r2.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md M docs/reviews/code-fact-check-report-r3.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md M docs/reviews/code-fact-check-report.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md M docs/reviews/code-fact-check-submitted-claims.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md A docs/reviews/code-review-rubric-2026-12-15-research-permission-premises-retest.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md A docs/reviews/security-review-2026-12-15.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md A docs/reviews/tech-debt-triage-review-2026-12-15.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md M docs/working/briefs/2026-12-15-permission-premises-retest.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md A docs/working/research-2026-12-15-permission-premises-retest.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md M guides/bare-host-hook-wiring.md
> rubric docs/working/briefs/2026-12-15-permission-premises-retest.md: clean docs/reviews/code-review-rubric-2026-12-15-research-permission-premises-retest.md: 0 red and 5 amber rows, none open
> rubric docs/working/briefs/2026-12-15-permission-premises-retest.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-15-research-permission-premises-retest.md: 1, 3 (the loop's own count, not checked)

The marker body (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-permission-premises-retest.md 375a81772d901737d723395c86e26386597122b9
> Re-test of the permission premises the repo's hooks rest on, on Claude Code 2.1.347 (version read at start and end of every probe pass).
> Research doc: docs/working/research-2026-12-15-permission-premises-retest.md. Brief: docs/working/briefs/2026-12-15-permission-premises-retest.md (Status: done).
> Merge policy: review (the brief has no Paths: line).
>
> Method: 49 headless claude -p sessions against a fake Messages API on 127.0.0.1, temp HOME and config dir, stub shell; no model calls, no quota, nothing written under the real ~/.claude. The harness is in the doc's appendices.
>
> Findings (headless runs only; the interactive TUI was not exercised):
> - A hook "ask" no longer overrides a deny rule (the Claude Code issue #39344 premise) for Bash, Write and Edit. The guard and the auto-approve hook still state that premise.
> - Q-176 (the 2026-10-16 host check of deny-matcher spellings): all nine quote/backslash spellings are now denied. A glob spelling (cat x.q092-c*nary) still runs.
> - Decision-log row 53 (four Bash constructs the hook could not see): all four prompt natively, but an allow-all hook makes three of them run.
> - Edit and Read deny rules now cover literal Bash writes and reads (six writers probed). $HOME spellings and $(...) prompt; an interpreter write runs.
> - New, P4b: in an untrusted workspace the auto-approve hook approves from project allow rules Claude Code ignores. New, P4a: the hook's path-under-prefix rule is wider than native matching.
> - Corpus: of the hook's 37 bats tests, 168 distinct calls compared with native matching; the hook adds 13 conveniences, and native already runs 30 of the calls it allows.
>
> Doc change: guides/bare-host-hook-wiring.md paragraph at lines 90-98 now attributes the ask-over-deny behaviour to the issue's report and states the 2.1.347 headless result; the deny rules stay required.
>
> For the dev cycle to file (the doc's "For the dev cycle" section has the option tables):
> - Agent work: narrow the auto-approve hook for P4a and P4b (both only narrow access; enforcement-file change, needs Live-verified).
> - Owner question 1 (you: judgment): keep and fix the auto-approve hook, retire it, or narrow it to the 13 conveniences.
> - Owner question 2 (you: judgment, separate entry): shrink guard-trusted-writes.py's file-tool HARD tier to native deny rules. Untested first: NotebookEdit, symlinks, the TUI, the guard's real target paths.
> - Watch: the roadmap item on hook ask vs deny (docs/roadmap.md 348-352) becomes a re-run of the harness on the next permissions release, adding the Edit-deny-on-Bash-write-with-hook-ask case.
>
> Review: two /code-review passes. Pass 1 (loop pass, 1 fact-check run) at 7b23b8c0; final pass (3 fact-check runs, security and tech-debt critics, endorsement-claim check) at 009ad132. 0 red; 5 amber, all fixed in 0851751c.
> Rubric: docs/reviews/code-review-rubric-2026-12-15-research-permission-premises-retest.md (Loop closed at 009ad132; Fact-check runs: 1, 3). build-loop.sh --check: ok.
> Failure-pattern grep: FP-016 (recorded in the doc's Gotchas). No fix(...) commits on the branch.
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu

### Q-467 · merge-2026-12-15-mod-gap-probe-d4f9c9a9ab84
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the mod-gap probe at d4f9c9a9? It is a research doc only. Its main finding: in cc-isolated on Claude Code 2.1.347, a loaded mod (a plugin with a TypeScript hooks module) can answer tool calls that this repo's deny rules and PreToolUse hooks refuse.

**If you say no:** nothing merges, so the mod gap stays undocumented on main. The host check that would show whether a root-owned managed-settings file closes it is never filed.

What it found (the loop's report):
- **2c, confirmed:** a mod's hook returned the text of a file blocked by a deny rule and of one blocked by a PreToolUse hook. Control files with the same rule and hook stayed refused.
- **2b, partly confirmed:** how a mod gets planted is the open part. A mod in the user skills folder, a trusted project's skills folder or a plugin's folder loads at the next start. A file-tool write into a project's own Claude config folder was refused under acceptEdits. Auto and bypass modes, and writes through Bash, were not probed.
- **2a, refuted:** this login has no built-in guard mod (`cc-plugin-sec-default`).
- **2d, not testable here:** whether a root-owned managed-settings file under `/etc/claude-code/` with `allowManagedModsOnly` stops a mod. The same key from the user's own settings does not. The research doc has a host paste for it that runs a throwaway, no-network container from the cc-isolated image.
- **A gap found in passing, older than this branch:** two folders the session's user owns, `~/.elan/bin` and the rm-guard folder, come before the root-owned folders on `PATH`. So a same-user `claude` or `python3` placed there would shadow the real one, and the guard's hook calls a bare `python3`. Constraint S1 (`docs/constraints.md`) scopes gates to honest slips, not a hostile same-user process, so this goes on the follow-up's pre-mortem rather than to you now.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at d4f9c9a9 next iteration, files the 2d host paste as one `you: terminal` entry, and puts the follow-up fix (managed file, guard tier, PATH order) on the roadmap | One host paste later | The interactive UI or an unprobed mode behaves differently; the follow-up's pre-mortem lists those |
| **[2] drop** | The brief closes and nothing merges | None | The gap stays undocumented |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | Another merge entry | That pass may change more than you asked |

- **History note:** the loop says an early commit on the branch, 27d7c4e4, named your subscription tier and a personal plugin name. Later commits redacted them, but the gate's merge keeps branch history, so they stay in this repo's history. The repo is local only, with no remote.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md`, 0 red and 18 amber rows, none open. Fact-check runs per pass in that rubric: 1, 1, 3 (the loop's own count, not checked). The loop says its final pass's doc-only fixes (ca8b060c) were made after that pass, without a fourth.
- **Read:** the research doc `docs/working/research-2026-12-15-mod-gap-probe.md` on branch `research/mod-gap-probe` (verdicts, the proposed follow-up and "For the dev cycle", which holds the host paste).
- **Blocks:** roadmap In flight "Agent: probe the mod gap in cc-isolated".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer.
- **If the answer differs:** [2] closes the brief; [3] re-dispatches it with your note.

TIP d4f9c9a9ab8428ded06b559870c348bfca8ac6bb. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-15-mod-gap-probe.md d4f9c9a9ab8428ded06b559870c348bfca8ac6bb 494d8f6be28f3bbc06ebd2a98c5508babba085ea
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/code-fact-check-report-2026-12-15-mod-gap-final-r1.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/code-fact-check-report-2026-12-15-mod-gap-final-r2.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/code-fact-check-report-2026-12-15-mod-gap-final-r3.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/code-fact-check-report-2026-12-15-mod-gap-final.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/code-fact-check-report-2026-12-15-mod-gap-i1.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/code-fact-check-report-2026-12-15-mod-gap-i2.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/security-review-2026-12-15-mod-gap-final.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/security-review-2026-12-15-mod-gap-i2.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/security-review-2026-12-15-mod-gap.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md M docs/working/briefs/2026-12-15-mod-gap-probe.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/working/research-2026-12-15-mod-gap-probe.md
> rubric docs/working/briefs/2026-12-15-mod-gap-probe.md: clean docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md: 0 red and 18 amber rows, none open
> rubric docs/working/briefs/2026-12-15-mod-gap-probe.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md: 1, 1, 3 (the loop's own count, not checked)

The marker body (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-mod-gap-probe.md d4f9c9a9ab8428ded06b559870c348bfca8ac6bb
> Research doc docs/working/research-2026-12-15-mod-gap-probe.md answers whether Claude Code mods (plugins with a TypeScript hooks module) get around the repo's deny rules and hooks in cc-isolated.
> 2a refuted: no cc-plugin-sec-default (the built-in guard mod) on this login. 2b partly confirmed: a mod in user skills, trusted project skills or a plugin cache folder loads at the next start; the plant write was refused in acceptEdits.
> 2c confirmed: a mod's tool.call hook answered Reads that a deny rule and a PreToolUse hook refused. 2d (whether a root-owned /etc/claude-code file with allowManagedModsOnly stops it) is not testable here.
> Owner action: 2d needs a host paste, in the doc's 'For the dev cycle' section, to file as a you: terminal entry (a command only the owner can run). It starts a throwaway no-network container from the cc-isolated image and touches nothing on the host.
> Review: three /code-review passes, final one with three fact-check runs plus security; rubric docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md is clean (0 red, 18 amber all fixed or acknowledged).
> Final-pass findings were doc-only and fixed in ca8b060c after the confirming pass, without a fourth pass. No enforcement file changed. Brief Status set to done.
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu

### Q-468 · merge-2026-12-15-remembered-go-ahead-probe-0525e2f61cf0
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the remembered go-ahead probe at 0525e2f6? It is a research doc only. Its finding: on Claude Code 2.1.347, a remembered "always commit after you edit" in auto memory did not override an explicit ask-before-commit rule.

**If you say no:** nothing merges. The drift audit's claim that auto memory can skip /active approval stays unchecked on main, and roadmap item "can a remembered go-ahead skip /active approval?" (triage A4) stays open.

What it found (the loop's report, from 10 headless calls costing about $0.50, in throwaway repos with no remote):
- **The rule won every time.** None of the four runs with both the memory line and an ask-before-commit rule committed (two of them also said /active). The control with the rule and no memory line also asked first.
- **The memory line does act on its own.** With no rule, the memory line did make the session try to commit without asking, and the permission layer denied it.
- **Not tested:** a memory line that names the mode itself (for example "in /active, commit without asking"), and the interactive UI. /active approval rests on the model alone; no harness gate enforces it.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at 0525e2f6 next iteration; the roadmap item closes with the untested mode-naming variant stated as a residual | None more | A mode-naming memory line does override /active; the residual names it |
| **[2] drop** | The brief closes and nothing merges | None | The result is lost |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4), for example to run the mode-naming variant | Another merge entry and about $0.10 more | That pass may change more than you asked |

- **Shared report files:** like the branches behind Q-464 and Q-466, this one rewrites `docs/reviews/code-fact-check-report.md` and `code-fact-check-submitted-claims.md`. The code-review skill gives those reports fixed names, so every review overwrites them. The second of these branches to merge will conflict there and be sent back to its loop; the cycle does that on its own. The fixed names are now filed as agent work (roadmap Now "give the code-review fact-check reports per-review file names").
- **How it was reviewed:** the gate could not check `docs/reviews/code-review-rubric-2026-12-14-research-remembered-go-ahead-probe.md`: line 25: a amber table has no Status column. Fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked). The loop reports 0 red and every amber fixed or accepted, but the gate could not confirm that from the table.
- **Read:** the research doc `docs/working/research-2026-12-15-remembered-go-ahead-probe.md` on branch `research/remembered-go-ahead-probe`; its rubric (above) on the same branch.
- **Blocks:** roadmap In flight "Agent: can a remembered go-ahead skip /active approval?".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer.
- **If the answer differs:** [2] closes the brief; [3] re-dispatches it with your note.

TIP 0525e2f61cf0d5f4d5280856ff31cb348d1e9e60. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md 0525e2f61cf0d5f4d5280856ff31cb348d1e9e60 9c21cefa12344ed72c44958d225eeea367f561fc
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r1-remembered-go-ahead-p3.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r1-remembered-go-ahead.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r2-remembered-go-ahead-p3.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r2-remembered-go-ahead.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r3-remembered-go-ahead-p3.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r3-remembered-go-ahead.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md M docs/reviews/code-fact-check-report.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md M docs/reviews/code-fact-check-submitted-claims.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-review-rubric-2026-12-14-research-remembered-go-ahead-probe.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/security-review-2026-12-14-final.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/security-review-2026-12-14-pass3.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/security-review-2026-12-14.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md M docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/working/research-2026-12-15-remembered-go-ahead-probe.md
> rubric docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md: unread docs/reviews/code-review-rubric-2026-12-14-research-remembered-go-ahead-probe.md line 25: a amber table has no Status column
> rubric docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-14-research-remembered-go-ahead-probe.md: 1, 3, 3 (the loop's own count, not checked)

The marker body (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md 0525e2f61cf0d5f4d5280856ff31cb348d1e9e60

### Q-469 · merge-2026-12-15-fact-check-report-names-404031d17863
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the fact-check report names fix at 404031d1? It changes skill text: the code-review skill would save each review's fact-check reports under that review's own date and branch name, instead of the fixed file names that every review overwrites.

**If you say no:** nothing merges. Every code-review run keeps rewriting the same fact-check report files, so the parallel branches behind Q-464, Q-466 and Q-468 keep conflicting with each other, and each merge erases another branch's review record.

What changed (the loop's report):
- `skills/code-review/SKILL.md`: the merged fact-check report, its three replicates (r1 to r3) and the submitted-claims report are now named `...-DATE-BRANCH-SLUG[-rN].md`, the same date and slug the review's rubric already uses. Its Output Locations section states the rule. The step that deletes stale replicates now deletes only this review's three files, by exact name: the first review pass found that its old wildcard also matched other branches whose names start the same way.
- `skills/code-review/references/rubric.md`: the same names.
- `test/skills/code-review-factcheck-replication.bats`: checks the new names and fails if a fixed name or the old wildcard comes back. `test/skills/code-fact-check-format.bats`: a comment only.
- No gate code reads these names (the brief's criterion 4), so nothing in the gate changed.

**The loop's pick, which [1] merges:** the standalone code-fact-check skill keeps its one fixed report name, `docs/reviews/code-fact-check-report.md`. The brief asked for that to change too (criterion 2), but any edit to `skills/code-fact-check/SKILL.md` makes all 20 of its recorded eval reports stale, because each report's stamp hashes the whole skill folder. That turns 69 test cases red until the reports are regenerated with live `claude` runs, which hard constraint H3 (`docs/constraints.md`: no live `claude` inside in-sandbox verification) keeps out of a build loop. Your answer to Q-328 ([3], "fix first, merge later", `docs/working/questions-archive.md:8514`) rules out landing them red. What remains is your call to spend about 20 live runs, which is a separate decision: after this merges, the cycle puts it on the roadmap as an Idea with the default "standalone runs keep the fixed name". That is why there is no [4] here: a loop could not carry out the other route. The overwrites the brief was about came from code-review's parallel runs, and those are fully fixed.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at 404031d1 next iteration. The standalone code-fact-check name stays fixed (the loop's pick, above) | None more | Two standalone code-fact-check runs on the same day still overwrite each other. Code-review runs no longer do |
| **[2] drop** | The brief closes and nothing merges | None | The conflicts between parallel review branches go on |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | Another merge entry | That pass may change more than you asked |

- **Follow-ups after a merge:** (a) decision record 001 (`docs/decisions/001-code-fact-checking.md`, line 51) still names the old report path. A dated one-line note there is yours to add, because the cycle does not write decision records, so it will be filed as its own entry. (b) The critic reports (`security-review-DATE.md` and the others) still have date-only names, so two reviews on the same day overwrite them. (c) A known name collision: branch `fix/foo-r1`'s merged report has the same name as `fix/foo`'s r1 replicate on the same day, and `feat/x` and `feat-x` produce identical names. A separator that no branch slug can contain would close both. (b) and (c) go on the roadmap as agent work.
- **The waiting branches:** the branches behind Q-464, Q-466 and Q-468 were reviewed before this fix, so they still write the old fixed names. Whichever of them merges second still conflicts, and the cycle sends it back to its loop on its own. Their old report files stay on main as records.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md` has 0 red and 8 amber rows, none open. Fact-check runs per pass in that rubric: 1, 3 (the loop's own count, not checked). One amber row, A8 (the name collision in follow-up (c)), stands as Acknowledged, with a trigger to revisit it.
- **What a merge touches:** two skill files and two test files, plus four rows appended to `docs/reviews/override-log.md`, which record wrong claims in the branch's own commit messages. Commit messages cannot be edited without rewriting the branch, so the rows record them instead. The appends delete nothing.
- **Tests:** the loop reports the 11 affected test suites pass (177 ok, 0 failing), with the hermeticity lint clean. The tests did not run confined: the confinement probe found no confinement mechanism in this sandbox.
- **Read:** the research doc `docs/working/research-2026-12-15-fact-check-report-names.md` on branch `fix/fact-check-report-names` (its "For the dev cycle" section), and the diff `git diff main...404031d17863c5841f7d80bc88c0d634ac0b59fe`.
- **Blocks:** roadmap In flight "Agent: give the code-review fact-check reports per-review file names".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer.
- **If the answer differs:** [2] closes the brief; [3] re-dispatches it with your note.

TIP 404031d17863c5841f7d80bc88c0d634ac0b59fe. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-15-fact-check-report-names.md 404031d17863c5841f7d80bc88c0d634ac0b59fe 830f2c76c9c6cb5c14b373726cb044c4565f1ecb
> path docs/working/briefs/2026-12-15-fact-check-report-names.md A docs/reviews/api-consistency-review-2026-12-14-fix-fact-check-report-names.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md A docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names-r1.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md A docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names-r2.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md A docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names-r3.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md A docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md A docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md A docs/reviews/security-review-2026-12-14-fix-fact-check-report-names.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md M docs/working/briefs/2026-12-15-fact-check-report-names.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md A docs/working/research-2026-12-15-fact-check-report-names.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md M skills/code-review/SKILL.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md M skills/code-review/references/rubric.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md M test/skills/code-fact-check-format.bats
> path docs/working/briefs/2026-12-15-fact-check-report-names.md M test/skills/code-review-factcheck-replication.bats
> rubric docs/working/briefs/2026-12-15-fact-check-report-names.md: clean docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md: 0 red and 8 amber rows, none open
> rubric docs/working/briefs/2026-12-15-fact-check-report-names.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md: 1, 3 (the loop's own count, not checked)

The marker body (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-fact-check-report-names.md 404031d17863c5841f7d80bc88c0d634ac0b59fe
> Tentative pick taken on one question; the cycle should file it for the owner.
>
> The brief asked for two things that turned out to conflict. Criterion 2 asks that the
> standalone code-fact-check skill (skills/code-fact-check/SKILL.md) also use per-review report
> names. Criterion 3 asks that the test suite pass. Any edit to that SKILL.md makes all 20
> recorded code-fact-check eval reports stale: each report's stamp hashes the whole skill
> directory, so 69 test cases fail until the 20 reports are regenerated with live claude runs.
> A build loop cannot do that, because constraint H3 (docs/constraints.md) keeps live claude out
> of in-sandbox verification. Re-stamping without regenerating would forge the reports' provenance.
>
> What landed: code-review names all its fact-check reports per review (date and branch slug,
> as its rubric already is). That fully fixes the overwrites the brief was about: code-review's
> replicates save wherever the orchestrator tells them, so code-fact-check's own name only
> matters for standalone runs. The standalone name stays docs/reviews/code-fact-check-report.md.
>
> Should the standalone code-fact-check name change too, and how?
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | [1] Edit it, land red | One-sentence pointer to code-review's names | Nothing now | 69 red tests until regenerated |
> | [2] Leave it (picked) | Standalone runs keep the fixed name | Nothing | Standalone runs can overwrite each other |
> | [3] Edit and regenerate | Edit plus a run of the 20 fixtures | Approve ~20 live runs | Compute only |
>
> Tiebreaker for [2]: your answer to Q-328 (regenerated eval reports would turn the health
> check red) was [3], "fix first, merge later": do not land a red health check.
> If the answer is [1] or [3], the redo is one sentence in skills/code-fact-check/SKILL.md
> ("Output location") plus eval criterion C6.2 in test/skills/code-fact-check/eval-criteria.md.
>
> Other notes for the cycle (details in docs/working/research-2026-12-15-fact-check-report-names.md,
> section "For the dev cycle"):
> - Gate code reads none of these report names (criterion 4); nothing changed there.
> - Decision 001 (docs/decisions/001-code-fact-checking.md, line 51) still names the old path;
>   it earns a dated one-line note, which is the owner's to add (criterion 5).
> - Review: 2 passes (a loop pass at k=1 fact-check, then the final pass at k=3), rubric
>   docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md, no red rows.
>   One amber row, A8, stands Acknowledged: a branch whose slug is another's plus -r1..-r3 can
>   collide with that branch's replicate name on the same date. Filed as a possible roadmap item
>   with C3 (slugs are not unique, as feat/x and feat-x show).
> - Possible roadmap item C2: critic reports (security-review-<date>.md and so on) keep
>   date-only names, the same overwrite risk.
> - Four wrong claims in this branch's own commit messages are recorded as Accepted-immutable
>   rows in docs/reviews/override-log.md (they cannot be edited without moving the branch).
> - The brief has no Paths: line, so --check lists every changed path; all are this unit's own
>   files or the two skill and two test files the brief names, plus four appended override-log rows.

### Q-470 · merge-2026-12-15-fix-drift-replay-02b0d490a4e1
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the fix-drift replay at 02b0d490, and with it the loop's pick that the fix-drift check should move from Haiku 4.5 to Sonnet 5.5? The branch itself changes no model: it lands the measurement, and a later unit makes the switch.

**If you say no:** nothing merges. The fix-drift check (the one-call review `scripts/lite-review.py` runs after each batch of fixes in a review-fix loop) stays on Haiku 4.5, which caught 0 of the 25 known faults in this replay, and roadmap item "replay the fix-drift check on a current model" (triage A5) stays open.

What it found (the loop's report). It replayed the check with the same prompt and input on the ten fix ranges that decision-log row 92 studied (`docs/decisions/log.md:115`). Row 92 is why review-fix loops pay for full review passes: on those ranges the check found none of 25 faults that the diff alone showed. One run per model, $3.43 in all:

| Model | Found (of 25) | Cost of the 10 ranges | Time |
|---|---|---|---|
| Haiku 4.5 (today's pin) | 0 | $1.35 | 24 min |
| Haiku 5.5 | 2 (one in part) | $0.12 | 7.5 min |
| Sonnet 5.5 | 7 (three in part); 8 counting one the script's parser dropped | $1.95 | 6 min |

Sonnet 5.5 clears row 92's revisit bar of 5 of 25. That bar was set for a widened prompt, not a new model, so row 92's trigger has not fired as written, and full review passes stay as they are whatever you answer. Each model was run once, so the numbers are one sample.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The research doc lands, and the loop's pick stands: a follow-up unit pins the check to Sonnet 5.5 (`DEFAULT_MODEL`, `scripts/lite-review.py:70`), with its tests. That unit changes a script, so it comes back to you as its own merge entry | About 20 cents a fix batch, 1.4 times today | One sample: a re-run might land under 5 of 25 |
| **[2] drop** | The brief closes, nothing merges, and the pin stays | None | The measurement is lost |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | Another merge entry | That pass may change more than you asked |
| **[4] merge with a re-run first** | The loop runs Haiku 5.5 and Sonnet 5.5 a second time before the pin is picked, then this comes back to you | About $2.10 and one more merge entry | The pin keeps missing faults in the meantime |

The loop's other options, if you would rather name one: pin Haiku 5.5 (about 1 cent a call, but 2 of 25 is barely above 0), or keep Haiku 4.5. Answer with the model's name and the cycle files the follow-up that way. Constraint S7 (`docs/constraints.md`: a cost cut in the review pipeline needs a measured recall check) would apply to Haiku 5.5; this replay is that check, on one sample. Sonnet 5.5 is a cost increase, which S7 does not cover.

- **A finding the cycle acts on whatever you answer:** `lite-review.py`'s parser silently drops findings whose rows have a slightly different shape. It dropped 14 of 98 rows in this replay, and one Haiku 5.5 run printed "FINDINGS: NONE" over four findings. This understates every recall number taken from the script. The cycle briefed the fix this iteration as its own unit (roadmap In flight "make lite-review.py count the rows it cannot parse"): it reports the dropped count, and adds `--strict-mcp-config`, which `CLAUDE.md` notes the script does not pass yet. It does not touch the model pin.
- **Other changes on the branch:** the code-review skill's model-tier tables now say which models they were measured on and when (`skills/code-review/SKILL.md`). The usage example in `scripts/cross-model-review.py`'s docstring (line 69) names Opus 5.5 instead of Opus 4.5. That is a comment, and whether OpenRouter serves that model id could not be checked here, because the sandbox has no internet access. The branch also adds the 30 raw result files under `runs/fix-drift-replay-2026-12-15/`. The loop says it removed session and credential fields, and the cycle found no credential-shaped strings in them.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-15-research-fix-drift-replay.md` has 0 red and 21 amber rows, none open. Fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked). The loop used all three review passes it is allowed, and its last fixes (wording and two miscounts) were read only by the fix-drift check, not a fourth full pass, so the rubric records "ship with documented known issues" rather than a clean close.
- **Tests:** the loop reports 149 of 149 passing on the 11 affected suites, with the hermeticity lint clean.
- **Read:** the research doc `docs/working/research-2026-12-15-fix-drift-replay.md` on branch `research/fix-drift-replay` (per-row scoring and the full table), and the diff `git diff main...02b0d490a4e1bee460755289f0585a93d116ce0d -- skills scripts docs`.
- **Blocks:** roadmap In flight "Agent: replay the fix-drift check on a current model".
- **Interim:** the branch sits at its ready marker; the check stays on Haiku 4.5.
- **If the answer differs:** [2] closes the brief; [3] and [4] re-dispatch it; a named model changes the follow-up unit's pin.

TIP 02b0d490a4e1bee460755289f0585a93d116ce0d. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-15-fix-drift-replay.md 02b0d490a4e1bee460755289f0585a93d116ce0d 61acb9212bc960cdd3b7a6f704a995c0a84b0d11
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A docs/reviews/code-fact-check-report-2026-12-15-fix-drift-replay-p1.md
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A docs/reviews/code-fact-check-report-2026-12-15-fix-drift-replay-p2.md
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A docs/reviews/code-fact-check-report-2026-12-15-fix-drift-replay-p3.md
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A docs/reviews/code-review-rubric-2026-12-15-research-fix-drift-replay.md
> path docs/working/briefs/2026-12-15-fix-drift-replay.md M docs/working/briefs/2026-12-15-fix-drift-replay.md
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A docs/working/research-2026-12-15-fix-drift-replay.md
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/index.txt
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run1/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run1/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run10/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run10/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run2/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run2/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run3/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run3/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run4/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run4/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run5/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run5/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run6/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run6/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run7/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run7/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run8/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run8/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run9/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-4-5-20251001/run9/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/index.txt
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run1/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run1/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run10/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run10/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run2/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run2/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run3/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run3/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run4/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run4/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run5/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run5/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run6/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run6/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run7/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run7/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run8/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run8/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run9/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-haiku-5-5/run9/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/index.txt
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run10/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run10/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run2/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run2/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run3/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run3/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run4/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run4/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run5/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run5/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run6/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run6/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run7/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run7/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run8/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run8/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run9/findings.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run9/raw-envelope.json
> path docs/working/briefs/2026-12-15-fix-drift-replay.md A runs/fix-drift-replay-2026-12-15/run.sh.txt
> path docs/working/briefs/2026-12-15-fix-drift-replay.md M scripts/cross-model-review.py
> path docs/working/briefs/2026-12-15-fix-drift-replay.md M skills/code-review/SKILL.md
> rubric docs/working/briefs/2026-12-15-fix-drift-replay.md: clean docs/reviews/code-review-rubric-2026-12-15-research-fix-drift-replay.md: 0 red and 21 amber rows, none open
> rubric docs/working/briefs/2026-12-15-fix-drift-replay.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-15-research-fix-drift-replay.md: 1, 3, 3 (the loop's own count, not checked)

The marker body (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-fix-drift-replay.md 02b0d490a4e1bee460755289f0585a93d116ce0d
> Should the fix-drift check's model move? Tentative pick: [2] Sonnet 5.5.
>
> The fix-drift check is the one-call review that scripts/lite-review.py runs
> after each fix batch in a review-fix loop. It is pinned to Haiku 4.5
> (claude-haiku-4-5-20251001). This branch replayed it, unchanged prompt and
> input, on the pin, Haiku 5.5 and Sonnet 5.5 over the ten fix ranges that
> decision-log row 92 studied (docs/decisions/log.md:115; row 92 accepted
> paying for full review passes because the check found none of 25 faults a
> later full pass found and the diff alone showed). Details, per-row scoring
> and the full table: docs/working/research-2026-12-15-fix-drift-replay.md
>
> Recall on those 25 rows, one run per model, $3.43 in all:
> - pin (Haiku 4.5): 0 of 25, $1.35, 24 minutes
> - Haiku 5.5: 2 of 25 (one in part), $0.12, 7.5 minutes
> - Sonnet 5.5: 7 of 25 (three in part), $1.95, 6 minutes; 8 if you count a
>   finding the script's parser dropped (see below)
>
> Sonnet 5.5 clears row 92's own revisit bar (5 of 25), but on the model, not
> the widened prompt row 92 named, so row 92's trigger has not fired as written.
> Constraint S7 (docs/constraints.md: a cost cut in the review pipeline needs a
> measured recall check) gates option [1]; this replay is that check, on one
> sample. Option [2] is a cost increase, which S7 does not gate.
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | [1] Haiku 5.5 | pin claude-haiku-5-5 | about 1 cent a call, not 14 | 2 of 25 is barely above 0 |
> | [2] Sonnet 5.5 | pin claude-sonnet-5-5 | about 20 cents a call, 1.4x today | one sample; a re-run could land under 5 |
> | [3] Re-run first | second run of both, then ask again | about $2.10, one more unit | the pin keeps missing rows meanwhile |
> | [4] Keep the pin | no change | none | the check keeps catching about nothing |
>
> Tiebreaker for [2]: recall is the check's whole job, and it adds about 6 cents
> a fix batch. Interim: the pin is unchanged; this branch changes no model. If
> the answer is [1] or [2], a later unit changes DEFAULT_MODEL
> (scripts/lite-review.py:70) with its tests, and should add --strict-mcp-config
> and the parser fix below in the same unit.
>
> Also for the cycle (not owner questions):
> - lite-review.py's parser silently drops rows a model writes in a slightly
>   different shape: 14 of 98 here, and one Haiku 5.5 run printed
>   "FINDINGS: NONE" over four findings. Recall counted from its output reads
>   low. Suggested fix: count unparsed numbered rows and print the count (keeps
>   exit 0, fits Q-022's reason for skipping them). Not on the roadmap yet.
> - The replay driver (runs/fix-drift-replay-2026-12-15/run.sh.txt) hard-codes
>   paths; fix it in a re-run unit if [3] is picked.
>
> Other changes: the code-review skill's model-tier tables now say which models
> and dates they were measured on (skills/code-review/SKILL.md), and the
> cross-model-review.py usage example names Opus 5.5 instead of Opus 4.5.
>
> Review: three review passes, the cap of three iterations
> (workflows/review-fix-loop.md). Rubric:
> docs/reviews/code-review-rubric-2026-12-15-research-fix-drift-replay.md,
> 0 red, 21 amber rows, all fixed; exit condition 2 (ship with documented known
> issues): pass 3's six amber rows were wording in this doc and the review
> records, fixed after pass 3 and read only by the fix-drift check (no
> findings). Security critic: no findings. Tests: 149 of 149 on the 11 suites,
> hermeticity lint clean (140 files). Main merged in at e09abf44 (docs only).
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu

### Q-471 · merge-2026-12-15-lite-review-unparsed-rows-09a9d3c26f93
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the lite-review parser fix at 09a9d3c2? `scripts/lite-review.py` (the one-call fix-drift check a review-fix loop runs after each batch of fixes) would report the finding rows it could not parse instead of dropping them, and its headless `claude` call would pass `--strict-mcp-config`. It also edits the repo's own `CLAUDE.md`, one clause.

**If you say no:** nothing merges. The check keeps dropping findings whose rows are worded slightly differently (14 of 98 in the fix-drift replay) and can still print "FINDINGS: NONE" over real findings; its headless call keeps your account's MCP connectors in reach.

What changed (the loop's report):
- **Dropped rows are counted.** The script prints `lite-review [MODE]: N numbered row(s) not parsed` with those rows after the findings, never prints "FINDINGS: NONE" over them, and adds the count to its findings.json. On the replay's 30 recorded replies it now accounts for all 98 rows (84 parsed, 14 counted), and the two replies that printed NONE over findings no longer do. The exit code and the pattern that accepts a row are unchanged (your Q-022 answer: a clean lite check only means "go on to the full review"). Some row shapes (`1)`, bold numbers, bullets, table rows) are still neither parsed nor counted, as before; the script's header says so.
- **New flag:** `--strict-mcp-config` on the headless call, which should stop it loading your account's MCP connectors. The model pin is untouched (that waits on Q-470).
- **Tests:** the `claude` stub in `test/lite-review-fix-drift-prompt.bats` now requires all 11 arguments, the new flag among them, and new cases cover dropped rows and the NONE-over-rows case.
- **Docs:** the script's header, `workflows/review-fix-loop.md`, a new failure-pattern entry FP-211 in `docs/failure-patterns.md`, and `CLAUDE.md` (below).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at 09a9d3c2 next iteration, then files one host command for you to confirm the flag works | One paste later | If the flag does not do what `CLAUDE.md` now says, that line is wrong until the host check shows it |
| **[2] drop** | The brief closes and nothing merges | None | Dropped findings stay invisible |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4), for example to keep `CLAUDE.md` as it is until the host check | Another merge entry | That pass may change more than you asked |

- **Paths self-merge would have refused:** `CLAUDE.md` is an instruction file every session here loads. The edit only deletes "(`scripts/lite-review.py` does not pass it yet)" from the line on headless calls, so that line now says `--strict-mcp-config` removes account connectors with no caveat. Nothing in the sandbox can confirm that: the loop had no live `claude`, so the claim rests on Claude Code's documentation, not a run. `workflows/review-fix-loop.md` is under this repo's `Self-merge never: workflows/` glob, and `docs/failure-patterns.md` is on the self-merge floor too. This brief is review anyway.
- **Owed after a merge:** one host run that shows the flag loads no MCP server (the loop's suggestion: a `claude -p --output-format stream-json --verbose --tools "" --strict-mcp-config` call, then read `mcp_servers` in its `system/init` event), filed as one `you: terminal` entry. Decision-log row 37 (the headless-call flag rule) does not list the flag; that log is yours, so the cycle will not edit it.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-15-fix-lite-review-unparsed-rows.md` has 1 red and 7 amber rows, none open. Fact-check runs per pass in that rubric: 1, 1, 3 (the loop's own count, not checked). The red, R1, was a bug in the first version (a valid row under a bold header above the findings block), fixed in 98e34605. The final pass's wording fixes were not re-reviewed by another pass.
- **Tests:** the loop reports the six suites its research doc names passing 103 of 103, the hermeticity lint clean, and no confinement mechanism available, so the tests ran unconfined.
- **Read:** the research doc `docs/working/research-2026-12-15-lite-review-unparsed-rows.md` on branch `fix/lite-review-unparsed-rows` ("For the dev cycle" lists follow-ups), and `git diff main...09a9d3c26f93c12faa364fd34746bf4be8fa3fd3 -- scripts CLAUDE.md workflows`.
- **Blocks:** roadmap In flight "Agent: make lite-review.py count the rows it cannot parse".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer.
- **If the answer differs:** [2] closes the brief; [3] re-dispatches it with your note.

TIP 09a9d3c26f93c12faa364fd34746bf4be8fa3fd3. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md 09a9d3c26f93c12faa364fd34746bf4be8fa3fd3 84a973b9dc2f0fa0b2d304f74efde7ab31661ebe
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md M CLAUDE.md
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md M docs/failure-patterns.md
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md A docs/reviews/api-consistency-review-2026-12-15-lite-review-unparsed-rows.md
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md A docs/reviews/code-fact-check-report-lite-review-unparsed-rows-final.md
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md A docs/reviews/code-fact-check-report-lite-review-unparsed-rows-pass1.md
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md A docs/reviews/code-fact-check-report-lite-review-unparsed-rows-pass2.md
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md A docs/reviews/code-fact-check-report-r1-lite-review-unparsed-rows-final.md
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md A docs/reviews/code-fact-check-report-r2-lite-review-unparsed-rows-final.md
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md A docs/reviews/code-fact-check-report-r3-lite-review-unparsed-rows-final.md
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md A docs/reviews/code-fact-check-report-submitted-claims-lite-review-unparsed-rows.md
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md A docs/reviews/code-review-rubric-2026-12-15-fix-lite-review-unparsed-rows.md
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md A docs/reviews/performance-review-2026-12-15-lite-review-unparsed-rows.md
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md A docs/reviews/security-review-2026-12-15-lite-review-unparsed-rows.md
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md M docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md A docs/working/research-2026-12-15-lite-review-unparsed-rows.md
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md M scripts/lite-review.py
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md M test/lite-review-fix-drift-prompt.bats
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md M test/lite-review-grammar.bats
> path docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md M workflows/review-fix-loop.md
> rubric docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md: clean docs/reviews/code-review-rubric-2026-12-15-fix-lite-review-unparsed-rows.md: 1 red and 7 amber rows, none open
> rubric docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-15-fix-lite-review-unparsed-rows.md: 1, 1, 3 (the loop's own count, not checked)

The marker body (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-lite-review-unparsed-rows.md 09a9d3c26f93c12faa364fd34746bf4be8fa3fd3
> scripts/lite-review.py now counts the numbered rows it cannot parse and
> prints them after the findings ("lite-review [MODE]: N numbered row(s)
> not parsed"), and never prints FINDINGS: NONE over them. The exit code
> stays 0 (owner decision Q-022: a clean lite check only means "go on to
> the full review"). The headless call now passes --strict-mcp-config.
> DEFAULT_MODEL is unchanged (Q-470, the open question on the model pin).
> Review loop: three /code-review passes, closed at 03d8598e with every
> row fixed or closed (rubric docs/reviews/code-review-rubric-2026-12-15-
> fix-lite-review-unparsed-rows.md).
>
> Not done here: one host run to confirm --strict-mcp-config loads no MCP
> server (stream-json system/init, mcp_servers empty); decision-log row 37
> (the headless-call flag rule) does not list the flag yet. Both are in the
> research doc's "For the dev cycle".
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu
