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
| [Q-568](#q-568--stopped-2026-12-29-skill-read-back-hook-1) | you: judgment | Brief 2026-12-29-skill-read-back-hook's build loop stopped: the failure you approved it for did not happen.... | 2026-12-29 |
| [Q-566](#q-566--image-lag) | you: terminal | Install the release that carries the launcher's fixed memory review and the three builds you approved today? | 2026-12-29 |
<!-- index:end -->

## Open

### Q-568 · stopped-2026-12-29-skill-read-back-hook-1
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

Brief 2026-12-29-skill-read-back-hook's build loop stopped: the failure you approved it for did not happen. Drop the build, or have it built anyway?

**If you say no:** nothing is built and nothing breaks. The brief stays open until you answer, but it takes no build slot.

> Reason: brief looks wrong: the read-back rule did not fail; that summary took effect at 03:27:10, read 6 s later

This build was to add a small script that tells the dev cycle to reread its instructions after its conversation is summarized. You said go in Q-567 ("Start a build that adds a hook to remind the dev cycle to reread its instructions", `docs/working/questions-archive.md`). My question there said that the written rule "failed once": that I had worked for eight minutes after a summary, your three merges included, before I read my instructions back. **That was wrong, and the mistake was mine.**

- **What happened:** Claude Code wrote that summary at 03:20 UTC but put it in place only at 03:27:10. The landed passes, the build start and your merges all came before that, with my full instructions still in view. I read the missing part back six seconds after it took effect.
- **Why I got it wrong:** the summary kept the last eight minutes of messages and placed them below its own text, so it looked as if that work had come after it.
- **What I checked:** the session's own log, not only the build's word. The conversation held between 320,000 and 358,000 tokens through that work and dropped to 127,000 only after 03:27:10.
- **Where the rule stands:** all four summaries so far were read back whole within seconds. The test asks for six in a row, so it is open again (watch Q-530). If it fails, the hook comes back to you as a new question.
- **Spent on this build:** 0.41M weighted tokens (a figure for comparing builds, not your plan's usage). It wrote no code.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] build it anyway** | The build runs again and adds the hook as a second safeguard for a rule that has not failed so far | The tokens of one medium build | A script to maintain that repeats what the cycle already does |
| **[2] drop** (recommended) | The brief closes. The written rule goes on, and the watch goes on counting | None | If the rule fails later, some work is done without the instructions in view before the watch shows it |

- **Read:** `docs/working/research-2026-12-29-skill-read-back-hook.md` on branch `feat/skill-read-back-hook`, "What is true".
- **Blocks:** the roadmap's In flight item "a hook puts the dev cycle's instructions back in view after a summary".
- **Interim:** nothing is started; the cycle rereads its instructions by the written rule.
- **If the answer differs:** nothing has to be redone.

What the build wrote in its marker (its handoff note):

> The brief builds a hook because the dev-cycle skill's own rule (read the skill back after a summary) is said to have failed once.
> It did not. Claude Code wrote that summary early, at 03:20:20 UTC on 2026-12-30, and applied it at 03:27:10.
> Until then the whole conversation was in view: its size rose from 322,581 to 357,903 tokens with no drop.
> The two landed passes, the build start and the three merges all came before 03:27:10.
> At 03:27:16 the session read lines 687 to 1725 of the skill, the whole missing part.
> The summary kept the last eight minutes of messages after its own text, which makes that work look as if it followed the summary.
>
> Evidence, with log line numbers: docs/working/research-2026-12-29-skill-read-back-hook.md, "What is true".
>
> By the time each summary took effect, four of four were read back whole at once.
> So the watch on the rule (Q-530, whose bar is six in a row) looks open again, not failed.
> The owner's go for this build (Q-567) was given on the statement that the rule had failed once.
>
> No code was written, and the brief's Status line is still open.
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaHz1eGvE5rabdvjbce

### Q-566 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-29 · **Status:** OPEN

Install the release that carries the launcher's fixed memory review and the three builds you approved today?

**If you say no:** nothing breaks. The image keeps the old launcher and the old copies of the three changes, so a large change to saved memory can still pass the launcher's review without you seeing all of it.

**A good moment to install.** Not yet: two builds are running in this sandbox or about to. `2026-12-29-memory-review-hidden-text` is the next fix to that same review, and worth waiting for. `2026-12-29-later-no-stops-build` makes a later "no" from you stop a build and its merge; it comes to you for approval first. Whether an install or a new sandbox would disturb a running build has not been checked, so a moment with none running is best. The cycle rewrites this entry as they end.

- C (the image): `e14b31f89d6d2b4da56ea9ae1efcf8e0cf2a06b2`; M (main): `a48cd9367cdbbeb323fefb8df922540ba6dba6df`
- **Fully checked:** the full check (every test and lint in the repo) passed on `27ca0bf5`: 3,099 tests, no failure. Only cycle records have landed since, up to the state this entry installs. It cannot build the image, so the install is the first test of that.
- **Merged without your review:**
  - `9eefdc89 Merge branch 'fix/memory-review-large-diff' (build-loop self-merge)`: when a session ends, the launcher shows what changed in its saved memory and asks whether to keep it. A large change is now shown whole, and a discard empties the folder in place, so a container that is still running loses the text too. The only change here to a program that runs on your host.
  - `92a5c462 Merge branch 'test/no-early-exit-pipes' (build-loop self-merge)`: a test that failed at random no longer does. Tests and records only.
  - `1bbcbbea Merge branch 'test/restamp-reports-no-workflow-arm' (build-loop self-merge)`: new stamps on saved test reports, and one test. Nothing that a session loads.
  - `629e70c1 Merge branch 'review/post-hoc-2026-12-28-merges' (build-loop self-merge)`: the review of your four merges of 2026-12-28 and 29. Documents only.
- **What changes for you:**
  - `bd4242ec` (Q-565 [1]): asking for the next question number can no longer run a command hidden in a heading, and the weekly count shows your "start this build?" questions in a row of their own.
  - `faf93c5c` (Q-562 [1]): the token figures in those questions cover every run of a build, and builds that end after their session closed are counted.
  - `0dcb7a3d` (Q-561 [1]): a review log saved as a `.md` file no longer turns the smaller review for text-only changes into a full one.
- Routine: 46 other landings: cycle records, your answers, and your own edits (four build slots at `9085fabc`, the direction notes at `113b0d3c`).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' e14b31f89d6d..a48cd9367cdbbeb323fefb8df922540ba6dba6df`
- Paths changed outside `docs/`: `devcontainer-config/cc-isolated.sh`, `scripts/loop-spend.py`, `scripts/questions.sh`, `skills/code-review/SKILL.md`, `skills/dev-cycle/SKILL.md`, `workflows/review-fix-loop.md`; under `test/`: 181 paths; under `docs/`: 82 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: this release changes `devcontainer-config/`, so it does re-bless (the installer records the sandbox's settings as reviewed). Right after the install and before anything else, send back three lines: the bless output's `Verified live:` and `Next:` lines, and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the install, in a repository whose saved memory you do not mind testing on: start `cc-isolated`, type `! echo test > /claude-memory/zz-test.md` in the session, exit, and answer `d` (discard) when the launcher shows the change. Start `cc-isolated` again and type `! ls /claude-memory; echo test > /claude-memory/zz-two.md`, then exit. Say whether `zz-test.md` was gone from the list with your other memory files still there, and whether the launcher then showed `zz-two.md` as a change (answer `d` again). (for watch Q-564, which waits to see that a discard in the launcher's memory review also clears what a running container sees)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/cc-mod-check.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "a48cd9367cdbbeb323fefb8df922540ba6dba6df:$p")"; then n=$((n+1)); else echo "release refused: $p changed after a48cd9367cdbbeb323fefb8df922540ba6dba6df: run the dev cycle for a new paste"; fi; done; case "$n" in 12) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 12 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

