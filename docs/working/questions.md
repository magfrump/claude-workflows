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
| [Q-572](#q-572--settings-file-later-no-wording) | you: judgment | May I add two sentences to your dev-cycle settings file, so that it says how to take back a go? | 2026-12-29 |
| [Q-566](#q-566--image-lag) | you: terminal | Install the release that carries the launcher's fixed memory review and the four builds you approved today? | 2026-12-29 |
<!-- index:end -->

## Open

### Q-572 · settings-file-later-no-wording
**Needs:** you: judgment · **Opened:** 2026-12-29 · **Status:** OPEN

May I add two sentences to your dev-cycle settings file, so that it says how to take back a go?

**If you say no:** nothing breaks. `docs/dev-cycle.md` keeps saying less than the dev cycle now does: it does not say that a "no" written only in a file leaves a running build going.

You are asked because `docs/dev-cycle.md` is yours, and no build or cycle may change it. The rule itself is the one you approved in Q-571 (a later "no" stops a build and its merge).

- **First change,** in the **Slots** paragraph. Now: "and `[3] hold` sets it aside for the next work until you answer `[1]`." Then: "and `[3] hold` sets it aside for the next work until you answer `[1]` in session. To change an answer you already gave, say the new one in session, and change any answers-file line that still says the old one: a new number in a file alone does not stop a loop that is running."
- **Second change,** right after it: "If a loop turns up a substantial surprise, you are asked again (`reapprove-N-STEM`), or get a merge entry when the work is finished." A substantial surprise is a build that would give you something else than you approved, or much more work.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] add both** (recommended) | Answer in session, and I commit exactly these sentences for you | This answer | One revert takes them out |
| **[2] leave the file** | The rule stands in the dev cycle's instructions only | None | You look up how to stop a build in your settings file and do not find it |

The priority levels, whose build starts now, may later replace the go questions, and then this paragraph changes again.

- **Read:** `docs/dev-cycle.md`, the paragraph "Slots".
- **Blocks:** nothing.
- **Interim:** the file stays as it is.
- **If the answer differs:** nothing has to be redone.

### Q-566 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-29 · **Status:** OPEN

Install the release that carries the launcher's fixed memory review and the four builds you approved today?

**If you say no:** nothing breaks. The image keeps the old launcher and the old copies of the four changes, so a large change to saved memory can still pass the launcher's review without you seeing all of it.

**A good moment to install.** Not yet: the full check is running on this state, and the build of the priority levels (Q-570 [1]), a large one, runs in this sandbox. Whether an install or a new sandbox would disturb a running build has not been checked, so a moment with none running is best. Nothing here is urgent.

- C (the image): `e14b31f89d6d2b4da56ea9ae1efcf8e0cf2a06b2`; M (main): `c6dbf7bdf60ed6f87b2f36e9133050fbed1aa921`
- **Not fully checked yet:** the full check (every test and lint in the repo) last passed on `74f722d0`: 3,112 tests, no failure. One merge came after it, `d5579a6d`. It is running now on `c6dbf7bd`, the state this entry installs, and today's cycle record will give the result. It cannot build the image, so the install is the first test of that.
- **Merged without your review:**
  - `133abcee Merge branch 'fix/memory-review-hidden-text' (build-loop self-merge)`: the launcher's memory review shows text that a session tried to hide, keeps exactly what it showed, and moves notes over 500,000 bytes, or over 5,000 files and folders, aside unread. It changes the same program on your host as `9eefdc89` below. It has not been run live. What it does not stop: a program left running in the sandbox could swap a folder for a link while the notes are read, so that a file of yours from the host shows up in the review. If a review ever shows text you know from your own files, answer `d`.
  - `1e21e012 Merge branch 'research/fact-check-replicates-yield' (build-loop self-merge)`: a count of what repeated fact-checks find. Documents only.
  - `9eefdc89 Merge branch 'fix/memory-review-large-diff' (build-loop self-merge)`: when a session ends, the launcher shows what changed in its saved memory and asks whether to keep it. A large change is now shown whole, and a discard empties the folder in place, so a container that is still running loses the text too. With `133abcee`, the only change here to a program that runs on your host.
  - `92a5c462 Merge branch 'test/no-early-exit-pipes' (build-loop self-merge)`: a test that failed at random no longer does. Tests and records only.
  - `1bbcbbea Merge branch 'test/restamp-reports-no-workflow-arm' (build-loop self-merge)`: new stamps on saved test reports, and one test. Nothing that a session loads.
  - `629e70c1 Merge branch 'review/post-hoc-2026-12-28-merges' (build-loop self-merge)`: the review of your four merges of 2026-12-28 and 29. Documents only.
- **What changes for you:**
  - `d5579a6d` (Q-571 [1]): your answers are read before every build start and every merge, so a later "no" stops both, wherever you give it. To stop a build that is already running, say it in session.
  - `133abcee`: `guides/cc-isolated-usage.md` has a section, "The memory review", on what each answer does and what to do when a review is cut or refused.
  - `bd4242ec` (Q-565 [1]): asking for the next question number can no longer run a command hidden in a heading, and the weekly count shows your "start this build?" questions in a row of their own.
  - `faf93c5c` (Q-562 [1]): the token figures in those questions cover every run of a build, and builds that end after their session closed are counted.
  - `0dcb7a3d` (Q-561 [1]): a review log saved as a `.md` file no longer turns the smaller review for text-only changes into a full one.
- Routine: 58 other landings: cycle records, your answers, and your own edits (four build slots at `9085fabc`, the direction notes at `113b0d3c`).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' e14b31f89d6d..c6dbf7bdf60ed6f87b2f36e9133050fbed1aa921`
- Paths changed outside `docs/`: `devcontainer-config/cc-isolated.sh`, `guides/cc-isolated-usage.md`, `scripts/loop-spend.py`, `scripts/questions.sh`, `skills/code-review/SKILL.md`, `skills/dev-cycle/SKILL.md`, `workflows/review-fix-loop.md`; under `test/`: 181 paths; under `docs/`: 105 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: this release changes `devcontainer-config/`, so it does re-bless (the installer records the sandbox's settings as reviewed). Right after the install and before anything else, send back three lines: the bless output's `Verified live:` and `Next:` lines, and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the install, in a repository whose saved memory you do not mind testing on: start `cc-isolated`, type `! echo test > /claude-memory/zz-test.md` in the session, exit, and answer `d` (discard) when the launcher shows the change. Start `cc-isolated` again and type `! ls /claude-memory; echo test > /claude-memory/zz-two.md`, then exit. Say whether `zz-test.md` was gone from the list with your other memory files still there, and whether the launcher then showed `zz-two.md` as a change (answer `d` again). (for watch Q-564, which waits to see that a discard in the launcher's memory review also clears what a running container sees)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/cc-mod-check.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "c6dbf7bdf60ed6f87b2f36e9133050fbed1aa921:$p")"; then n=$((n+1)); else echo "release refused: $p changed after c6dbf7bdf60ed6f87b2f36e9133050fbed1aa921: run the dev cycle for a new paste"; fi; done; case "$n" in 12) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 12 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

