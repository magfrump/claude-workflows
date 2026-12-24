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
| [Q-528](#q-528--image-lag) | you: terminal | Install the release that carries the five merges you approved today (Q-522, Q-523, Q-524, Q-526, Q-527)? | 2026-12-24 |
<!-- index:end -->

## Open

### Q-528 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-24 · **Status:** OPEN

Install the release that carries the five merges you approved today (Q-522, Q-523, Q-524, Q-526, Q-527)?

**If you say no:** sessions and the cycle keep running the image built on 2026-12-23. In it, a cycle can go on running with half its instructions after a long conversation is summarized, `echo x >CLAUDE.md` passes the write guard unasked, and a review can follow the copy of its rules in the branch it reviews.

**You can wait with this.** You approved three more changes on 2026-12-24 (Q-532, Q-533, Q-534). They are being merged, and the paste below is then rewritten to cover them: hold this install until that is done.

- C (the image): `09bb6e068d22370a1af5e0b41277464e21595304`; M (main): `20fe7a97866304afeef6de9ca8e415c0eb63aca5`
- **Merged without your review:**
  - `8020f767 Merge branch 'docs/write-guard-write-detection' (build-loop self-merge)`: a study, documents only. It advises against teaching the write guard new kinds of write.
- **What changes for you:**
  - `6b161953` (Q-522 [1]): after a summary, a dev cycle checks that it still has all its instructions, reads the missing part back, and stops if it cannot.
  - `490642fb` (Q-523 [1]): a change to `scripts/cc-mod-check.sh` (the check that Claude Code refuses planted plugins) now always comes to you. The paste below makes 12 checks where the last one made 11.
  - `2f5d571a` (Q-524 [1]): in a session that has fetched a web page, `>CLAUDE.md` with no space is treated like `> CLAUDE.md`: you are asked, and a background agent is refused.
  - `9482d577` (Q-526 [1]): every text a build's review loop reads about when to stop gives the same rule.
  - `20fe7a97` (Q-527 [1]): review agents follow the installed skill files, never the copy in the branch they review.
- Routine: 17 cycle lands (records, roadmap, questions). No hand commits.
- **Health check:** the full check (every test and lint in the repo) passed on the state this entry installs, with all five merges in: 3,037 tests, no failure (run at `af0a0ee2`, whose files equal `20fe7a97`).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' 09bb6e068d22..20fe7a97866304afeef6de9ca8e415c0eb63aca5`
- Paths changed outside `docs/`: `CLAUDE.md`, `README.md`, `devcontainer-config/Dockerfile`, `devcontainer-config/cc-verify.sh`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md`, `guides/sandbox-tool-map.md`, `hooks/guard-trusted-writes.py`, `hooks/live-verify-gate.sh`, `scripts/build-loop.sh`, `scripts/cc-mod-check.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/code-review/SKILL.md`, `skills/code-review/references/chat-synthesis.md`, `skills/code-review/references/rubric.md`, `skills/dev-cycle/SKILL.md`, `skills/draft-review/SKILL.md`, `workflows/parallel-worktrees.md`; under `runs/`: 7 paths; under `test/`: 9 paths; under `docs/`: 75 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: this release changes `devcontainer-config/` and `hooks/`, so the install re-blesses: right after the install and before any probe or launch, send back three lines, the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the three lines above, run `cc-isolated --probe-only ~/claude-workflows; echo "exit $?"` and send back its last five lines. Expected: a line ending `refused all four planted mods (N s)`, then `Boundary self-probe and mod check passed`, `Recorded config`, and `exit 0`. It recreates this repository's container, which ends any session running in it (for watch Q-511, the first real run of the mod check at launch)
- Ask: then start `cc-isolated` on this repository, exit the session without doing anything, and say whether the exit printed a line starting `WARNING:` (none is expected) (for watch Q-496, the host check of the script that scans a checkout when a session ends)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/cc-mod-check.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "20fe7a97866304afeef6de9ca8e415c0eb63aca5:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 20fe7a97866304afeef6de9ca8e415c0eb63aca5: run the dev cycle for a new paste"; fi; done; case "$n" in 12) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 12 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

