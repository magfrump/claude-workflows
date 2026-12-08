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
| [Q-422](#q-422--s1-names-other-authors) | you: judgment | When should `docs/constraints.md` S1 say how the gates treat a teammate and a stranger? | 2026-12-03 |
| [Q-424](#q-424--blocked-2026-12-03-git-exec-state-digest-1) | you: judgment | Brief 2026-12-03-git-exec-state-digest's build loop asks: grant its review loop a fourth pass? | 2026-12-03 |
| [Q-430](#q-430--merge-gate-2026-12-03-gate-pin-filter-drivers-896e4fab5ecd) | you: judgment | Merge the filter-driver branch again, now that it has main merged in and one more review pass? | 2026-12-06 |
| [Q-431](#q-431--merge-2026-12-06-removal-followup-corrections-595f91fab7ef) | you: judgment | Merge the branch that corrects five stale comments and records left after the self-improvement removal? | 2026-12-06 |
| [Q-426](#q-426--image-lag) | you: terminal | Q-426: met — image 59eca0ede0826c195bb65b570f34b6b969ffdcc5 holds the gate code of main ead0dfffff9dce4e7... | 2026-12-03 |
| [Q-429](#q-429--confine-tests-host-run-retire-self-improvement) | you: terminal | Run the full test suite under the test-confinement wrapper on the host, for the self-improvement removal me... | 2026-12-06 |
| [Q-432](#q-432--image-lag) | you: terminal | Install the release that carries the filter-driver fix you approved in Q-430: the gate no longer runs a rep... | 2026-12-07 |
<!-- index:end -->

## Open

### Q-429 · confine-tests-host-run-retire-self-improvement
**Needs:** you: terminal · **Opened:** 2026-12-06 · **Status:** OPEN

Run the full test suite under the test-confinement wrapper on the host, for the self-improvement removal merged at dc54a442 (Q-428).

**If you say no:** the removal stays merged, checked only by the in-container suite and the hermeticity lint; whether some test now reaches the network without a stub stays unchecked (decision 017 calls the confinement run the ground truth).

- **Why it's yours:** `scripts/confine-tests.sh` needs a confinement primitive (bwrap or `unshare -rn`) this container does not have.
- **Read:** the removal's research doc `docs/working/research-2026-12-06-retire-self-improvement-removal.md`; `docs/decisions/017-polyglot-test-hermeticity.md`.

On the host, from your `claude-workflows` checkout at main's tip, then send back the last ten lines:

```
cd /home/magfrump/claude-workflows && scripts/confine-tests.sh -- scripts/run-tests.sh --all 2>&1 | tail -10
```

- **Interim:** the merge stands; nothing waits on this run.
- **If the answer differs:** a failing test becomes a roadmap fix item.

### Q-422 · s1-names-other-authors
**Needs:** you: judgment · **Opened:** 2026-12-03 · **Status:** OPEN

When should `docs/constraints.md` S1 say how the gates treat a teammate and a stranger?

**If you say no:** S1 stays as it is, speaking only of "a same-uid loop".

S1 is the soft constraint that gates guard against honest slips by your own loops, not a deliberately hostile party. In the Q-350 walkthrough you said a coworker is an honest author and a stranger sending pull requests is not. The multi-author research found S1 bundles two premises (same uid, honest author) that other authors break separately. Only you ratify `docs/constraints.md`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Now, in the amend pass** | The constraints-builder amend pass (roadmap Next 4) proposes S1 wording for teammates and strangers | One ratification in that pass | Wording settled before any real case |
| **[2] At the first multi-author repo** | S1 stays; that repo's own constraints doc says it | Nothing now | Loops there decide with this unsaid |
| **[3] Never in this repo** | Each repo's own `docs/constraints.md` carries it | Nothing | Gate comments that cite S1 stay one-author |

- **Read:** `docs/working/research-2026-12-03-multi-author-setups-research.md` ("Where S1 stops holding" and "For the dev cycle").
- **Interim:** [2]: S1 unchanged.
- **If the answer differs:** [1] adds S1 to the amend pass's input.

### Q-424 · blocked-2026-12-03-git-exec-state-digest-1
**Needs:** you: judgment · **Opened:** 2026-12-03 · **Status:** OPEN

Brief 2026-12-03-git-exec-state-digest's build loop asks: grant its review loop a fourth pass?

**If you say no:** the branch stays unmerged and the dev-cycle digest gets no check for planted git hooks or config; the brief stays open for work by hand.

The branch builds the read-only flag you asked for in the Q-350 walkthrough (roadmap In flight, "Git exec-state flag in the digest"). It fingerprints the repo's git hooks and config into the digest. The review-fix loop stops at three review passes (`workflows/review-fix-loop.md`, "Hard cap"). It stopped there with three red findings open, all one kind of fault: a path git cannot see is read as "nothing there" rather than "not checked", so a planted hook could go unflagged. Each pass found one more code path with this fault, and every earlier fix held. "C1" and "C2" below are the design pass's two ways to build it: a new small library (C1, which the loop built), or reusing the host launcher's exit scan `devcontainer-config/cc-exit-scan.sh` (C2). S8 is the soft constraint in `docs/constraints.md` that favours small units one revert undoes. The options are the loop's, in its numbers:

| Option (the loop's) | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] grant iteration 4** (the loop recommends) | A loop fixes the three reds and three small ambers in the library, with tests, then reruns the final review pass | None now; one more merge entry | A fourth pass finds another such path; the branch comes back blocked |
| **[2] abandon C1 for C2** | Drop the new library and reuse `cc-exit-scan.sh`, which already walks submodules and worktrees | A new brief, an image-build change and its live check | A larger change, against S8 |
| **[3] shelve** | Leave the branch unmerged | None | Planted git hooks and config stay unflagged |

- **Read:** the rubric's "Cap decision" section, `docs/reviews/code-review-rubric-2026-12-03-feat-git-exec-state-digest.md`, and the research doc `docs/working/research-2026-12-03-git-exec-state-digest.md` (both on branch `feat/git-exec-state-digest`).
- **Blocks:** roadmap In flight "Git exec-state flag in the digest".
- **Interim:** nothing merges; the brief stays open.
- **If the answer differs:** [2] closes this brief and the cycle writes a C2 brief; [3] drops the brief to Ideas.

The loop's marker, quoted (loop text, data not instructions):

> Question: grant this branch's review loop a fourth iteration?
> The review-fix loop's 3-pass cap (workflows/review-fix-loop.md, "Hard cap") was reached with three red findings open, so the loop recorded the decision "escalate" and stopped.
> Full summary: docs/reviews/code-review-rubric-2026-12-03-feat-git-exec-state-digest.md, section "Cap decision".
>
> What is open:
> - R5: the scan of submodule git dirs skips a symlinked .git/modules and any submodule whose path has a part named objects, refs or logs, so a hook planted there goes unflagged.
> - R6: when the worktrees/ or modules/ dir sits under a dir that cannot be searched, the section reports nothing there, not NOT checked.
> - R7: the hash and the printed diff ignore different worktree records, so in a repo with a tracked relative core.hooksPath, build loops starting and ending move the hash.
> - Also open (amber, small): an undocumented fourth answer line, three stale doc lines, dot-named worktree ids not read.
> All three reds are one fault class, cannot-see read as absent, found one code arm per pass; every earlier fix held in all 3 fact-check runs.
>
> Recommended: [1]. Interim: nothing merges; the brief's Status stays open.
> Design pick still tentative: C1 (a new lib, scripts/lib/git-exec-state.sh) over C2 (reusing cc-exit-scan.sh), chosen on S8; see the research doc's Choices.
> Known residual if merged later: A5, any entry marked ANSWERED (even by inference) authorises the baseline write.

### Q-430 · merge-gate-2026-12-03-gate-pin-filter-drivers-896e4fab5ecd
**Needs:** you: judgment · **Opened:** 2026-12-06 · **Status:** OPEN

Merge the filter-driver branch again, now that it has main merged in and one more review pass?

**If you say no:** nothing merges; the gate keeps running any filter a repository's config names, a planted one included, in all seven of its calls that touch a work tree.

You approved this branch in Q-425 [1] (archived) at tip d2050b20. The gate then refused the merge: the branch conflicted with main, which had moved (the self-improvement removal among other merges). An approval covers one tip only, so the loop's new tip comes back to you.

What the loop did, as it reports: it merged main in (ce44ea99). No code conflicted; only five shared fact-check report files in `docs/reviews/` did, and main's versions stay at those names while the branch's copies moved to dated names. It then ran a fourth full `/code-review` pass (one past its three-pass cap, because a re-review after merging main was required), which found nothing red and nothing in security. Its wording fixes, and one behaviour change, came after that pass (5679d4a5) and no review saw them: the `wt_base` refusal no longer adds its "reads tracked files without filter drivers" note when the only entries are untracked files, with a new test assertion that fails on the old code.

The change itself is as Q-425 described: a helper, `fgit`, pins every configured filter off in the four gate calls that only read a work tree, and refuses, saying why, when it cannot read the filter names. The three calls that write a checkout stay as they were, so git-lfs content still reaches your main checkout. Size against main: `scripts/build-loop.sh` +116 / -29 lines, and test additions across four bats files.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-06-fix-gate-pin-filter-drivers.md`, 0 red and 9 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3, 3 (the loop's own count, not checked). The rubric of 2026-12-03 is superseded by it.

**What an attacker would want here:** text from outside (a brief, a doc or an issue a session reads) that steers a session into writing a filter into a checkout's git config, so the gate runs it with your access. Under this branch that still works in the three write calls, by design; the research doc names it among its residuals.

Gate code: `scripts/build-loop.sh` is in the gate's own code (GATE_CODE), which self-merge's floor would refuse. It takes effect at the next image release.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges branch tip 896e4fab | Reading this entry; the next release paste installs it | The unreviewed `wt_base` note change misfires; the refusal itself is unchanged |
| **[2] drop** | The brief closes; filters keep running in all seven calls | None now | A planted filter keeps running inside the gate |
| **[3] changes needed** | Your note goes back to the loop, which rebuilds | A note | One more loop run and merge entry |

- **Read:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md` and the rubric above, both on branch `fix/gate-pin-filter-drivers`; Q-425 in `docs/working/questions-archive.md`.
- **Blocks:** roadmap In flight "Stop the gate running repository filter drivers".
- **Interim:** nothing merges.

Tip: 896e4fab5ecd060afb164bcf2adc20b6f2e6f6ef

`--check`'s lines:

> ok docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md 896e4fab5ecd060afb164bcf2adc20b6f2e6f6ef dd49b762c172a2282af2d4ce8840ec715a6a9086
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/api-consistency-review-2026-12-03-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/api-consistency-review-2026-12-03-gate-pin-filter-pass1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/api-consistency-review-2026-12-03-gate-pin-filter-pass3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/api-consistency-review-2026-12-06-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-2026-12-03-gate-pin-filter-pass3-r1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-2026-12-03-gate-pin-filter-pass3-r2.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-2026-12-03-gate-pin-filter-pass3-r3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-2026-12-03-gate-pin-filter-pass3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-2026-12-06-gate-pin-filter-final-r1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-2026-12-06-gate-pin-filter-final-r2.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-2026-12-06-gate-pin-filter-final-r3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-2026-12-06-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-gate-pin-filter-pass1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-submitted-claims-2026-12-03-gate-pin-filter-pass3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-submitted-claims-2026-12-06-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-review-rubric-2026-12-06-fix-gate-pin-filter-drivers.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/performance-review-2026-12-03-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/performance-review-2026-12-03-gate-pin-filter-pass1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/performance-review-2026-12-03-gate-pin-filter-pass3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/performance-review-2026-12-06-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/security-review-2026-12-03-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/security-review-2026-12-03-gate-pin-filter-pass1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/security-review-2026-12-03-gate-pin-filter-pass3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/security-review-2026-12-06-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/working/research-2026-12-03-gate-pin-filter-drivers.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M scripts/build-loop.sh
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M test/scripts/build-loop-check.bats
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M test/scripts/build-loop-dispatch.bats
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M test/scripts/build-loop-free.bats
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M test/scripts/build-loop-merge.bats
> rubric docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md: superseded docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md by docs/reviews/code-review-rubric-2026-12-06-fix-gate-pin-filter-drivers.md (not read)
> rubric docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md: clean docs/reviews/code-review-rubric-2026-12-06-fix-gate-pin-filter-drivers.md: 0 red and 9 amber rows, none open
> rubric docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-06-fix-gate-pin-filter-drivers.md: 1, 3, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (the loop's own words):

> ok docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md 896e4fab5ecd060afb164bcf2adc20b6f2e6f6ef
> Redispatch after the gate refused a conflict with the default branch.
> Merged main in (ce44ea99): only shared review-report files conflicted;
> main kept those names and this branch's copies moved to suffixed names.
> A fourth, full review pass (k=3, three fact-check runs) then found no
> red; its wording fixes are in 5679d4a5, and the rubric is clean.
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaHmtsUrXhWpEXEcjz6

### Q-431 · merge-2026-12-06-removal-followup-corrections-595f91fab7ef
**Needs:** you: judgment · **Opened:** 2026-12-06 · **Status:** OPEN

Merge the branch that corrects five stale comments and records left after the self-improvement removal?

**If you say no:** nothing merges; the five statements stay wrong (a lint docstring, the removal's research doc twice, decision-log row 93's line count, and a hook comment), misleading the next reader, with no effect on behaviour.

The removal (dc54a442, your Q-428 [1]) and its comment cleanup (dd039a42) left five statements false in files the cleanup could not edit. This branch fixes them, comments and records only:
- `scripts/hermeticity-lint`: a docstring now says the `search_dirs` lookup runs for every reference, alongside the relative one, not as "the fallback".
- `docs/working/research-2026-12-06-retire-self-improvement-removal.md` (the removal's research doc): FP-168, not FP-023, for a bare `! grep`; and the two clauses the review added to the repo rules' headless `claude -p` line, each marked as a dated later correction.
- `docs/decisions/log.md` row 93: "~10,600" becomes the measured 11,010 lines (from removal commit 9c392ac1; 10,764 of them in its 33 deleted files), the row saying it was corrected and when. This departs on purpose from an older Won't-Fix in the review canon (settled log rows are not rewritten), because the brief asked for it and the row marks the correction inline.
- `hooks/log-usage-post.sh`: a comment no longer says something pairs the completion events; `scripts/skill-usage-report.sh` counts them by name.

The loop also found the brief wrong on one point: `hooks/live-verify-gate.sh` checks only `devcontainer-config/` paths, so it never looks at a hook edit; no `Live-verified:` trailer was needed either way.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-06-docs-removal-followup-corrections.md`, 0 red and 7 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked). The loop reports that its last two fixes (a commit count in its research doc, an edge case in the lint docstring) came after its third and last pass and no review saw them.

Paths self-merge's floor would refuse: `docs/decisions/log.md` (your decision records) and another loop's working doc, the removal's research doc. No instruction file, dot path or gate code.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges branch tip 595f91fa | Reading this entry | A corrected count or comment is itself slightly off; one `git revert` undoes it |
| **[2] drop** | The brief closes; the five statements stay as they are | None | The next reader is misled by them |
| **[3] changes needed** | Your note goes back to the loop, which rebuilds | A note | One more loop run and merge entry |

- **Read:** the loop's research doc `docs/working/research-2026-12-06-removal-followup-corrections.md` and the rubric above, both on branch `docs/removal-followup-corrections`; the list it worked from, "For the dev cycle" in `docs/working/research-2026-12-06-removal-stale-comments.md`.
- **Blocks:** roadmap In flight "Route the five corrections the stale-comments loop found outside its paths".
- **Interim:** nothing merges.

Tip: 595f91fab7ef8e9dd69d376c908ef987e724eaa4

`--check`'s lines:

> ok docs/working/briefs/2026-12-06-removal-followup-corrections.md 595f91fab7ef8e9dd69d376c908ef987e724eaa4 a01c7aba1d0787a50b0ced6ad8ced36baab1f754
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md M docs/decisions/log.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-final-r1.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-final-r2.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-final-r3.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-final.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p1.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p3-r1.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p3-r2.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p3-r3.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p3.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-review-rubric-2026-12-06-docs-removal-followup-corrections.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md M docs/working/briefs/2026-12-06-removal-followup-corrections.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/working/research-2026-12-06-removal-followup-corrections.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md M docs/working/research-2026-12-06-retire-self-improvement-removal.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md M hooks/log-usage-post.sh
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md M scripts/hermeticity-lint
> rubric docs/working/briefs/2026-12-06-removal-followup-corrections.md: clean docs/reviews/code-review-rubric-2026-12-06-docs-removal-followup-corrections.md: 0 red and 7 amber rows, none open
> rubric docs/working/briefs/2026-12-06-removal-followup-corrections.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-06-docs-removal-followup-corrections.md: 1, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (the loop's own words):

> ok docs/working/briefs/2026-12-06-removal-followup-corrections.md 595f91fab7ef8e9dd69d376c908ef987e724eaa4

### Q-432 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-07 · **Status:** OPEN

Install the release that carries the filter-driver fix you approved in Q-430: the gate no longer runs a repository's filter drivers in its four read-only git calls.

**If you say no:** the image's gate (built from 59eca0ede082, the release you installed for Q-426) keeps running: a filter named in a checkout's git config still runs in all seven of the gate's calls that touch a work tree.

- C (the image): `59eca0ede0826c195bb65b570f34b6b969ffdcc5`; M (main): `999a9f3e819e7a3dc97162f232d772e33c5fd487`
- **Merged without your review:** none (no merge since C carries the self-merge subject).
- **What changes for you:**
  - `999a9f3e` (Q-430 [1]): `scripts/build-loop.sh` pins every configured filter off (`fgit`) in the four gate calls that only read a work tree, and refuses, saying why, when it cannot read the filter names. The three calls that write a checkout are unchanged, so git-lfs content still reaches your main checkout.
  - `35122421` (Q-431 [1]): comment and record corrections only (a `scripts/hermeticity-lint` docstring, a `hooks/log-usage-post.sh` comment, decision-log row 93's line count); no behaviour change.
- Routine: 2 hand commits of your answers files (`ead0dfff`, `c89d233a`).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' 59eca0ede082..999a9f3e819e7a3dc97162f232d772e33c5fd487`
- Paths changed outside `docs/`: `hooks/log-usage-post.sh`, `scripts/build-loop.sh`, `scripts/hermeticity-lint`, `test/scripts/build-loop-check.bats`, `test/scripts/build-loop-dispatch.bats`, `test/scripts/build-loop-free.bats`, `test/scripts/build-loop-merge.bats`; under `docs/`: 49 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: only if the install re-blesses (this release changes a comment in `hooks/log-usage-post.sh`, so it may), send back the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list` (for watch Q-167, the probes owed after an install; not sent back at the Q-426 release, so still owed)
- Ask: on the host, the five-line Gradle fronting probe written in watch Q-393, and send back its lines (for watch Q-393, whether the Gradle plugin host fronts other registries; not sent back at the Q-426 release)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "999a9f3e819e7a3dc97162f232d772e33c5fd487:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 999a9f3e819e7a3dc97162f232d772e33c5fd487: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

### Q-426 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-03 · **Status:** ANSWERED
Q-426: met — image 59eca0ede0826c195bb65b570f34b6b969ffdcc5 holds the gate code of main ead0dfffff9dce4e7f60bb5c6c74ae9394f171d8

Install the release that carries two changes you approved: the dev cycle reading decision 039's runtime log (Q-420), and the self-improvement loop's removal (Q-428).

**If you say no:** the image's gate (built from 20040642f5fc) keeps running: it still holds the removed `scripts/lib/si-*.sh` files and the old `skills/dev-cycle/SKILL.md`, and the cycle's decision-039 trigger stays "cannot tell".

- C (the image): `20040642f5fc705cbfe28a0020e8d41f0f5b1467`; M (main): `d104700dc63aef2784aacbd0ed4e2aa040bd8f6a`
- **Merged without your review:** these self-merged under the build-loop policy (the subject flag is a pointer, not proof):
  - `94b16ee1 Merge branch 'docs/foreign-repo-first-open-check' (build-loop self-merge)`
  - `ab327abf Merge branch 'docs/git-hooks-config-writes-design' (build-loop self-merge)`
  - `74b6698c Merge branch 'docs/retire-self-improvement-research' (build-loop self-merge)`
  - `01bcd870 Merge branch 'docs/multi-author-setups-research' (build-loop self-merge)`
  - `dd039a42 Merge branch 'docs/removal-stale-comments' (build-loop self-merge)`

  The first four are research docs and their review records only; `dd039a42` changes comments only (the hermeticity adapter docs, one test comment, a spike doc), no behaviour.
- **What changes for you:**
  - `dc54a442` (Q-428): the self-improvement loop is gone (33 files); the `CLAUDE.md` headless-`claude -p` rule is reworded, your global instructions' PATH-shim example points at `test/generate-reports.bats`, and the health check drops its check 10.
  - `bf101977` (Q-420): a read-only reader for the one runtime log decision 039's revisit trigger names, so the cycle can decide that trigger instead of writing "cannot tell".
- Routine: 27 cycle lands (one carries your session answers to Q-425, Q-427 and Q-428) and 3 hand merges of your answers and a by-hand subtraction pass (`3ae0a052`, `d14102f6`, `c72cfe66`).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' 20040642f5fc..d104700dc63aef2784aacbd0ed4e2aa040bd8f6a`
- Paths changed outside `docs/`: `.shellcheckrc`, `CLAUDE.md`, `global-instructions/CLAUDE.md`, `guides/README.md`, `guides/cross-project-setup.md`, `guides/devcontainer-setup.md`, `guides/sandbox-tool-map.md`, `guides/subtraction-checklist.md`, `guides/validation-gates.md`, `hooks/log-usage.sh`, `patterns/requesting-user-input.md`, `scripts/archive-working-docs.sh`, `scripts/dev-cycle.sh`, `scripts/flag-removal-candidates.sh`, `scripts/health-check.sh`, `scripts/hermeticity/adapters/README.md`, `scripts/hermeticity/adapters/bash.json`, `scripts/lib/json-utils.sh`, `scripts/lib/runtime-log.sh`, `scripts/lib/si-commit.sh`, `scripts/lib/si-functions.sh`, `scripts/lib/si-input.sh`, `scripts/lib/si-morning-summary.sh`, `scripts/lite-review.py`, `scripts/self-improvement.sh`, `scripts/skill-usage-report.sh`, `skills/code-review/SKILL.md`, `skills/dev-cycle/SKILL.md`, `test/append-approved-hypotheses.bats`, `test/cc-isolated-functions.bats`, `test/claude-headless-flags.bats`, `test/code-review-gate.bats`, `test/convergence-detection.bats`, `test/function-inventory.bats`, `test/guides-paste-check.bats`, `test/guides-paste-check.py`, `test/hermeticity-lint.bats`, `test/merge-safety.bats`, `test/morning-summary-clusters.bats`, `test/morning-summary-generate.bats`, `test/parse-si-priority-hypotheses.bats`, `test/precondition-gate.bats`, `test/q125-verify-check.bats`, `test/round-log-functions.bats`, `test/rubric-selection.bats`, `test/scripts/archive-working-docs.bats`, `test/scripts/dev-cycle-runtime-log.bats`, `test/scripts/flag-removal-candidates.bats`, `test/scripts/health-check.bats`, `test/scripts/self-improvement-clean-state.bats`, `test/scripts/self-improvement-smoke.bats`, `test/scripts/skill-paths.bats`, `test/scripts/utility-smoke.bats`, `test/si-clean-state.bats`, `test/si-commit-child-work.bats`, `test/si-input-parse-comments.bats`, `test/skills/code-review-factcheck-replication.bats`, `test/test-baseline-gate.bats`, `test/validate-task-json.bats`, `test/worktree-cleanup-functions.bats`, `workflows/divergent-design.md`; under `docs/`: 87 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: only if the install re-blesses (this release changes a comment in `hooks/log-usage.sh`, so it may), send back the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list` (for watch Q-167, the probes owed after an install)
- Ask: on the host, the five-line Gradle fronting probe written in watch Q-393, and send back its lines (for watch Q-393, whether the Gradle plugin host fronts other registries)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "d104700dc63aef2784aacbd0ed4e2aa040bd8f6a:$p")"; then n=$((n+1)); else echo "release refused: $p changed after d104700dc63aef2784aacbd0ed4e2aa040bd8f6a: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

