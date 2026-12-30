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
| [Q-567](#q-567--approve-2026-12-29-skill-read-back-hook) | you: judgment | Start a build that adds a hook to remind the dev cycle to reread its instructions after its conversation is... | 2026-12-29 |
| [Q-566](#q-566--image-lag) | you: terminal | Install the release that carries the launcher's fixed memory review and the three builds you approved today? | 2026-12-29 |
<!-- index:end -->

## Open

### Q-567 · approve-2026-12-29-skill-read-back-hook
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Start a build that adds a hook to remind the dev cycle to reread its instructions after its conversation is summarized?

**If you say no:** nothing starts, and the cycle keeps relying on itself to notice. A [2] or a [3] frees one of the four build slots for other work. With no answer this keeps its slot.

When a long session fills up, Claude Code replaces it with a summary, and most of the dev cycle's instructions drop out. A rule from 2026-12-24 tells the cycle to read them back first. Today it failed once: after a summary, I landed two passes, started the build you had approved and made your three approved merges, and only then read them, about eight minutes in. I see nothing that went wrong, but those are the steps where a forgotten rule matters most.

- **What it changes for you:** nothing you see. Right after a summary, a small script tells the session which file to read. It prints nothing in sessions that do not run the dev cycle, and it cannot block one.
- **Why a hook:** the test for the rule was six clean read-backs in a row, with a hook as the next step if it failed (watch Q-530, now closed). One of the first four was not clean.
- **What is not known:** how much text a hook may add after a summary. The build measures that first, and may end with a one-line pointer.
- **How it lands:** on its own, without a second question. You get it with a later image install.

**Size:** medium: one short script, its wiring and tests, after a measurement. The one finished build called medium used 7.36M weighted tokens; the seven builds of 2026-12-29 ran from 1.82M to 10.18M (figures for comparing builds, not your plan's usage).

- **Read:** the brief, `docs/working/briefs/2026-12-29-skill-read-back-hook.md`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] go** | The build starts in the next cycle, or at once if you answer in session, and merges by itself when it is done | The tokens of one medium build | Tokens go on a slip that cost nothing so far; the change can be reverted in one step |
| **[2] drop** | The written rule stays the only safeguard | None | A later cycle merges or files something against a rule it no longer has in view |
| **[3] hold** | Worth doing, but not now. The next piece of work is offered instead, and a later [1] in session starts this one | None now | As [2], until you say go |

- **Blocks:** the roadmap's In flight item "a hook puts the dev cycle's instructions back in view after a summary".
- **Interim:** nothing is started; the cycle rereads its instructions by the written rule.
- **If the answer differs:** nothing has to be redone.

### Q-566 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-29 · **Status:** OPEN

Install the release that carries the launcher's fixed memory review and the three builds you approved today?

**If you say no:** nothing breaks. The image keeps the old launcher and the old copies of the three changes, so a large change to saved memory can still pass the launcher's review without you seeing all of it.

**A good moment to install.** Not yet: a build is running in this sandbox (`2026-12-29-memory-review-hidden-text`, the next fix to that same review), and the full check has not run on today's three merges. Once both are done, the cycle rewrites this entry, and one install can carry everything.

- C (the image): `e14b31f89d6d2b4da56ea9ae1efcf8e0cf2a06b2`; M (main): `27ca0bf5f7eed3a430f7933d2feb44226cff5537`
- **Checked so far:** the full check (every test and lint in the repo) last passed on `67b5d795`, with 3,090 tests and no failure. That covers the launcher's change. The three merges you approved came after it. The check of `27ca0bf5`, which holds them, is running; the record of 2026-12-29 (`docs/working/cycles/cycle-2026-12-29.md`) will give its result.
- **Merged without your review:**
  - `9eefdc89 Merge branch 'fix/memory-review-large-diff' (build-loop self-merge)`: when a session ends, the launcher shows what changed in its saved memory and asks whether to keep it. A large change is now shown whole, and a discard empties the folder in place, so a container that is still running loses the text too. The only change here to a program that runs on your host.
  - `92a5c462 Merge branch 'test/no-early-exit-pipes' (build-loop self-merge)`: a test that failed at random no longer does. Tests and records only.
  - `1bbcbbea Merge branch 'test/restamp-reports-no-workflow-arm' (build-loop self-merge)`: new stamps on saved test reports, and one test. Nothing that a session loads.
  - `629e70c1 Merge branch 'review/post-hoc-2026-12-28-merges' (build-loop self-merge)`: the review of your four merges of 2026-12-28 and 29. Documents only.
- **What changes for you:**
  - `bd4242ec` (Q-565 [1]): asking for the next question number can no longer run a command hidden in a heading, and the weekly count shows your "start this build?" questions in a row of their own.
  - `faf93c5c` (Q-562 [1]): the token figures in those questions cover every run of a build, and builds that end after their session closed are counted.
  - `0dcb7a3d` (Q-561 [1]): a review log saved as a `.md` file no longer turns the smaller review for text-only changes into a full one.
- Routine: 41 other landings: cycle records, your answers, and your own edits (four build slots at `9085fabc`, the direction notes at `113b0d3c`).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' e14b31f89d6d..27ca0bf5f7eed3a430f7933d2feb44226cff5537`
- Paths changed outside `docs/`: `devcontainer-config/cc-isolated.sh`, `scripts/loop-spend.py`, `scripts/questions.sh`, `skills/code-review/SKILL.md`, `skills/dev-cycle/SKILL.md`, `workflows/review-fix-loop.md`; under `test/`: 181 paths; under `docs/`: 81 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: this release changes `devcontainer-config/`, so it does re-bless (the installer records the sandbox's settings as reviewed). Right after the install and before anything else, send back three lines: the bless output's `Verified live:` and `Next:` lines, and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the install, in a repository whose saved memory you do not mind testing on: start `cc-isolated`, type `! echo test > /claude-memory/zz-test.md` in the session, exit, and answer `d` (discard) when the launcher shows the change. Start `cc-isolated` again and type `! ls /claude-memory; echo test > /claude-memory/zz-two.md`, then exit. Say whether `zz-test.md` was gone from the list with your other memory files still there, and whether the launcher then showed `zz-two.md` as a change (answer `d` again). (for watch Q-564, which waits to see that a discard in the launcher's memory review also clears what a running container sees)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/cc-mod-check.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "27ca0bf5f7eed3a430f7933d2feb44226cff5537:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 27ca0bf5f7eed3a430f7933d2feb44226cff5537: run the dev cycle for a new paste"; fi; done; case "$n" in 12) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 12 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

