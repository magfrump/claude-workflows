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
| [Q-374](#q-374--image-lag) | you: terminal | Install the release that carries the five changes you approved: the board's HTML page (`board.sh html`, Q-3... | 2026-11-24 |
<!-- index:end -->

## Open

### Q-374 · image-lag
**Needs:** you: terminal · **Opened:** 2026-11-24 · **Status:** OPEN

Install the release that carries the five changes you approved: the board's HTML page (`board.sh html`, Q-372), its answers file (`board.sh answer-file`, Q-375), the fix that makes `answer` print the text to paste when it stops early (Q-378), the dev-cycle skill fixes (Q-383), and the fixes from the board's full review-fix loop (Q-386).

**If you say no:** sessions keep running the image built from main c7ad320b (the release you installed for Q-367). The board in the image stays text-only, with no `html` or `answer-file` command, and the dev cycle keeps running the skill as it was. Nothing else waits on it.

- **Why it's yours:** the release runs on your host machine, not in a sandbox session.
- **C (the image's commit):** c7ad320b6c4b5af2cf2ebafcad4199e4a1ce1399 · **M (main):** e28999d58b7435064c9c97ce21470ed156d413fb
- **Merged without your review:**
  - fb75ff9e "Merge branch 'fix/restamp-test-strategy-reports' (build-loop self-merge)": one line changed in each of five report stamp files of the `test-strategy` skill's tests (the harness hash), so the health check stops printing 24 stale-report warnings on every run. No report was regenerated and no code changed; the image carries no `test/` file a session runs as a gate.
  - 61041892 "Merge branch 'docs/roadmap-ideas-audit' (build-loop self-merge)": one research doc under `docs/` (the audit of the roadmap's Ideas behind Q-376) and its brief's status line. The image carries none of `docs/`.
  - e80b11b7 "Merge branch 'docs/fact-check-policy-practice' (build-loop self-merge)": one research doc under `docs/` (the count of fact-check runs behind Q-377) and its brief's status line.
  - 41b33eba "Merge branch 'docs/guides-pasted-examples' (build-loop self-merge)": seven guides under `guides/`, which the image does carry and sessions in every repo read. In 17 example blocks the note that followed a command is now a `#` line above it or a sentence beside the block (33 notes; no command changed), and three sentences are added: `guides/cc-isolated-usage.md` on what to copy, `guides/validation-gates.md` on the three git variables the commit helper drops, and `guides/parallel-sessions.md` on the cycle picking up a brief written by hand. Reviewed in three passes by the loop's own reviewers (its record: `docs/reviews/code-review-rubric-2026-11-25-guides-pasted-examples.md`, no blocking finding). To see it: `git diff bdbefc62 41b33eba -- guides/`.
  - 42e61464 "Merge branch 'test/live-verify-gate-outside-repo' (build-loop self-merge)": ten new test cases in `test/hooks/live-verify-gate.bats` and no change to the hook. The image carries no `test/` file. What the cases found is Q-379.
  - 11202839 "Merge branch 'test/hook-tests-that-cannot-fail' (build-loop self-merge)": five files under `test/hooks/` and no change to any hook. Three test defects are fixed (a variable set for the wrong side of a pipe; a skip on a missing repo file; cases that failed with a blank in the temp path), and a new helper keeps the caller's git settings out of three suites. The image carries no `test/` file.
  - 044545c3 "Merge branch 'test/guides-paste-check' (build-loop self-merge)": four guides under `guides/`, which the image carries, and a new test. In three guides a comment line that broke a pasted block is moved or reworded (`guides/bare-host-hook-wiring.md`, `guides/claude-config-security-checkup.md`, `guides/skill-trigger-guide.md`; no command changed), and `guides/README.md` gains one sentence naming the test. The test (`test/guides-paste-check.bats`, not in the image) pastes every guide's shell block into a restricted zsh. Its loop's third review pass was not clean, and the fixes for it were tested but not reviewed again. To see the guide changes: `git diff 04cfc389 044545c3 -- guides/`.
  - 9a4e67d8 "Merge branch 'docs/rerun-040-asks-research' (build-loop self-merge)": one research doc under `docs/` (the rerun on how many asks reach you; it found no change is needed) and its brief's status line.
  - f0726391 "Merge branch 'feat/live-verify-trailer-scan' (build-loop self-merge)": a new read-only script, `scripts/live-verify-trailer-scan.sh`, which the image carries, its test (not in the image) and one paragraph in `guides/devcontainer-setup.md`. The script lists commits on main that change a file the live-verify hook gates and carry no trailer; only the dev cycle runs it, as the check of watch Q-387 (the watch you asked for in Q-379, in `docs/working/watching.md`). No hook and no gate code changes. Reviewed in three code-review skill passes (1, 1 and 3 fact-check runs); the last found one blocking fault in how the script reads the hook's patterns, fixed, and a final commit of comment and doc fixes was read by no pass. To see it: `git diff d46a06c3 f0726391 -- scripts guides`.
- **What changes for you:**
  - 8d89a32b "Merge branch 'feat/board-html' (build-loop approved merge)": `board.sh html [OUT]` writes a static, read-only HTML page of the cross-project board (Waiting on you, Playable, Active, Parked), with no JavaScript and no external resources.
  - 33abb585 "Merge branch 'feat/board-answer-file' (build-loop approved merge)": `board.sh answer-file FILE [--dry-run]` answers questions across all projects from one saved board listing, through the existing `answer` checks.
  - dcb63ad5 "Merge branch 'fix/board-answer-paste-on-early-stop' (build-loop approved merge)": `board.sh answer` and `answer-file` now print `NOT WRITTEN to PROJECT: REASON` and the line to paste on every stop before your answer is written, also when one of their own commands fails. Two cases now exit 2, "refused before reading any repo": no temp directory, and a registry file that cannot be read.
  - 8a9f9a84 "Merge branch 'feat/dev-cycle-owner-facing-fixes' (build-loop approved merge)": the dev-cycle skill gains a "How it was reviewed" line in every merge entry, one list of what waits for a release (a line "At the next release:" in each open watch, shown above this entry's paste), small Ideas attached to the brief they ride with, and one sentence on writing a terminal entry by hand when a merge is refused for files in the main checkout. This is the gate's own instructions, so it is the one change here that alters how the cycle itself behaves after the install.
  - The three board changes put files under `scripts/lib/`, which the gate counts as its own code by path, so the image counted as behind even before the skill changed.
  - e28999d5 "Merge branch 'fix/board-review-fix-loop' (build-loop approved merge)": the board's review-fix loop, which you approved in Q-386. It fixes the three defects the review measurement found in `answer-file` and five more the reviews found, so the board this paste installs has them fixed. One behaviour changes on purpose: in an answers file, a line the board cannot read that does not start with `Q-` ends the project above it, and the answers below it are not written until the next header; the run says so on that line. The guide says the rest: `git diff a570195a e28999d5 -- guides/cross-project-board.md`.
  - Not in this paste: the change you approved in Q-385 (build loops run the code-review skill on every pass). The gate refused its merge after the board's landed, because both branches add rows at the end of the same log file (`docs/reviews/override-log.md`). It has gone back to its loop to merge main in, and its new tip will need your answer once more, in a new entry that says what changed. You can install now and again after that, or wait for it; nothing breaks either way.
  - 19650997 "Merge branch 'measure/q377-skill-pass-vs-one-reviewer' (self-merge, research and run records)": merged by hand by a session, with one fact-check run of its write-up and no review of yours. It adds 83 run-record files under `runs/review-arms/q377-2026-11-25/` and three docs; the image carries neither directory.
  - Eight commits made by hand in your sessions on 2026-11-25 and 2026-11-26 record your answers to Q-376 (the 28 roadmap Ideas), Q-377 (measure the review), Q-379 (the live-verify hook) and Q-384 (restore the review policy), and file the roadmap work each calls for. All are under `docs/`; nothing in the image changes.
- **Routine merges:** 51 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' c7ad320b6c4b5af2cf2ebafcad4199e4a1ce1399..e28999d58b7435064c9c97ce21470ed156d413fb`
- **Paths changed outside `docs/`:** `guides/README.md`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/claude-config-security-checkup.md`, `guides/cross-project-board.md`, `guides/devcontainer-setup.md`, `guides/harness-feedback.md`, `guides/parallel-sessions.md`, `guides/skill-trigger-guide.md`, `guides/test-hermeticity.md`, `guides/validation-gates.md`, `scripts/board.sh`, `scripts/lib/board-answer-file.sh`, `scripts/lib/board-answer.sh`, `scripts/lib/board-collect.sh`, `scripts/lib/board-html.py`, `scripts/live-verify-trailer-scan.sh`, `skills/dev-cycle/SKILL.md`, `test/guides-paste-check.bats`, `test/guides-paste-check.py`, `test/hooks/guard-trusted-writes.bats`, `test/hooks/hermetic-git.bash`, `test/hooks/hermetic-git.bats`, `test/hooks/live-verify-gate.bats`, `test/hooks/log-usage.bats`, `test/scripts/board.bats`, `test/scripts/build-loop-orchestrator.bats`, `test/scripts/live-verify-trailer-scan.bats`, `test/skills/test-strategy/output/tc-ts1-installment-split.py.stamp`, `test/skills/test-strategy/output/tc-ts2-webhook-client.go.stamp`, `test/skills/test-strategy/output/tc-ts3-nightly-export-schedule.py.stamp`, `test/skills/test-strategy/output/tc-ts4-token-cache.ts.stamp`, `test/skills/test-strategy/output/tc-ts5-order-sync.py.stamp` (and 83 run-record files under `runs/review-arms/q377-2026-11-25/` and 58 under `docs/`; the image carries neither directory).

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "e28999d58b7435064c9c97ce21470ed156d413fb:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Blocks:** nothing.
- **Interim:** the image's gate (main c7ad320b) runs; it holds every gate script main has; what it lacks is the board's library files, as the review-fix loop left them, and the dev-cycle skill's new text.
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

