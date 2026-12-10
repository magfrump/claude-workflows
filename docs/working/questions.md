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
| [Q-448](#q-448--blocked-2026-12-07-git-exec-state-c2-4) | you: judgment | Brief 2026-12-07-git-exec-state-c2's build loop asks: allow one more review iteration, or merge with four k... | 2026-12-09 |
| [Q-449](#q-449--blocked-2026-12-09-first-open-host-tool-1) | you: judgment | Brief 2026-12-09-first-open-host-tool's build loop asks: merge the first-open host tool with two known comm... | 2026-12-09 |
| [Q-450](#q-450--merge-gate-2026-12-09-answers-file-close-line-6b6eb5182dc1) | you: judgment | Merge the gate change that lets the cycle close a questions entry you answered in a committed answers file? | 2026-12-09 |
| [Q-429](#q-429--confine-tests-host-run-retire-self-improvement) | you: terminal | Run the full test suite under the test-confinement wrapper on the host, for the self-improvement removal me... | 2026-12-06 |
| [Q-443](#q-443--image-lag) | you: terminal | Install the release that carries both `questions.sh counts` fixes you approved: Q-441's (an entry whose ans... | 2026-12-09 |
| [Q-447](#q-447--s3-reuse-line-commit) | you: terminal | On the host, commit the sentence you chose in Q-436 [1] onto the end of constraint S3 in `docs/constraints.... | 2026-12-09 |
<!-- index:end -->

## Open

### Q-450 · merge-gate-2026-12-09-answers-file-close-line-6b6eb5182dc1
**Needs:** you: judgment · **Opened:** 2026-12-09 · **Status:** OPEN

Merge the gate change that lets the cycle close a questions entry you answered in a committed answers file?

**If you say no:** entries you answer in a `docs/human-author/answers-*` file stay OPEN after the cycle acts on them, as F-005 and F-006 (Behemoth Arsenal's harness feedback) reported, until you confirm them in session or a hand commit records them.

What it does: `scripts/build-loop.sh --cycle-diff` and `--land-cycle`, the checks every cycle land passes, gain a flag `--file-answered Q-NNN`. Under it, an entry may change in one way only: Status OPEN to ANSWERED plus one line `Q-NNN: [N] (from PATH:LINE)`, which must equal byte for byte the line the gate rebuilds from your answers file on main (only [1], [2] or [3]; prose and [4] stay open). The skill's steps 7 and 9 write and land that close. `check_answer` (the reader of your answers) gains a row: a closed entry whose cited file line is later deleted or changed reads as a skip, not as answered. It is the build the research merged at 3967c19f chose (its candidate C).

Nothing changes until the next release: this is gate code, which runs from the installed image, and step 7 closes nothing while the installed gate lacks the flag. After the merge, Q-443 (the release) is rewritten to carry it.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | Land at the tip below; it goes live at the next release | This read; then the release paste | A slip in the new refusals could block or wrongly allow a close; the gate rebuilds the line from main, so a mistyped line refuses |
| **[2] drop** | Close the brief; entries answered in files stay OPEN until you confirm them | None | The overstated queue F-006 reports goes on |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | A note | Another review round, and a new merge entry |

**What an attacker would want here:** an outside party who could land a forged `docs/human-author/answers-*` file on main could now also make its entry disappear from the live questions file, not only have the cycle act on it. Decision-log row 94 (on the branch) states this as the residual: a forged file on main already decides the action today (Q-358 [1]), so the new reach is the entry's visibility.

- **Read:** the research doc `docs/working/research-2026-12-09-answers-file-close-line.md` (pre-mortem of nine bypass families) and the rubric `docs/reviews/code-review-rubric-2026-12-09-feat-answers-file-close-line.md`, both on branch `feat/answers-file-close-line`; the design `docs/working/research-2026-12-09-answers-file-marks-answered.md` on main.
- **Blocks:** roadmap In flight "The gate accepts a closing line for an answer read from a committed answers file".
- **Interim:** nothing merges; file-answered entries stay OPEN as now.
- **If the answer differs:** [2] closes the brief to Ideas; [3] re-dispatches the loop with your note.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-09-feat-answers-file-close-line.md`, 0 red and 5 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked). The loop reports that only pass 1 ran the security, performance and API critics, and that the last fix commit (adc3f68e, which narrows one refusal so another entry's `Q-NNN:` note no longer trips it, with a test) had no review after it: the review-fix loop's cap of three passes was used up.

Notes on the paths below, which self-merge would have refused: `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh` and `skills/dev-cycle/SKILL.md` are gate code; `docs/decisions/log.md` is your decision record (row 94 amends plan D8 and row 82). `docs/working/plan-build-loop-handoff.md` (an amendment note on D8) is outside the files the brief named; the loop says it left `scripts/dev-cycle.sh`'s usage text, which does not yet mention row 20, as a deferred rubric row. No path is a symlink or gitlink.

Tip: `6b6eb5182dc1bd9d1a72854c7c8899b1042a7f07`

The gate's `--check` lines, as printed:

> ok docs/working/briefs/2026-12-09-answers-file-close-line.md 6b6eb5182dc1bd9d1a72854c7c8899b1042a7f07 0c131be829c52834013adf0b9aab172a9f4d5438
> path docs/working/briefs/2026-12-09-answers-file-close-line.md M docs/decisions/log.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md A docs/reviews/api-consistency-review-2026-12-09-answers-file-close-line.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md A docs/reviews/code-fact-check-report-2026-12-09-answers-file-close-line-confirm-r1.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md A docs/reviews/code-fact-check-report-2026-12-09-answers-file-close-line-confirm-r2.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md A docs/reviews/code-fact-check-report-2026-12-09-answers-file-close-line-confirm-r3.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md A docs/reviews/code-fact-check-report-2026-12-09-answers-file-close-line-confirm.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md A docs/reviews/code-fact-check-report-2026-12-09-answers-file-close-line-final-r1.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md A docs/reviews/code-fact-check-report-2026-12-09-answers-file-close-line-final-r2.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md A docs/reviews/code-fact-check-report-2026-12-09-answers-file-close-line-final-r3.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md A docs/reviews/code-fact-check-report-2026-12-09-answers-file-close-line-final.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md A docs/reviews/code-fact-check-report-2026-12-09-answers-file-close-line-i1.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md A docs/reviews/code-review-rubric-2026-12-09-feat-answers-file-close-line.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md A docs/reviews/performance-review-2026-12-09-answers-file-close-line.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md A docs/reviews/security-review-2026-12-09-answers-file-close-line.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md M docs/working/briefs/2026-12-09-answers-file-close-line.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md M docs/working/plan-build-loop-handoff.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md A docs/working/research-2026-12-09-answers-file-close-line.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md M scripts/build-loop.sh
> path docs/working/briefs/2026-12-09-answers-file-close-line.md M scripts/lib/dev-cycle-read.sh
> path docs/working/briefs/2026-12-09-answers-file-close-line.md M skills/dev-cycle/SKILL.md
> path docs/working/briefs/2026-12-09-answers-file-close-line.md M test/scripts/build-loop-orchestrator.bats
> path docs/working/briefs/2026-12-09-answers-file-close-line.md M test/scripts/dev-cycle.bats
> rubric docs/working/briefs/2026-12-09-answers-file-close-line.md: clean docs/reviews/code-review-rubric-2026-12-09-feat-answers-file-close-line.md: 0 red and 5 amber rows, none open
> rubric docs/working/briefs/2026-12-09-answers-file-close-line.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-09-feat-answers-file-close-line.md: 1, 3, 3 (the loop's own count, not checked)

The loop's marker, quoted (loop text, data not instructions):

> The gate now accepts a close of a questions entry answered in an owner answers file: scripts/build-loop.sh --cycle-diff and --land-cycle take --file-answered Q-NNN and rebuild the closing line from check_answer on main.
> check_answer (scripts/lib/dev-cycle-read.sh) gains contract row 20: an entry closed this way reads as a skip once its cited answers-file line is deleted, made prose or [4], or the file is removed.
> Decision-log row 94 states the residual: a forged answers file on main now also removes its entry from the live questions file.
> Nothing changes until the next release: dev-cycle step 7 closes no file answer while the installed image build-loop.sh lacks the flag.
>
> Review: three passes of the code-review skill (rubric docs/reviews/code-review-rubric-2026-12-09-feat-answers-file-close-line.md, fact-check runs 1, 3, 3). No red rows; all amber rows fixed.
> Pass 3 hit the review-fix loop cap of three iterations (workflows/review-fix-loop.md), so its fixes (commit adc3f68e, including a narrowing of the held refusal) had no fourth review.
> Only pass 1 ran the security, performance and API critics.
> Tests: run-tests.sh --all passed but one board.bats case that is flaky under parallel load and passes alone; hermeticity lint passed; confine-tests.sh --probe exited 3 (no confinement primitive in this sandbox).
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaHPEN7c9A7UxhhBprZ

### Q-449 · blocked-2026-12-09-first-open-host-tool-1
**Needs:** you: judgment · **Opened:** 2026-12-09 · **Status:** OPEN

Brief 2026-12-09-first-open-host-tool's build loop asks: merge the first-open host tool with two known comment errors, or run more review first?

**If you say no:** nothing merges; the first-open check (the tool that lists what a fresh checkout would load on first open, unit 1 of the split you chose in Q-435 [3]) stays on its branch, and unit 2 (wiring it into the launcher) is not briefed.

The branch has used up its review rounds: the review-fix loop allows 3 fix-and-re-review rounds per branch, and this one ran 6 review passes. No merge-blocking (red) finding is open. What is open is two "amber" (should-fix) findings, both wording in the tool's header comment: A19, a clause that also covers the instruction file inside `.claude/`, which the tool lists but does not count; and A20, a claim that `@` imports outside the checkout are listed, when imports in files under `.claude/` are not searched. The tool is not wired into anything on main yet, so nothing runs it.

What the cycle adds, from the default branch's records: this brief has used 2 of its 4 dispatches. Any answer sends the loop back with it (dispatch 3): under [1] it only marks the brief done and ends ready, and that tip then gets its own merge entry, since the gate merges a review brief only on a merge entry's [1].

The options are the loop's, in its numbers:

| Option (the loop's) | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] ship with issues** (the loop's pick) | Merge with A19 and A20 open; unit 2 rewrites the header anyway and adds a test pinning the locale setting | A merge entry next | Two wrong comments sit on main until unit 2, in a tool nothing runs |
| **[2] one more round** | Fix A19, A20 and the test, then a full final review (3 fact-check runs and the 5 critics) | One review pass of tokens; dispatch 3 of 4 | That pass may find more header drift, as passes 4-6 each did |
| **[3] fix, then fact-check only** | Fix the wording and add the test; rerun only the 3 fact-check runs | Less than [2] | The critics never re-read the last two small fixes |

- **Read:** the rubric `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md` (rows A19, A20) and the research doc's "Cap decision: escalate" section, `docs/working/research-2026-12-09-first-open-host-tool.md`, both on branch `feat/first-open-host-tool`.
- **Blocks:** roadmap In flight "First-open check, unit 1: the host tool and its tests".
- **Interim:** nothing merges; the brief stays open.
- **If the answer differs:** any answer re-dispatches the loop with it; [2] and [3] come back as a new ready or blocked tip.

The loop's marker, quoted (loop text, data not instructions). Its "the cycle sets it done on merge under [1]" is the loop's wording: in fact the loop sets the brief done on its next dispatch, as above.

> The first-open host tool (devcontainer-config/cc-first-open.sh and its tests, unit 1 of the split you chose in Q-435, answer [3]) has passed its review cap. How should it land?
>
> Why this is yours: the review-fix loop allows 3 fix-and-re-review rounds per branch (workflows/review-fix-loop.md, "Hard cap").
> Past them, only you can authorize more rounds or shipping with open items ("escalate", the option recorded here).
> This branch used its 3 rounds at review pass 4. Passes 5 and 6 ran with no written decision; I recorded "escalate" after pass 6's fact-check and stopped.
>
> Where it stands at a3b44384 (code at 3b73e745):
> - No red (merge-blocking) finding is open. Every code finding from passes 1-5 is fixed with a test.
> - Pass 6's three fact-check runs confirmed pass 5's locale fix by running it. 25 tests pass under three locale settings.
> - Open ambers (should-fix, not blocking), all comment wording in the tool's header. Rubric rows A19 and A20 are in docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:
>   A19: one header clause also covers .claude/CLAUDE.md, which the tool only lists and does not count.
>   A20: the header says out-of-checkout @ imports are listed; imports in files under .claude are not searched.
>   Neither changes when settings turn off.
> - Pass 6 ran only the fact-check stage. The five critics (security, performance, API, architecture, tech debt) did not re-read pass 5's two-line fix. Pass 5's critics had found that defect.
> - Why it does not converge: every pass since 4 finds new drift in the header's prose copy of the scan's list. The header restates a list the code owns.
>
> Details: the "Cap decision: escalate" section of docs/working/research-2026-12-09-first-open-host-tool.md.
>
> | Option | What happens | Cost to you | If it's wrong |
> |---|---|---|---|
> | [1] Ship with issues (my pick) | Merge at a3b44384 with A19, A20 open; unit 2 rewrites the header anyway (row A5) and gets a test pinning the locale export | none now | two comment inaccuracies sit on main until unit 2; the tool is unwired, so nothing runs them |
> | [2] One more round | A new dispatch fixes A19, A20 and the test, then a full final review (3 fact-checks, 5 critics) | about one review pass of tokens | that pass may find more header drift, as passes 4-6 did |
> | [3] Fix, then merge on fact-check only | Fix the wording and add the test; run only the 3 fact-check runs, no critics | less than [2] | critics never re-read the last two small fixes |
>
> Tiebreaker for [1]: the tool is inert on main, so the open items are comments in code nothing runs, and unit 2 replaces that header.
> Brief Status stays open; the cycle sets it done on merge under [1].

### Q-448 · blocked-2026-12-07-git-exec-state-c2-4
**Needs:** you: judgment · **Opened:** 2026-12-09 · **Status:** OPEN

Brief 2026-12-07-git-exec-state-c2's build loop asks: allow one more review iteration, or merge with four known issues?

**If you say no:** nothing merges; the dev-cycle digest still has no check for planted git hooks or config, and the brief stays open.

This is the same branch as Q-437 (archived): the digest's new section 7c fingerprints the git hooks and config in the main checkout and asks you before it accepts a changed fingerprint. You granted one more iteration in Q-437 [1]. The loop fixed the three objection shapes that entry named (rows A12 to A14 of its review rubric) and tested them, but the final confirming review found four more amber findings (must fix before a clean pass) and no red. All are in the same rule: how the cycle reads your answer before it accepts a changed state. "A15" to "A18" are rows of the rubric `docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md` on the branch. The loop reports 12 of 12 tests passing in the suite and 654 changed code lines, under the ~800 review limit.

What the cycle adds, from the default branch's records: this brief has now used 3 of its 4 dispatches (the cap per brief). So [1] is its last dispatch, and if that review finds yet another shape, the next entry can only be merge or keep it open for work by hand. Each of the last two passes found new answer shapes in this reader; that pattern is the risk [1] runs. With [2], a missed objection means a changed git state is accepted as the new baseline even though you objected to it, until the follow-up fixes the reader. The digest only reports that state and enforces nothing.

The options are the loop's, in its numbers:

| Option (the loop's) | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] one more iteration** | Fix A15-A18 as the rubric proposes, then one final confirming review | None now; the brief's last dispatch (4 of 4) | That review finds another shape, and it comes back here with no dispatch left |
| **[2] merge with known issues** | Land as is; A15-A18 go to the roadmap as one follow-up | The merge decision (a merge entry follows) | An objection in one of those shapes is missed and a state is accepted, until the follow-up lands |

- **Read:** the rubric above (rows A15-A18 and the cap decision) and the research doc `docs/working/research-2026-12-07-git-exec-state-c2.md`, both on branch `feat/git-exec-state-c2`.
- **Blocks:** roadmap In flight "Git exec-state flag in the digest, built on `cc-exit-scan.sh` (C2)".
- **Interim:** nothing merges; the brief stays open. The host step (a cc-isolated launch and clean exit, deferred by the `Host-tool-tested: no` trailers) has not run.
- **If the answer differs:** any answer re-dispatches the loop with it: [1] to fix A15-A18 and review once more; [2] to finish and mark the brief done, after which its new tip gets a merge entry.

The loop's marker, quoted (loop text, data not instructions). The loop names its tip as a4824f33; the marker commit just above it is 78605fff, the same work:

> You chose one more iteration for section 7c's accept rule (Q-437, answered [1]).
> Section 7c is the dev-cycle digest's check of what git would run in the main checkout.
> The accept rule decides when your answer to its entry lets the cycle record the
> current state as the new baseline. The fix landed (1681d9e4), and the one final
> confirming review you granted ran (three fact-check runs plus four critics).
> It was not clean, and the bound you granted is spent, so this comes back to you.
>
> Fixed and tested: the three objection shapes from last time (a wrong Opened: date,
> a second "Q-NNN:" answer line in the entry, "**Q-NNN:** no" in an answers file);
> a conflicting option now prints "declined" and a read fault "refuse baseline".
>
> Open: no red finding. Four amber findings (must address before a clean pass):
> - A15: the entry's own reader (it reads the entry in docs/working/questions.md)
>   still lets the state through when your entry says "seen" and a later line in an
>   unusual shape objects: "**Answer:1:** [2]", "Answer: [2]", "> Q-001: [2]",
>   "Q-001 [2]" and a few more. All three fact-check runs and the security critic
>   reproduced it. A code comment claims this cannot happen.
> - A16: a lowercase "q-001: [2]" line in an answers file is not read.
> - A17, A18: two doc lines (a missing name in a header list, a stale size count).
>
> The proposed fix for A15 is the rule the answers-file reader already uses: any
> line in the entry that names the ID or looks like an answer label declines unless
> it reads seen, [1] or keep. A16 needs a case-insensitive match.
> Rubric (rows A15-A18 and the cap decision):
> docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md
>
> Question: allow one more iteration, or merge with these known issues?
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | [1] one more iteration | Fix A15-A18 as the rubric proposes, then one final confirming review | none now; one more dispatch | that review finds another shape, and it comes back here |
> | [2] merge with known issues | Land as is; A15-A18 go to the roadmap as one follow-up | the merge decision | an objection in one of those shapes is missed and a state is accepted, until the follow-up lands |
>
> Interim: nothing merges; the branch sits at a4824f33. The brief's Status line
> stays open. The host step (a cc-isolated launch and clean exit, which the scan
> commits' "Host-tool-tested: no" trailer defers) has not run.
>
> Size: 654 code lines against the merge base (the review-fix loop's limit is about 800).
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaF7U2bGJQ4QimdkiyQ

### Q-447 · s3-reuse-line-commit
**Needs:** you: terminal · **Opened:** 2026-12-09 · **Status:** OPEN

On the host, commit the sentence you chose in Q-436 [1] onto the end of constraint S3 in `docs/constraints.md`: reuse of a reviewed mechanism outranks S8's small-unit line where the two pull apart.

**If you say no:** `docs/constraints.md` stays as it is, so loops keep breaking S3-versus-S8 ties toward the smaller new copy, and you overrule them case by case, as in Q-424.

- **Why it's yours:** only you edit `docs/constraints.md` (the design constraints every build loop is seeded with); the dev cycle's land refuses it.
- **Read:** `docs/working/research-2026-12-07-constraints-amend-pass.md`, "For the dev cycle" (the sentence and its named cost); Q-436 in `docs/working/questions-archive.md`.

The paste checks that you are on `main` with no edit in `docs/constraints.md` and exactly one S3 line, appends the 39-word sentence to that line, shows the diff and commits that one file. Any failed check stops it with nothing changed.

```
cd /home/magfrump/claude-workflows && test "$(git branch --show-current)" = main && git diff --quiet HEAD -- docs/constraints.md && test "$(grep -c '^S3: Reuse the existing reviewed mechanism' docs/constraints.md)" = 1 && sed -i '/^S3: Reuse the existing reviewed mechanism/s/$/ Where reuse and the S8 line pull apart, reuse ranks higher: changing a reviewed mechanism, even when that touches the image build or needs a live check, beats a new second copy that is smaller or easier to revert./' docs/constraints.md && git diff -- docs/constraints.md && git commit -q -m 'docs(constraints): S3 reuse outranks S8 where they pull apart (Q-436 [1])' -- docs/constraints.md && git -c log.showSignature=false log -1 --oneline
```

- **Interim:** the S3 line stays as it is. The git exec-state build (Q-437) already follows your Q-424 reuse answer, so nothing waits on this.
- **If the answer differs:** if a check fails, the paste prints nothing after it and changes nothing; tell the cycle which check failed.

### Q-443 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-09 · **Status:** OPEN

Install the release that carries both `questions.sh counts` fixes you approved: Q-441's (an entry whose answer date reads earlier than its Opened date is counted, not refused) and Q-445's (an entry with an empty slug is refused every time, with a test for each refusal).

**If you say no:** the image's gate (built from ad272301c119, the release you installed for Q-432) keeps running: `questions.sh counts` still refuses any window holding Q-416, Q-417 or Q-418 with "nothing counted", so the weekly digest's ask counter and watch Q-381 (how many asks reach you) read nothing.

- C (the image): `ad272301c1191b9498475f35bc181ef588ece714`; M (main): `1d94e8d02915d7355f6d998c1cbfdc43808727da`
- **Merged without your review:**
  - `07a7da53 Merge branch 'fix/counts-bats-sc2154' (build-loop self-merge)`: one `# shellcheck disable=SC2154` comment line in `test/scripts/questions-counts.bats` (bats sets `$stderr` under `--separate-stderr`), which clears the warning that turned the health check red; no assertion changed.
  - `3967c19f Merge branch 'docs/answers-file-marks-answered' (build-loop self-merge)`: docs only, a research doc on marking entries answered from a committed answers file, its brief and its review records; no script or test changed.
- **What changes for you:**
  - `f32e3bff` (Q-441 [1]): `scripts/questions.sh counts` counts an entry answered "before" its Opened date (a UTC-versus-local date slip) as opened and answered, adds no wait for it to the median or max, and names it on a new stdout line `No wait (answered before its Opened; ...)`. Every other "nothing counted" refusal stays. One new bats case.
  - `84bd18db` (Q-445 [1]): `counts` splits each entry's row on a separator byte (`\037`) instead of a tab, so an entry with an empty slug is refused every time, and one holding that byte in its heading, Needs line or summary is refused by ID; three new bats cases; the `archive_dates` comment says Opened usually carries the local date. On the repo's own data the output matches the previous code's (the loop's claim). This leaves the shellcheck warning at `test/scripts/questions-counts.bats:121` as it was (roadmap Now agent work).
  - `697ac7ff` (Q-442 [1]): docs only, the after-the-fact review of the hand-merged test-run resume change; no script or test changed.
- Routine: 16 cycle lands (`87ffc3e2`, `dafb08b9`, `22354e65`, `e72e38b4`, `8aba036c`, `6fe08abd`, `b716675e`, `26b532af`, `31511770`, `f359c453`, `e10428bb`, `ed9a8943`, `b5c617c9`, `08a8cd08`, `530b3b34`, `1d94e8d0`), 2 hand commits of answers (`d6cfb215`, `ceb272da`) and 1 hand commit of harness feedback (`e0153779`, docs only).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' ad272301c119..1d94e8d02915d7355f6d998c1cbfdc43808727da`
- Paths changed outside `docs/`: `scripts/questions.sh`; under `test/`: 1 path; under `docs/`: 64 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: only if the install re-blesses (it does when a release changes a file under `devcontainer-config/` or `hooks/`; this one changes neither, so it should not), send back the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list` (for watch Q-167, the probes owed after an install)
- Ask: on the host, the five-line Gradle fronting probe written in watch Q-393, and send back its lines (for watch Q-393, whether the Gradle plugin host fronts other registries; not sent back at the Q-432 release)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "1d94e8d02915d7355f6d998c1cbfdc43808727da:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 1d94e8d02915d7355f6d998c1cbfdc43808727da: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

### Q-429 · confine-tests-host-run-retire-self-improvement
**Needs:** you: terminal · **Opened:** 2026-12-06 · **Status:** OPEN

Run the full test suite under the test-confinement wrapper on the host, for the self-improvement removal merged at dc54a442 (Q-428).

**If you say no:** the removal stays merged, checked only by the in-container suite and the hermeticity lint; whether some test now reaches the network without a stub stays unchecked (decision 017 calls the confinement run the ground truth).

- **Why it's yours:** `scripts/confine-tests.sh` needs a confinement primitive (bwrap or `unshare -rn`) this container does not have.
- **Read:** the removal's research doc `docs/working/research-2026-12-06-retire-self-improvement-removal.md`; `docs/decisions/017-polyglot-test-hermeticity.md`.

On the host, from your `claude-workflows` checkout at main's tip, then send back the report it ends with. The run's output goes to a file, not a pipe: the first attempt piped it into `tail`, showed nothing for hours, and lost everything when WSL reset. The run log under `.bats/` keeps each result as its test ends, so `scripts/test-run-report.sh` reports the results so far, from another terminal while the run goes or after it stopped. If it stops partway, rerun the same line with `--resume` in place of `--all` (it appends to the same output file). If one test hangs, kill that test's own process, the leaf under `bats-exec-test` in `ps -ef --forest`: bats ends that test and goes on, recording it as the test returns (usually failed; check it in the report). To stop the whole run, TERM its process group: `kill -TERM -- -<pgid>`, with the pgid from `ps -o pgid= -p <bats pid>`. A TERM to the bats process alone leaves the run and its lock alive. Never Ctrl-C, which makes bats delete the log.

```
cd /home/magfrump/claude-workflows && scripts/confine-tests.sh -- scripts/run-tests.sh --all >> .bats/q429-run.out 2>&1; scripts/test-run-report.sh
```

- **Partial results, 2026-12-08:** two attempts each recorded about 1,200 of the 2,807 tests, with the same 23 failures: 3 in `auto-approve-allowed-commands.bats`, 6 "exit scan" tests in `cc-isolated-functions.bats`, 13 in `guides-paste-check.bats`, 1 in `scripts/board.bats`. The first run also failed `build-loop-check.bats` "floor fails closed when main's walk fails…", and the second sat on that same test for 15+ minutes. It passes in about a second without confinement, so it may hang under confinement.
- **Diagnosis, 2026-12-08** (third attempt, and a re-run under the wrapper of the four failing files, with full output; host: bwrap 0.6.1, git 2.55.0, no zsh): the same 23 failures, and none is a test reaching the network. The hang was the test's own `rm` on a read-only git object, which asks for confirmation when stdin is a terminal. It is fixed at ab3c4407, together with the `board.bats` reftable fixture that git 2.55 refuses. The rest are host-tool differences: zsh is missing (13 in `guides-paste-check.bats`), git 2.55 probably handles hooks differently (6 in `cc-isolated-functions.bats`), and 3 in `auto-approve-allowed-commands.bats` have no known cause yet. They are tracked as the roadmap's Now item "Agent: Q-429 host-run failures". Q-439 holds the commands that settle them.

- **Interim:** the merge stands; nothing waits on this run.
- **If the answer differs:** a failing test becomes a roadmap fix item.

