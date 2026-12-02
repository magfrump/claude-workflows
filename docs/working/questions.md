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
| [Q-398](#q-398--merge-2026-12-01-decision-records-match-what-runs-c751b8901a0b) | you: judgment | Merge the decision-record edits you asked for in Q-397 ("amend to what runs"), plus the corrected state of ... | 2026-12-01 |
| [Q-399](#q-399--merge-gate-2026-11-26-dev-cycle-one-decision-entries-ca8bfc4eac87) | you: judgment | Q-399: [1] | 2026-12-01 |
| [Q-400](#q-400--merge-2026-12-01-auto-send-back-skips-cap-gate-4a15098f6644) | you: judgment | Q-400: [3]. Owner, verbatim: "run another review/fix round, if issues seem likely to remain, include them i... | 2026-12-01 |
| [Q-401](#q-401--merge-2026-12-01-live-verify-hook-says-what-it-sees-4bdcea4497d4) | you: judgment | Q-401: [1] | 2026-12-01 |
| [Q-402](#q-402--merge-gate-2026-12-01-gate-merge-union-override-log-a8bc238936fb) | you: judgment | Q-402: [1] | 2026-12-02 |
| [Q-403](#q-403--merge-2026-12-01-size-cap-excludes-generated-output-a39e8c3ced04) | you: judgment | Q-403: [1] | 2026-12-02 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-392](#q-392--image-lag) | you: terminal | Install the release that carries the five changes you approved tonight: build loops review with the code-re... | 2026-12-01 |
<!-- index:end -->

## Open

### Q-403 · merge-2026-12-01-size-cap-excludes-generated-output-a39e8c3ced04
**Needs:** you: judgment · **Opened:** 2026-12-02 · **Status:** ANSWERED
Q-403: [1]

Merge pr-prep's size-cap change that leaves generated report output and review-run data out of the ~400-line count, as you answered in Q-376 line B1?

**If you say no:** step 1a keeps counting everything outside `docs/`, so a data-only unit (eval reports, review-arm runs) reads as past the cap; four past units did, and the cycle keeps treating them as waiver cases.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it: `runs/` and `test/skills/*/output/` leave the count, all of `runs/` included | a few minutes with the diff | code under `runs/` (12 `.sh`, `.py` or `.bats` files; about 1,590 lines of run scripts, probes and fixtures by the loop's count) stops counting toward the cap, though review still reads them; one `git revert` undoes it |
| **[2] drop** | The brief closes; the branch stays as reference | none | data-only units keep reading past the cap |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | one line | another loop run and a new entry |
| **[4] merge with scripts under `runs/` still counted** | The loop narrows the `runs/` exclusion to its data, so `.sh`, `.py` and `.bats` files there count as code; then a new entry | one more merge answer | a longer pathspec, and the test grows a case |

- **What it does:** `workflows/pr-prep.md` step 1a says generated report output and review-run data do not count, with the rule (a directory that holds the record of an eval or review run, not code the harness ships) and the two directories; its count command adds `':(top,exclude)runs/'` and `':(top,exclude,glob)test/skills/*/output/**'`. Three other places that quoted the cap as "outside `docs/`" (`guides/completion-signals.md`, `guides/pr-prep-quick-ref.md`, `skills/code-review/references/chat-synthesis.md`) now point at step 1a instead (constraint S3: one source of truth per rule). New `test/pr-prep-size-gate.bats` runs the doc's own count line in a scratch repository; the loop checked that removing any exclusion, anchor or the sentence fails it. Outside `docs/`: +87/-9 over 5 files.
- **Effect on past units:** the four data-only units the roadmap Idea named (19650997, 4f1e4150, eddcaf16, 358c2332) count 0; the board split 7df8055c is code and still counts 928.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-01-docs-size-cap-excludes-generated-output.md`, 0 red, 14 amber, none open; three `/code-review` passes (fact-check runs 1, 1, 3), each with the security, performance and API-consistency critics. The loop ran divergent design on how to mark generated paths: a directory list won over file extensions (`.md` files here are product) and `.gitattributes` (constraint H1: attributes a change can write cannot drive a check on that change). Accepted: commit a1d52f7a's message says both directories "hold only such output", which later commits corrected in the doc (rubric rows A9, A10; a message cannot change).
- **Why it's yours:** it changes `workflows/` and `skills/`, on the never-self-merge line.
- **How [4] is acted on:** [4] changes the branch, so the cycle reads it like [3] with that change as the note.
- **Read:** `git diff main...a39e8c3ced040749a8516d825f6b862c094e63a2 -- workflows guides skills test`; the research doc `git show a39e8c3c:docs/working/research-2026-12-01-size-cap-excludes-generated-output.md`; the rubric above.

TIP: a39e8c3ced040749a8516d825f6b862c094e63a2

`--check`'s lines (its 17 `path` lines under `docs/reviews/` are the loop's review files, counted here, not listed):

```
ok docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md a39e8c3ced040749a8516d825f6b862c094e63a2 eda8265a461f5f1c06db396c9849349dc994da1f
path docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md M docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md
path docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md A docs/working/research-2026-12-01-size-cap-excludes-generated-output.md
path docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md M guides/completion-signals.md
path docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md M guides/pr-prep-quick-ref.md
path docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md M skills/code-review/references/chat-synthesis.md
path docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md A test/pr-prep-size-gate.bats
path docs/working/briefs/2026-12-01-size-cap-excludes-generated-output.md M workflows/pr-prep.md
```

- **Blocks:** the roadmap Now item "amend decision-log row 62 for the size cap's exclusions".
- **Interim:** the branch waits at a39e8c3c; the cap counts as today.
- **If the answer differs:** nothing is redone.

### Q-402 · merge-gate-2026-12-01-gate-merge-union-override-log-a8bc238936fb
**Needs:** you: judgment · **Opened:** 2026-12-02 · **Status:** ANSWERED
Q-402: [1]

Merge the gate change that lets two approved branches that each only add rows to `docs/reviews/override-log.md` merge without a send-back?

**If you say no:** an approved branch that conflicts with main only in that log keeps going back to its loop for a merge of main and a full review re-run (2 send-backs and 4 hand merges since 2026-11-26, Q-385 and Q-389 among them).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it; it runs from the image after the next release (Q-392 then names it) | ten minutes with the gate diff | a union the checks miss lands both sides' rows in the log; one `git revert` undoes it |
| **[2] drop** | The brief closes; the branch stays as reference | none | override-log send-backs continue |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | one line | another loop run and a new entry |
| **[4] merge with `--main-log` kept on its own plain merge** | The loop drops the shared function for `--main-log` only, so a hand-resolved merge that matches the union result still reads `other` (a full cycle) instead of `gate` or `chore`; then a new entry | one more merge answer | the two merge derivations stay separate, the drift the 2026-10-12 override-log row warns about stays possible |

- **What it does:** a new `gate_merge` in `scripts/build-loop.sh` runs today's plain merge first. Only when that conflicts, every conflicted path is on a fixed one-file list (`UNION_LOGS`: the override log), there is one merge base, the file is a plain text file on all three sides, and each side only inserted lines against the base, does it re-run the merge with git's union driver. The attribute turning union on comes from a git directory the gate builds itself, never a checkout or a branch's `.gitattributes` (constraint H1 in `docs/constraints.md`: the gate's logic never comes from files a change can edit). It keeps the result only if no line of either side was dropped. `--check`, `--merge`, `--land-cycle` and `--main-log` all use the one function (closing the drift risk the 2026-10-12 override-log row names). A union refusal adds ` (PATH: why)` to the usual "conflicts with the default branch" line, which the cycle's auto send-back still matches.
- **Side effect:** `--main-log` now reads a hand-resolved merge whose tree equals the union result as `gate` or `chore` rather than `other`, which can make a later iteration a light pass. [4] undoes only that.
- **Size:** `scripts/build-loop.sh` +99/-25 (about 45 code lines, the rest comments and header text; the brief said about 40; the file is 2960 lines); 9 new bats cases (+93 lines), 8 committed failing before the fix.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-01-feat-gate-merge-union-override-log.md`, 0 red, 13 amber, none open. Four `/code-review` passes (fact-check runs 1, 1, 3, 1), the security, performance and API-consistency critics on passes 1 and 3. Pass 2 found, and a run confirmed, a refusal that blamed the log for a directory-rename conflict next to it; fixed with a test. Accepted, not fixed: a union driver set in the caller's git config that adds lines passes the result check (needs a deliberately crafted config: out of scope under S1, gates guard honest slips); a union re-run that still conflicts gives no hint it was tried; no test drives `--land-cycle` into a union refusal; about 40-50 ms per union attempt. Touched suites 172/172, hermeticity lint and health check passed; confinement unavailable (exit 3), as for every loop.
- **Why it's yours:** it changes `scripts/build-loop.sh`, gate code, which self-merge's floor refuses.
- **What an attacker would want here:** a branch that rewrites or deletes another branch's override row while appearing to only add its own, so an override you recorded vanishes in the merge; the inserts-only checks against the base and against the result refuse that. Fabricated new rows are possible, as they are today with no union.
- **How [4] is acted on:** [4] changes the branch, so the cycle reads it like [3] with that change as the note.
- **Read:** `git diff main...a8bc238936fb585893cfa622bbda8807e6e95487 -- scripts test`; the research doc `git show a8bc2389:docs/working/research-2026-12-01-gate-merge-union-override-log.md` (design, pre-mortem with nine bypass families, review record); the earlier research merged at 1212ceed.

TIP: a8bc238936fb585893cfa622bbda8807e6e95487

`--check`'s lines (its 2 `path` lines under `docs/reviews/` are the loop's review files, counted here, not listed):

```
ok docs/working/briefs/2026-12-01-gate-merge-union-override-log.md a8bc238936fb585893cfa622bbda8807e6e95487 2cf6fac2d35131b5f2e87d24cd981f80f7eb9292
path docs/working/briefs/2026-12-01-gate-merge-union-override-log.md M docs/working/briefs/2026-12-01-gate-merge-union-override-log.md
path docs/working/briefs/2026-12-01-gate-merge-union-override-log.md A docs/working/research-2026-12-01-gate-merge-union-override-log.md
path docs/working/briefs/2026-12-01-gate-merge-union-override-log.md M scripts/build-loop.sh
path docs/working/briefs/2026-12-01-gate-merge-union-override-log.md M test/scripts/build-loop-check.bats
path docs/working/briefs/2026-12-01-gate-merge-union-override-log.md M test/scripts/build-loop-merge.bats
```

- **Blocks:** nothing on the roadmap; it ends Next 2 step (c).
- **Interim:** the branch waits at a8bc2389; override-log conflicts send branches back as today.
- **If the answer differs:** nothing is redone.

### Q-401 · merge-2026-12-01-live-verify-hook-says-what-it-sees-4bdcea4497d4
**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** ANSWERED
Q-401: [1]

Merge the comments in the live-verify hook and the two guides that say which commits the hook sees and which it misses?

**If you say no:** the hook's header and the guides keep implying it checks every commit that touches `devcontainer-config/`, though it never sees one made from another worktree (as every build loop and dev cycle commits); your Q-379 [1] answer kept that behaviour, and this branch only documents it.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it as reviewed; the five wording fixes the review left open (A7 to A11, below) become a small follow-up | a few minutes with the diff | five slightly loose phrasings stay in a comment until the follow-up lands; one `git revert` undoes it |
| **[2] drop** | The brief closes; the branch stays as reference | none | the header keeps overstating what the hook checks |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | one line | another loop run and a new entry |
| **[4] merge with the five wording fixes made first** | The loop applies A7 to A11 (listed below) on this branch, then a new merge entry | one more merge answer | nothing worse than [1]; the merge just waits a loop run |

- **What it does:** comment lines only in `hooks/live-verify-gate.sh` (a new "WHICH COMMITS IT SEES" header paragraph: the hook reads the index of the worktree it runs in; commits from another worktree or repository are unchecked; some same-worktree forms such as `git -c KEY=VALUE commit` are missed; so write the `Live-verified:` trailer, the line that says a change was tested on the host, on every gated commit; `scripts/live-verify-trailer-scan.sh` and watch Q-387 catch misses after the fact). One or two sentences each in `guides/devcontainer-setup.md` and `guides/cc-isolated-usage.md`, linking the header; the latter now names all four host-only tools (it missed `cc-verify.sh`). Outside `docs/`: +40/-5 lines over 3 files. No behaviour change: `git diff -U0` on `hooks/` shows only `#` lines.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-01-live-verify-hook-says-what-it-sees.md`, three passes (fact-check runs 1, 1, 3), the security critic each pass; 0 red, 11 amber rows, none open. The final pass found no wrong or stale claim. Five loose phrasings were acknowledged at the cap, A7 to A11: "section 5" should also point at the bypass-family table; "pin the first two" is ambiguous; the pattern comment's example `-cKEY=VALUE` is a spelling git rejects; "reads the index" leaves out what `-a` adds; one loose sentence in the research doc. The full test suite passed (3074 ok).
- **Why it's yours:** `hooks/` is on the never-self-merge line.
- **How [4] is acted on:** [4] changes the branch, so the cycle reads it like [3] with "apply A7 to A11" as the note.
- **Also from the loop, yours to do or not, not in this branch:** `CLAUDE.md`'s line "`hooks/live-verify-gate.sh` refuses the commit otherwise" overstates it the same way. The loop's suggested wording: "`hooks/live-verify-gate.sh` refuses such a commit when it sees it; it does not see one made from another directory (its header says which), so write the trailer either way (log rows 45, 61, 71)."
- **Read:** `git diff main...4bdcea4497d4d88fec12e2117809d46d276eddc8 -- hooks guides`; the research doc `git show 4bdcea44:docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md` ("For the dev cycle"); the rubric above.

TIP: 4bdcea4497d4d88fec12e2117809d46d276eddc8

`--check`'s lines (its 11 `path` lines under `docs/reviews/` are the loop's review files, counted here, not listed):

```
ok docs/working/briefs/2026-12-01-live-verify-hook-says-what-it-sees.md 4bdcea4497d4d88fec12e2117809d46d276eddc8 e79fec65ae0ff007a32faaa4888d4b1fcb813406
path docs/working/briefs/2026-12-01-live-verify-hook-says-what-it-sees.md M docs/working/briefs/2026-12-01-live-verify-hook-says-what-it-sees.md
path docs/working/briefs/2026-12-01-live-verify-hook-says-what-it-sees.md A docs/working/research-2026-12-01-live-verify-hook-says-what-it-sees.md
path docs/working/briefs/2026-12-01-live-verify-hook-says-what-it-sees.md M guides/cc-isolated-usage.md
path docs/working/briefs/2026-12-01-live-verify-hook-says-what-it-sees.md M guides/devcontainer-setup.md
path docs/working/briefs/2026-12-01-live-verify-hook-says-what-it-sees.md M hooks/live-verify-gate.sh
```

- **Blocks:** the roadmap Now item "the live-verify hook header's five wording fixes".
- **Interim:** the branch waits at 4bdcea44; the hook behaves as today either way.
- **If the answer differs:** nothing is redone.

### Q-400 · merge-2026-12-01-auto-send-back-skips-cap-gate-4a15098f6644
**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** ANSWERED
Q-400: [3]. Owner, verbatim: "run another review/fix round, if issues seem likely to remain, include them in the question." Note for the loop: run one more /code-review pass and fix what it finds (the open rubric rows A10 and A13 included); if issues seem likely to remain after it, name them in the marker so the next merge entry lists them.

Merge the review-fix loop rule that lets a branch sent back at its review limit skip the cap decision when its code is unchanged?

**If you say no:** a branch the gate sends back only to merge main in, once its loop has used its three review passes, still has to write a cap decision first, and in away mode can file a question for you, though nothing it reviewed changed (as Q-394's loop did).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it. The exemption counts only for a loop whose final pass closed clean (its rubric's `Loop closed at` line): the loop's pick | a few minutes with the diff | send-backs of loops that shipped with open amber rows (this one, Q-394's) still meet the cap decision; one `git revert` undoes it |
| **[2] drop** | The brief closes; the branch stays as reference | none | the cap decision keeps meeting every send-back at the cap |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | one line | another loop run and a new entry |
| **[4] merge with the rubric's `Commit:` stamp also counted** | The loop adds one line to the check block and one test outcome, so any ready branch's last reviewed commit counts, open ambers or not; then a new merge entry | one more merge answer | a stamp from a pass before the final one could exempt fixes no pass reviewed |

- **What it does:** a new paragraph in `workflows/review-fix-loop.md`'s hard-cap section, and a 10-line bash block the loop runs: it reads the reviewed commit from the rubric's `Loop closed at` line (checked against its `Commit:` line and against HEAD's history), refuses during a merge or with uncommitted code, merges that commit with the main commit HEAD holds, and compares the result with HEAD outside `docs/`. An exempt pass writes `Cap-exempt: SHA` in its commit body. Outside `docs/`: +108/-1 lines, 90 of them in `test/skills/review-fix-discipline.bats`, whose second case runs the block in a scratch repository through twelve outcomes. The brief asked for "a few lines"; the loop says each guard answers a review finding.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md`, with three amber rows open, each with the loop's note: A10, the commit that carries `Cap-exempt:` is made after the block runs and nothing re-runs it there; A13, the text does not say whether a failed send-back's merge commit stands; A11, the question [1] and [4] answer. Three passes (fact-check runs 1, 1, 3); the final pass found no red. A10 and A13 are a one-or-two-sentence follow-up the cycle files after this lands.
- **Why it's yours:** it changes `workflows/`, which your settings put on the never-self-merge line.
- **How [4] is acted on:** [4] changes the branch, so the cycle reads it like [3] with that change as the note: the loop makes it and comes back with a new merge entry.
- **Read:** `git diff main...4a15098f6644acb4f5a28c0dd71143dc5d502b8c -- workflows test`; the research doc `git show 4a15098f6644:docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md`; the rubric above.

TIP: 4a15098f6644acb4f5a28c0dd71143dc5d502b8c

`--check`'s lines (its 17 `path` lines under `docs/reviews/` are the loop's review files, counted here, not listed):

```
ok docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md 4a15098f6644acb4f5a28c0dd71143dc5d502b8c a23c25230c81c902a3f4dd190c0e3aeaf2253fd2
path docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md M docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md
path docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md A docs/working/research-2026-12-01-auto-send-back-skips-cap-gate.md
path docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md M test/skills/review-fix-discipline.bats
path docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md M workflows/review-fix-loop.md
rubric docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md: open docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md A10 amber: 🟡 Open
rubric docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md: open docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md A11 amber: 🟡 Open
rubric docs/working/briefs/2026-12-01-auto-send-back-skips-cap-gate.md: open docs/reviews/code-review-rubric-2026-12-01-fix-auto-send-back-skips-cap-gate.md A13 amber: 🟡 Open
```

The loop's tentative pick, from its marker (its words; its [1] and [2] are this entry's [1] and [4]):

```
> Should the rubric's "Commit:" stamp, the commit the last pass reviewed, also count?
> Pick: [1]. Tiebreaker: it fails closed (constraint H2 in docs/constraints.md: a gate refuses when unsure).
> Also, the check that a sha is real leans on the line a clean pass writes.
```

- **Blocks:** the A10 and A13 follow-up (same file).
- **Interim:** the branch waits at 4a15098f; send-backs at the cap meet the cap decision as today.
- **If the answer differs:** nothing is redone.

### Q-399 · merge-gate-2026-11-26-dev-cycle-one-decision-entries-ca8bfc4eac87
**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** ANSWERED
Q-399: [1]

Merge the dev-cycle skill change that files one decision per owner entry, as rebuilt on your Q-391 answer (a loop's pick stands as a default, with the alternative written out as "[4] merge with ALT")?

**If you say no:** merge entries keep letting your [1] "merge" also accept a loop's pick, two decisions in one entry, as Q-389 did, and the skill's options tables keep sitting below quoted material.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it; a [4] answer on a later entry sends that branch back to its loop to switch to ALT, and the new tip gets its own merge entry (the loop's pick) | a few minutes with the skill diff | you answer twice whenever you pick a [4]; one `git revert` undoes the change |
| **[2] drop** | The brief closes; the branch stays as reference | none | bundled merge entries continue |
| **[3] changes needed** | Your note goes back to the loop | one line | the brief has used all four dispatches: a change means a new brief and a new loop |
| **[4] merge, and brief the gate unit** | As [1], plus a roadmap item for a gate change so a later [4] merges that tip at once and files ALT as follow-up agent work (the loop's option [2]) | one more gate unit to review later | ALT would land after its merge, not in it |

- **What it does:** in `skills/dev-cycle/SKILL.md`, every owner entry holds one decision, the options table comes before quoted material, and the separate pick entry with its roadmap reader (the part that drew a new gap on every review pass) is gone. A loop's pick stands, named in the record; when it needs you, the merge entry names it in [1]'s row and offers the loop's strongest other option as "[4] merge with ALT". The gate still merges only on [1], so the skill sends a [4] back to the loop with your answer. A session answer "merge" means [1], and a batch answer never answers a [4]. Outside `docs/`: +100/-31 lines, 35 of them in `test/scripts/build-loop-orchestrator.bats`; the skill grows 34 lines against the brief's 30-line aim.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-01-feat-dev-cycle-one-decision-entries.md`, 2 red and 27 amber rows, none open. After your Q-391 answer the loop ran three more passes (6 to 8; fact-check runs 1, 1, 3, the final pass with the security and API-consistency critics). Pass 6 found a red (step 7 acting on a [4] answer the answer reader cannot show), fixed by sending such answers to the loop instead. The final pass's three small fixes, e7e31b6e (+8/-5 lines in the skill and its test), have had no review pass: this entry is their review.
- **Why it's yours:** it changes `skills/dev-cycle/`, the cycle's own instructions and gate code by the lib's list, which self-merge's floor refuses.
- **What an attacker would want here:** an outside party's text (a web page a loop read, say) that reaches a loop's marker and is filed as a pick or an ALT you then approve without reading; the entry quotes the marker as the loop's words, and ALT is applied only by a loop on your answer.
- **How [4] is acted on in this entry:** this entry's [4] changes nothing in the branch, so the cycle merges on it as on [1] and files the gate unit as agent work. Answered in session, it is written as `Q-399: [1]` with your words quoted under the record's answers; written by you in a file or the questions doc as [4], the gate reads it as unrecognized, and the cycle names it in the final message instead of merging.
- **Also for you:** `docs/dev-cycle.md` (your settings file) says the gate "merges only on your `[1] merge`": still true, but it does not mention [4]. The cycle does not edit that file.
- **Read:** `git diff main...ca8bfc4eac8761e06ea9293d84a98a51a1121d9d -- skills test`; the research doc's "What [4] does", `git show ca8bfc4eac87:docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md`; the rubric above.

TIP: ca8bfc4eac8761e06ea9293d84a98a51a1121d9d

`--check`'s lines (its `path` lines under `docs/reviews/` and `execution-logs/` are the loop's 37 review files (all but `override-log.md`), counted here, not listed):

```
ok docs/working/briefs/2026-11-26-dev-cycle-one-decision-entries.md ca8bfc4eac8761e06ea9293d84a98a51a1121d9d 31ecd71a2a5a552c734dbaef0e48b21f62722269
path docs/working/briefs/2026-11-26-dev-cycle-one-decision-entries.md M docs/reviews/override-log.md
path docs/working/briefs/2026-11-26-dev-cycle-one-decision-entries.md M docs/working/briefs/2026-11-26-dev-cycle-one-decision-entries.md
path docs/working/briefs/2026-11-26-dev-cycle-one-decision-entries.md A docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md
path docs/working/briefs/2026-11-26-dev-cycle-one-decision-entries.md M skills/dev-cycle/SKILL.md
path docs/working/briefs/2026-11-26-dev-cycle-one-decision-entries.md M test/scripts/build-loop-orchestrator.bats
rubric docs/working/briefs/2026-11-26-dev-cycle-one-decision-entries.md: clean docs/reviews/code-review-rubric-2026-12-01-feat-dev-cycle-one-decision-entries.md: 2 red and 27 amber rows, none open
```

The loop's tentative pick, as `--marker` printed it (its words; its [1] and [2] are this entry's [1] and [4]):

```
> What should a merge entry's new "[4] merge with ALT" answer do, given the gate cannot merge on it?
>
> So on this branch a [4] answer sends the branch back to its loop to switch to ALT, like [3] "changes needed", and the changed tip gets its own merge entry: one more merge answer from you.
> Making [4] approve this merge and queue ALT as follow-up agent work needs a gate change, its own unit with a merge-gate- entry (one that changes the gate's own code).
>
> My tentative pick is [1]: it keeps the gate unchanged and adds no step beyond the merge review any changed tip already gets.
> Tiebreaker: [1] is what this brief's scope (the skill only) allows; [2] can follow later without undoing it.
```

- **Blocks:** the Now items "dev-cycle wording for the rubric's `Fact-check runs:` line" and "keep the orchestrator's shell out of the iteration's worktree", and loop 2 of "full review-fix loops": each changes `skills/dev-cycle/SKILL.md` after this lands.
- **Interim:** the branch waits at ca8bfc4e; the skill on main is unchanged.
- **If the answer differs:** nothing is redone.

### Q-398 · merge-2026-12-01-decision-records-match-what-runs-c751b8901a0b
**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** OPEN

Merge the decision-record edits you asked for in Q-397 ("amend to what runs"), plus the corrected state of the Android probe in log row 76 and decision 039? The four changed lines are quoted below, as they would land.

**If you say no:** decision 031 keeps saying k=1 is safe because of two clean passes, which nothing runs, and row 76 and decision 039 keep calling the Android probe's result pending, though it ran on 2026-11-07 and herald confirmed the pin on 2026-11-20.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it; records only, nothing that runs changes | reading the four lines below | one `git revert` undoes it |
| **[2] drop** | The brief closes; the records stay as they are | none | the records keep describing what no longer runs |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | one line naming the change | another loop run and a new entry |

- **Why it's yours:** `docs/decisions/` holds your records; the self-merge floor would have refused these paths, so a merge needs your word.
- **What it leaves open:** row 91 records that decision 031's fourth revisit trigger fired (the fix-drift check, which reads only each fix's own diff, misses what the next full review pass finds: ten of ten runs) but picks neither of the trigger's own remedies, "widen it or accept the full-pass cost": Q-397 asked only to record it. The cycle files that as roadmap work, not here.
- **How it was reviewed:** docs only: no rubric expected. The loop ran three `/code-review` passes with the security critic (fact-check runs 1, 3, 3); the last found no incorrect or stale claim in the four lines. Its review files stayed in its scratch directory, since the brief allowed changes only under `docs/decisions/` and its research doc.
- **Read:** `git diff main...c751b8901a0ba4e754ecb0696d885e0cd4d36c6d -- docs/decisions/`; the research doc `git show c751b8901a0b:docs/working/research-2026-12-01-decision-records-match-what-runs.md`; the brief `docs/working/briefs/2026-12-01-decision-records-match-what-runs.md`.

The four lines:

decision 031 (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md`), one new bullet:

```
- **Amended in part (noted 2026-12-01)**: k=1 on loop passes is now paired with the final pass's three fact-check runs, not with 2-clean, which no instruction requires; T4 fired again (decision log #91, Q-397 [1]).
```

decision 039 (`docs/decisions/039-pin-resolver-to-phase-a.md`), its state line, with the dated note at its end:

```
- **Project state**: merged at 9fa8bbd0 · released (Q-214, recorded 2026-10-28) · live result not on record, tracked in Q-255 (`herald-egress-fix-unconfirmed`). **Amended 2026-12-01 (Q-255, answered passed):** herald's check of 2026-11-20 found the pin in effect: 0 rejected addresses, 0 `FAIL sni=dl.google.com`, 40 `host-record` lines, and `:app:assembleDebug --refresh-dependencies` finished BUILD SUCCESSFUL (`docs/human-author/answers-11-20-26.txt`, committed 7df4654d). The probe resolved through the pinned resolver, so it shows connects going to admitted addresses; it cannot show whether the upstream pool rotated in that window (pin in effect; rotation not observed).
```

decision-log row 76, the whole row as it would read, with the dated amendment at the end of its third column:

```
| 76 | 2026-10-20 | **The `android` profile lists `plugins-artifacts.gradle.org`, and its wrapper comment says the zip comes from GitHub releases.** The plugin portal 303-redirects artifact downloads to `plugins-artifacts.gradle.org`, and exact-name SNI kills that hop. `services.gradle.org` now redirects the wrapper zip to GitHub releases (admitted by `base`), so `downloads.gradle.org` is not added. | Verified by herald on 2026-10-17 (kotlin-gradle-plugin 2.0.21 POM; gradle-8.9-bin.zip). Herald builds only because `mavenCentral()` precedes the portal. The fronting probe for the new name is queued with the release (`egress-pin-resolver-release`). Rotation is fixed separately (decision 039). **Amended 2026-12-01 (Q-255):** the fronting probe ran on the host on 2026-11-07: SNI `plugins-artifacts.gradle.org` with Host `www.google.com`, `www.python.org`, `www.cloudflare.com` and `github.com` got 403 Forbidden each time. That is a refusal for those four Hosts, not for every tenant of the name's front end: the test had no direct comparison and tried no Host shown to be served by that front end (the limits are in `devcontainer-config/egress/android.txt`, reworded by the review-fix loop merged at b0570f92; the probe command and a one-line record of the result are in `docs/working/history-terminal-entries-2026-11-18.md`). A probe with a direct comparison is the open watch Q-393 (`docs/working/watching.md`). In herald's check of 2026-11-20 the name answered 200 to all 79 HEAD probes of its root path (`docs/human-author/answers-11-20-26.txt`). |
```

decision-log row 91, new:

```
| 91 | 2026-12-01 | **Decision 031's k=1 (one fact-check run on each `--loop-pass` pass) stays, paired with the three fact-check runs of a loop's final confirming pass (row 63), not with two consecutive clean passes ("2-clean"), which no instruction requires.** This amends 031's rationale "2-clean is what makes k=1 safe" to what runs: the review-fix loop's exit conditions (`workflows/review-fix-loop.md`) never adopted 2-clean, and the fix-discipline change (merged 9a268937, Q-395) removed the code-review skill's last clean-pass count. Decision 031's fourth revisit trigger (the fix-drift lite check misses a fix-introduced defect that a full pass then catches) fired again: in all ten fix-drift runs that a review pass followed, that pass found fix-introduced rows the check had not reported (finding 5 of `docs/working/research-2026-12-01-review-loop-cap-research.md`). | Owner, answering Q-397 with [1], "amend to what runs"; its options [2] (restore 2-clean) and [3] (revisit 031 in full) were not chosen. Risk accepted with that option, in its own words: "a defect one fact-check run misses on a middle pass is caught only if the final pass's three runs see it". Nothing that runs changes. This row records that trigger 4 fired; it picks neither of the trigger's remedies ("widen it or accept the full-pass cost"), and the research found no evidence that widening would catch these rows. 031's rationale is left as written, a record of what was decided then. | [031](031-review-loop-tier-and-factcheck-policy.md), log 63, log 90; Q-397 in `docs/working/questions-archive.md` |
```

TIP: c751b8901a0ba4e754ecb0696d885e0cd4d36c6d

`--check`'s lines:

```
ok docs/working/briefs/2026-12-01-decision-records-match-what-runs.md c751b8901a0ba4e754ecb0696d885e0cd4d36c6d 829d1943c05b4db7fce57e44c6222c6b72e85776
path docs/working/briefs/2026-12-01-decision-records-match-what-runs.md M docs/decisions/031-review-loop-tier-and-factcheck-policy.md
path docs/working/briefs/2026-12-01-decision-records-match-what-runs.md M docs/decisions/039-pin-resolver-to-phase-a.md
path docs/working/briefs/2026-12-01-decision-records-match-what-runs.md M docs/decisions/log.md
path docs/working/briefs/2026-12-01-decision-records-match-what-runs.md M docs/working/briefs/2026-12-01-decision-records-match-what-runs.md
path docs/working/briefs/2026-12-01-decision-records-match-what-runs.md A docs/working/research-2026-12-01-decision-records-match-what-runs.md
rubric docs/working/briefs/2026-12-01-decision-records-match-what-runs.md: none: docs/decision-records-match-what-runs changes only docs/, so no rubric is needed
```

The loop's marker body holds only its commit trailers: no tentative pick.

- **Blocks:** nothing.
- **Interim:** the branch waits at c751b890; the records stay as they are.
- **If the answer differs:** nothing is redone.

### Q-392 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-01 · **Status:** OPEN

Install the release that carries the five changes you approved tonight: build loops review with the code-review skill on every pass (Q-390), the Android egress profile's wording fixes (Q-388), the questions-script, feedback-script and write-guard fixes (Q-394), the review-fix discipline (Q-395), and the land that carries or restores safe stray edits (Q-396).

**If you say no:** sessions keep running the image built from main 26824ebe (the release you installed for Q-374). Loops keep being told to use the code-review skill on every pass only by a line in each brief, the gate does not print a rubric's `Fact-check runs` line, and any tracked edit left in the main checkout keeps stopping every land and merge until someone clears it at a terminal. Nothing else waits on it.

- **Why it's yours:** the release runs on your host machine, not in a sandbox session.
- **C (the image's commit):** 26824ebefe9a97d955463af51f3679e9bf19b188 · **M (main):** b7fe2f0c128e70382f1512ce39a3f3b00595988f
- **Merged without your review:**
  - 6453f6e3 "Merge branch 'docs/review-loop-cap-research' (build-loop self-merge)": one research doc under `docs/` (why every review-fix loop ended at its cap) and its brief's status line. The image carries none of `docs/`.
  - 1205b9fa "Merge branch 'docs/main-checkout-leftover-recovery' (build-loop self-merge)": one research doc under `docs/` (how the cycle can recover when the main checkout holds stray tracked edits) and its brief's status line.
  - 1212ceed "Merge branch 'docs/gate-merge-union-review-logs' (build-loop self-merge)": one research doc under `docs/` (what the gate's merge would need to union-merge the append-only review logs) and its brief's status line.
- **What changes for you:**
  - 023cc81e "Merge branch 'feat/code-review-every-pass' (build-loop approved merge)": every build loop's prompt says each review pass is a run of the code-review skill (`--loop-pass` on every pass but the last, which makes three fact-check runs); the rubric format gains a `Fact-check runs: 1, 1, 3` line, which the gate prints, advisory, in merge entries; pr-prep step 3a says the same of the first pass. This changes the gate's own code (`scripts/build-loop.sh`, `scripts/lib/`), so it is what makes the image count as behind.
  - b0570f92 "Merge branch 'fix/egress-android-review-fix-loop' (build-loop approved merge)": comment lines only in `devcontainer-config/egress/android.txt` (no allowed host changes) and wording in two guides. Because the profile's file changes, the install re-blesses it: see the first ask below.
  - 77aafe9a "Merge branch 'fix/questions-feedback-guard-review-fix-loop' (build-loop approved merge)": `questions.sh migrate` no longer splits an entry at a heading inside a code fence, and `check` warns where it refused; the write guard gives the right reason for `..` paths; the feedback script's `rename` hint works outside the checkout's top directory. This changes `scripts/questions.sh`, gate code.
  - 9a268937 "Merge branch 'feat/review-fix-discipline' (build-loop approved merge)": review loops fix only what a finding names; a finding about a loop's own records no longer blocks; one exit rule, with the pass count carried across dispatches. Skill and workflow text only (`skills/code-review/`, `workflows/`).
  - eb75f60e "Merge branch 'feat/land-carries-safe-edits' (build-loop approved merge)": the land (`build-loop.sh --merge` and `--land-cycle`) carries tracked edits in the main checkout at paths the merge leaves alone, restores one at a changed path only when git already holds those exact bytes (printing `restored PATH`), and refuses anything else, naming each path; `d6.sh` refuses to run `questions.sh` and `dev-cycle.sh` from the main checkout. Gate code (`scripts/build-loop.sh`, `scripts/d6.sh`).
- **Routine merges:** 28 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' 26824ebefe9a97d955463af51f3679e9bf19b188..b7fe2f0c128e70382f1512ce39a3f3b00595988f`
- **Paths changed outside `docs/`:** `devcontainer-config/egress/android.txt`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/harness-feedback.md`, `guides/validation-gates.md`, `hooks/guard-trusted-writes.py`, `scripts/build-loop.sh`, `scripts/d6.sh`, `scripts/harness-feedback.py`, `scripts/lib/landings.sh`, `scripts/lib/rubric-check.sh`, `scripts/lite-review.py`, `scripts/questions.sh`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `workflows/pr-prep.md`, `workflows/review-fix-loop.md`, and 15 test files (and 54 under `docs/`, which the image does not carry).

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: right after the install and before any probe, send back three lines: the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'`. This release changes a file under `devcontainer-config/`, so the install re-blesses and the ask applies. (for watch Q-167, which waits for proof that a bless reads as a review, not a test)
- Ask: on the host, outside any container, run `b=$(mktemp); probe() { r=$(curl -sS -m 10 -o "$b" -w '%{http_code}' "$@" 2>&1); t=$(grep -o -i -m1 '<title>[^<]*' "$b" | head -c 50); echo "$r $t"; }; for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"; done; rm -f "$b"` and send back its five lines. (for watch Q-393, which waits to learn whether the Gradle plugin host's front end serves other sites by Host header, something the sandbox cannot test)

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "b7fe2f0c128e70382f1512ce39a3f3b00595988f:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Blocks:** nothing.
- **Interim:** the image's gate (main 26824ebe) runs; what it lacks is the code-review-every-pass prompt line, the rubric line's report and the land's carry-and-restore of safe stray edits.
- **If the answer differs:** nothing is redone; the next release carries these merges too.

### Q-350 · threat-model-walkthrough-2026-q4
**Needs:** you: walkthrough · **Opened:** 2026-11-20 · **Status:** OPEN

Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tighten or retire.

**If you say no:** every residual stays accepted as listed, and the next walkthrough comes back on or after 2027-02-20 (watch Q-351).

- **Why it's yours:** these are risks you accepted (mostly in Q-103, the build-loop policy entry, answered self-merge on 2026-10-17); only you can keep or retire them. You asked for this each quarter in Q-340 [1].
- **Read:** the table and checks in `docs/working/research-2026-11-20-threat-model-walkthrough-prep.md` §3-§5 (16 rows, R1 to R16; R13 to R16 are out of scope under constraint S1, a hostile author, and get one question together).
- **Time:** about 20 minutes; the checks are git and `rg` commands, one `scripts/questions.sh check`, and a look at GitHub's branch list and `/artifacts`; the host install check (C11) waits for the next release.
- **Three rows worth your look first** (the preparation found them; none is decided): R2's stated bound changed after you accepted it (the plan says the sandbox bounds a steered loop, but decision-log row 88 removed the sandbox on 2026-11-12, so the bound is the container plus `permissions.deny` and the approve hook); R6 is reachable today (`/workspace` holds main and other sessions switch its branch); R10 occurred once (Q-339's approving answer line was written by a cycle session from your in-session answer, and nothing in git records that you gave it).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] keep all** | Every residual stays accepted as listed. | About 20 minutes. | A risk that has moved stays unaddressed until next quarter. |
| **[2] keep, with changes** | Answer per row, for example "R2 tighten, R8 retire". | About 20 minutes plus one line. | A tighten becomes a roadmap item the cycle builds. |

- **Blocks:** nothing.
- **Interim:** every residual stays accepted as it was; nothing changes until you answer.
- **If the answer differs:** each "tighten" becomes a roadmap item; each "retire" gets a decision-log row and leaves next quarter's table.

