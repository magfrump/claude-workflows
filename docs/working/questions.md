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
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-367](#q-367--image-lag) | you: terminal | Install the release that carries one change you approved: the digest's and the self-improvement loop's firs... | 2026-11-23 |
| [Q-368](#q-368--move-untracked-fact-check-output) | you: terminal | Move the untracked folder `test/skills/fact-check/output/` out of your main checkout `/workspace`, so the r... | 2026-11-23 |
<!-- index:end -->

## Open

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

### Q-367 · image-lag
**Needs:** you: terminal · **Opened:** 2026-11-23 · **Status:** OPEN

Install the release that carries one change you approved: the digest's and the self-improvement loop's first-line reads no longer die of SIGPIPE under `set -e` (Q-366).

**If you say no:** sessions keep running the image built from main cbc30acf (the release you installed for Q-336). Its digest can still end early when the roadmap names an entry and the open-questions list passes 64 KiB, and the self-improvement loop can still stop on a code-fact-check report with many `Replication:` lines. Nothing else waits on it.

- **C (the image's commit):** cbc30acf1cd233ba86dbe25e302133967c4fd769 · **M (main's commit):** 7095f4c6267d3d2c42d637fe91ca54c60c1fd9f5
- **Merged without your review:** none (no commit from C to M was a build-loop self-merge).
- **What changes for you:**
  - b62a25c2 (you approved it, Q-366 [1]): `scripts/dev-cycle.sh` reads the open-questions list for each roadmap item through a here-string instead of `printf | awk`, and `scripts/self-improvement.sh` reads the first `Replication:` and `Commit:` lines with `sed`'s own quit instead of `| head -1`. Both pipes killed the writer with SIGPIPE on long input, which under `pipefail` and `set -e` ended the whole run (failure pattern FP-175). Tests in `test/scripts/dev-cycle.bats` and `test/code-review-gate.bats`.
  - The routine rest: 2 commits recording your answers files (cde633de, 7095f4c6).
- **The full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' cbc30acf..7095f4c6`
- **Paths changed outside `docs/`:** `scripts/dev-cycle.sh`, `scripts/self-improvement.sh`, `test/code-review-gate.bats`, `test/scripts/dev-cycle.bats`, `test/skills/code-review-factcheck-replication.bats` (plus 7 paths under `docs/`, which the image does not carry).

**Where:** on the host, in your claude-workflows checkout at main's tip, then start a new sandbox session. The paste refuses, saying why, if the checkout is not at main's tip or the gate code changed after M:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "7095f4c6267d3d2c42d637fe91ca54c60c1fd9f5:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Send back:** `Q-367: done`.
- **Interim:** the image's gate (cbc30acf) runs; the change only fixes an early exit on large input, which has not happened here.

### Q-368 · move-untracked-fact-check-output
**Needs:** you: terminal · **Opened:** 2026-11-23 · **Status:** OPEN

Move the untracked folder `test/skills/fact-check/output/` out of your main checkout `/workspace`, so the report-findings merge you approved (Q-361 [1]) can land.

**If you say no:** the gate keeps refusing that merge every iteration (it will not overwrite untracked files in the checkout that has main checked out), so the report suites of five skills (business-plan-critique-moat, test-strategy, yglesias-critique, tech-debt-triage and fact-check) stay NOT RUN in every health check.

- **Why it's yours:** the folder holds files no commit has: the fact-check reports from the Q-332 host run, which you then dropped (Q-332: drop). The cycle never deletes or moves your untracked files.
- **Read:** the brief `docs/working/briefs/2026-11-20-report-findings-f8-f12.md`; the refusal, quoted on the `7.` lines of `docs/working/cycles/cycle-2026-11-21.md` and today's record: `the worktree with the default branch checked out holds an untracked or ignored test/skills/fact-check/output/tc-1.5-comparisons.md.report.md, a path the merge adds`.

This moves the folder aside, keeping every file, to `/workspace/.worktrees/fact-check-output-2026-11-23`, which git ignores (delete it there yourself once you are sure you do not want it). Run it in a sandbox session (type `!` before it), or on the host with your checkout's path in place of `/workspace`:

```
mv /workspace/test/skills/fact-check/output /workspace/.worktrees/fact-check-output-2026-11-23
```

- **Send back:** `Q-368: done`; the next iteration retries the approved merge (Q-361) at once.
- **Interim:** the approved merge is retried each iteration and refused; nothing else waits.


