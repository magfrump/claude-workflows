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
| [Q-384](#q-384--review-policy-after-measurement) | you: judgment | The measurement you asked for is done: a full code-review pass cost 8.5 times what one reviewer cost and fo... | 2026-11-26 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-374](#q-374--image-lag) | you: terminal | Install the release that carries the four changes you approved: the board's HTML page (`board.sh html`, Q-3... | 2026-11-24 |
<!-- index:end -->

## Open

### Q-384 · review-policy-after-measurement
**Needs:** you: judgment · **Opened:** 2026-11-26 · **Status:** OPEN

The measurement you asked for is done: a full code-review pass cost 8.5 times what one reviewer cost and found as many defects, though not the same ones. Restore the policy, make the lighter review the rule, or hold?

**If you say no:** nothing changes. Build loops keep reviewing with one hand-briefed reviewer per pass, below the policy on record, and each merge entry keeps saying in one line how its unit was reviewed.

- **Why it's yours:** it is your policy and your tokens, and you asked for this number before choosing (your answer `[4]` to Q-377, the archived entry on build loops reviewing below the recorded policy).
- **What ran:** both sides read the same change, the board's `answer-file` command as it stood before its first review on 2026-11-24. One side was one reviewer given the loop's original brief word for word. The other was one full pass of the code-review skill: three fact-check runs (agents that check comments and docs against the code), four critics (security, performance, API consistency, architecture), and a last stage that checks the critics' own claims.
- **Cost:** the full pass spent 1,267,118 tokens over 8 agents. One reviewer spent 148,954 today, and 113,709 when the loop ran it on 2026-11-24.
- **What each found:** both sides found the one defect the loop fixed before merge; both briefs pointed at its code, so that one shows little. Three more defects are on main today that the review before merge let through; I re-ran each. Today's one reviewer found two of them: a typo'd answer dropped with nothing printed, and an answer written to the wrong project under a mistyped header. The full pass found the first of those and a third: text from a registered repo can end up written as your answer. It missed the mistyped header. It also produced nine rows on comments and docs that no longer match the code (a one-reviewer run raised five of them too), and one on design.
- **How far to trust it:** this is one change and one run of each side, so it is a price and an example, not a rate. Today's reviewer ran on Fable 5.2 and the loop's on Opus 5.5, so the newer model may be why today's found more. Two cautions on the full pass's side. Its typo finding came from one of its three fact-check runs. Its third finding came from a step I added: the security critic had named the path as untested, and I sent it to the last stage to be run, which the skill does not ask for.
- **None of the three defects has reached your host:** `answer-file` ships in the release that Q-374 (the open entry asking you to install it) is waiting on. Fixing them is on the roadmap as agent work.
- **Read:** `runs/review-arms/q377-2026-11-25/results.md`, the short answer and then section 3 (the table of defects, side by side).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Restore the policy** | The build loop's instructions name the code-review skill for every pass, and each merge entry shows the fact-check runs per pass | One merge to approve. About 1.3M tokens for a full pass where a one-reviewer pass is about 0.15M; a whole loop on this unit would have come near 2M against the 0.31M it spent (arithmetic from the one pass, not measured) | Tokens go on passes that, on this change, found no more defects than one reviewer did |
| **[2] Make the lighter review the rule** | The review workflow says a small unit may be reviewed by one reviewer per pass, and says what that reviewer's brief must carry | One merge to approve | Small units never get the critics. On this change the security critic, with the last stage, is what found the path from repo text to your answer |
| **[3] Hold** | Nothing changes: practice stays as it is, below the policy on record | None | The record and the practice keep disagreeing, so a "rubric clean" line keeps meaning one reader's pass |

- **My read: [2].** On this change the full pass bought documentation rows and one security path for 8.5 times the tokens, and missed a defect the single reviewer found. The security path is the part worth keeping, and it can be kept cheaply: the brief for [2] can require the reviewer's brief to carry the threat-model lines the security critic was given. If one change is too little to decide on, [3] costs nothing and a second change would cost about 1.4M tokens to measure.
- **Blocks:** nothing.
- **Interim:** [3]. Practice stays as it is, and each merge entry says how its unit was reviewed.
- **If the answer differs:** nothing is redone. [1] and [2] each become one build brief; the goal and paths for both are in the last section of `docs/working/research-2026-11-25-fact-check-policy-practice.md` (the earlier count of how the last ten merges were reviewed).

### Q-374 · image-lag
**Needs:** you: terminal · **Opened:** 2026-11-24 · **Status:** OPEN

Install the release that carries the four changes you approved: the board's HTML page (`board.sh html`, Q-372), its answers file (`board.sh answer-file`, Q-375), the fix that makes `answer` print the text to paste when it stops early (Q-378), and the dev-cycle skill fixes (Q-383).

**If you say no:** sessions keep running the image built from main c7ad320b (the release you installed for Q-367). The board in the image stays text-only, with no `html` or `answer-file` command, and the dev cycle keeps running the skill as it was. Nothing else waits on it.

- **Why it's yours:** the release runs on your host machine, not in a sandbox session.
- **C (the image's commit):** c7ad320b6c4b5af2cf2ebafcad4199e4a1ce1399 · **M (main):** 8a9f9a840b7f6cda191b366444c189a2363d58bc
- **Merged without your review:**
  - fb75ff9e "Merge branch 'fix/restamp-test-strategy-reports' (build-loop self-merge)": one line changed in each of five report stamp files of the `test-strategy` skill's tests (the harness hash), so the health check stops printing 24 stale-report warnings on every run. No report was regenerated and no code changed; the image carries no `test/` file a session runs as a gate.
  - 61041892 "Merge branch 'docs/roadmap-ideas-audit' (build-loop self-merge)": one research doc under `docs/` (the audit of the roadmap's Ideas behind Q-376) and its brief's status line. The image carries none of `docs/`.
  - e80b11b7 "Merge branch 'docs/fact-check-policy-practice' (build-loop self-merge)": one research doc under `docs/` (the count of fact-check runs behind Q-377) and its brief's status line.
  - 41b33eba "Merge branch 'docs/guides-pasted-examples' (build-loop self-merge)": seven guides under `guides/`, which the image does carry and sessions in every repo read. In 17 example blocks the note that followed a command is now a `#` line above it or a sentence beside the block (33 notes; no command changed), and three sentences are added: `guides/cc-isolated-usage.md` on what to copy, `guides/validation-gates.md` on the three git variables the commit helper drops, and `guides/parallel-sessions.md` on the cycle picking up a brief written by hand. Reviewed in three passes by the loop's own reviewers (its record: `docs/reviews/code-review-rubric-2026-11-25-guides-pasted-examples.md`, no blocking finding). To see it: `git diff bdbefc62 41b33eba -- guides/`.
  - 42e61464 "Merge branch 'test/live-verify-gate-outside-repo' (build-loop self-merge)": ten new test cases in `test/hooks/live-verify-gate.bats` and no change to the hook. The image carries no `test/` file. What the cases found is Q-379.
  - 11202839 "Merge branch 'test/hook-tests-that-cannot-fail' (build-loop self-merge)": five files under `test/hooks/` and no change to any hook. Three test defects are fixed (a variable set for the wrong side of a pipe; a skip on a missing repo file; cases that failed with a blank in the temp path), and a new helper keeps the caller's git settings out of three suites. The image carries no `test/` file.
  - 044545c3 "Merge branch 'test/guides-paste-check' (build-loop self-merge)": four guides under `guides/`, which the image carries, and a new test. In three guides a comment line that broke a pasted block is moved or reworded (`guides/bare-host-hook-wiring.md`, `guides/claude-config-security-checkup.md`, `guides/skill-trigger-guide.md`; no command changed), and `guides/README.md` gains one sentence naming the test. The test (`test/guides-paste-check.bats`, not in the image) pastes every guide's shell block into a restricted zsh. Its loop's third review pass was not clean, and the fixes for it were tested but not reviewed again. To see the guide changes: `git diff 04cfc389 044545c3 -- guides/`.
  - 9a4e67d8 "Merge branch 'docs/rerun-040-asks-research' (build-loop self-merge)": one research doc under `docs/` (the rerun on how many asks reach you; it found no change is needed) and its brief's status line.
- **What changes for you:**
  - 8d89a32b "Merge branch 'feat/board-html' (build-loop approved merge)": `board.sh html [OUT]` writes a static, read-only HTML page of the cross-project board (Waiting on you, Playable, Active, Parked), with no JavaScript and no external resources.
  - 33abb585 "Merge branch 'feat/board-answer-file' (build-loop approved merge)": `board.sh answer-file FILE [--dry-run]` answers questions across all projects from one saved board listing, through the existing `answer` checks.
  - dcb63ad5 "Merge branch 'fix/board-answer-paste-on-early-stop' (build-loop approved merge)": `board.sh answer` and `answer-file` now print `NOT WRITTEN to PROJECT: REASON` and the line to paste on every stop before your answer is written, also when one of their own commands fails. Two cases now exit 2, "refused before reading any repo": no temp directory, and a registry file that cannot be read.
  - 8a9f9a84 "Merge branch 'feat/dev-cycle-owner-facing-fixes' (build-loop approved merge)": the dev-cycle skill gains a "How it was reviewed" line in every merge entry, one list of what waits for a release (a line "At the next release:" in each open watch, shown above this entry's paste), small Ideas attached to the brief they ride with, and one sentence on writing a terminal entry by hand when a merge is refused for files in the main checkout. This is the gate's own instructions, so it is the one change here that alters how the cycle itself behaves after the install.
  - The three board changes put files under `scripts/lib/`, which the gate counts as its own code by path, so the image counted as behind even before the skill changed.
- **Routine merges:** 37 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' c7ad320b6c4b5af2cf2ebafcad4199e4a1ce1399..8a9f9a840b7f6cda191b366444c189a2363d58bc`
- **Paths changed outside `docs/`:** `guides/README.md`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/claude-config-security-checkup.md`, `guides/cross-project-board.md`, `guides/devcontainer-setup.md`, `guides/harness-feedback.md`, `guides/parallel-sessions.md`, `guides/skill-trigger-guide.md`, `guides/test-hermeticity.md`, `guides/validation-gates.md`, `scripts/board.sh`, `scripts/lib/board-answer-file.sh`, `scripts/lib/board-answer.sh`, `scripts/lib/board-collect.sh`, `scripts/lib/board-html.py`, `skills/dev-cycle/SKILL.md`, `test/guides-paste-check.bats`, `test/guides-paste-check.py`, `test/hooks/guard-trusted-writes.bats`, `test/hooks/hermetic-git.bash`, `test/hooks/hermetic-git.bats`, `test/hooks/live-verify-gate.bats`, `test/hooks/log-usage.bats`, `test/scripts/board.bats`, `test/scripts/build-loop-orchestrator.bats`, `test/skills/test-strategy/output/tc-ts1-installment-split.py.stamp`, `test/skills/test-strategy/output/tc-ts2-webhook-client.go.stamp`, `test/skills/test-strategy/output/tc-ts3-nightly-export-schedule.py.stamp`, `test/skills/test-strategy/output/tc-ts4-token-cache.ts.stamp`, `test/skills/test-strategy/output/tc-ts5-order-sync.py.stamp` (and 45 under `docs/`, which the image does not carry).

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "8a9f9a840b7f6cda191b366444c189a2363d58bc:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Blocks:** nothing.
- **Interim:** the image's gate (main c7ad320b) runs; it holds every gate script main has; what it lacks is the board's library files and the dev-cycle skill's new text.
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

