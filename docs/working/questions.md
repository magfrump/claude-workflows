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
| [Q-548](#q-548--image-lag) | you: terminal | Install the release that carries the shorter global instructions, the wrong-brief stop, the push-step fixes... | 2026-12-25 |
<!-- index:end -->

## Open

### Q-548 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-25 · **Status:** OPEN

Install the release that carries the shorter global instructions, the wrong-brief stop, the push-step fixes and the options-table warning, all approved by you?

**If you say no:** sessions keep loading the 39 KB instructions, a build with a wrong brief still ends as a question to you, and nothing warns about a question without options. Nothing breaks.

**A good moment to install.** Everything you approved is merged, and no build is running, so a new sandbox launch ends nothing.

- C (the image): `8e4c1ed17828d8b22f7f635bd4cf418d0217d3ea`; M (main): `c120f0c6a7a88b9910e710fb282df11a94500181`
- **Not fully checked yet:** the full check (every test and lint in the repo) last passed on `924118ce`: 3,043 tests, no failure. The two changes merged after it, `07d589a6` and `c120f0c6`, are not covered by that. A check of `c120f0c6`, the state this entry installs, is running as this is written; its result goes in the day's record, `docs/working/cycles/cycle-2026-12-25.md`.
- **Merged without your review:**
  - `befa95ff Merge branch 'docs/sub-agent-push-back' (build-loop self-merge)`: the briefing guide now says that "this brief looks wrong" is an acceptable answer from an agent. Two guides, 17 lines.
  - `4d2836c5 Merge branch 'review/post-hoc-slim-global' (build-loop self-merge)`: the review of those last edits, documents only. It found no lost approval, stop or secrets rule, and eight wording problems, whose fixes you approved in Q-550.
  - `924118ce Merge branch 'feat/claude-version-reprobe' (build-loop self-merge)`: a new script, `scripts/claude-version-reprobe.sh`, that tells in about 30 seconds whether the installed Claude Code still treats the permission rules and the write guard as last measured. Nothing runs it by itself; the dev cycle does when the version changes.
- **What changes for you:**
  - `c9669a5f` (Q-543 [1], Q-544 [1], Q-545 [1]): every session loads about 13 KB of instructions, not 39 KB; the detail is in guides it opens when needed. While you are away, a session pushes without asking only for a draft pull request. A build needs your review to change the guide that holds the rules for questions to you.
  - `0cba36d7` (Q-547 [1]): a build can stop because its brief rests on something false. The cycle checks the claim and fixes, drops or sends back the brief itself, and asks you only when one of your own decisions is in doubt.
  - `07d589a6` (Q-550 [1]): the workflows' push and pull request steps say what your rule says, and the integration refresh's pull request command works in an agent's shell.
  - `c120f0c6` (Q-551 [1]): `questions.sh check` warns, without blocking, about an open question for you that has no options table, and `next-id` says where the rules for questions are.
- Routine: 26 other landings: cycle records and your answers.
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' 8e4c1ed17828..c120f0c6a7a88b9910e710fb282df11a94500181`
- Paths changed outside `docs/`: `AGENTS.md`, `GEMINI.md`, `global-instructions/CLAUDE.md`, `guides/README.md`, `guides/cross-project-setup.md`, `guides/owner-questions.md`, `guides/parallel-sessions.md`, `guides/pr-prep-quick-ref.md`, `guides/skill-creation.md`, `guides/skill-trigger-guide.md`, `guides/sub-agent-briefing.md`, `guides/workflow-selection.md`, `scripts/build-loop.sh`, `scripts/claude-version-reprobe.sh`, `scripts/health-check.sh`, `scripts/questions.sh`, `skills/code-review/references/chat-synthesis.md`, `skills/dev-cycle/SKILL.md`, `workflows/branch-strategy.md`, `workflows/codebase-onboarding.md`, `workflows/divergent-design.md`, `workflows/pr-prep.md`; under `profiles/`: 1 path; under `runs/`: 5 paths; under `test/`: 8 paths; under `docs/`: 83 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: nothing this time. The three lines about a fresh bless (the review record of the sandbox's settings) are wanted only when a release changes `devcontainer-config/` or `hooks/`, and this one changes neither (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the install, start `cc-isolated` on this repository, exit the session without doing anything, and say whether the exit printed a line starting `WARNING:` (none is expected) (for watch Q-496, the host check of the script that scans a checkout when a session ends)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/cc-mod-check.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "c120f0c6a7a88b9910e710fb282df11a94500181:$p")"; then n=$((n+1)); else echo "release refused: $p changed after c120f0c6a7a88b9910e710fb282df11a94500181: run the dev cycle for a new paste"; fi; done; case "$n" in 12) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 12 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

