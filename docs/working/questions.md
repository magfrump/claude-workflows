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
| [Q-375](#q-375--merge-gate-2026-11-24-board-answer-file-2798b011e355) | you: judgment | Merge `board.sh answer-file FILE [--dry-run]` again, now that it has merged main's HTML page in? | 2026-11-24 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-374](#q-374--image-lag) | you: terminal | Install the release that carries the board's HTML page (`board.sh html`), which you approved in Q-372 and w... | 2026-11-24 |
<!-- index:end -->

## Open

### Q-375 · merge-gate-2026-11-24-board-answer-file-2798b011e355
**Needs:** you: judgment · **Opened:** 2026-11-24 · **Status:** OPEN

Merge `board.sh answer-file FILE [--dry-run]` again, now that it has merged main's HTML page in?

**If you say no:** you keep answering one question per `board.sh answer` run, and the HTML page now on main (merged from Q-372) tells you to run a command that does not exist yet.

You approved this branch in Q-373 at its earlier tip, fcc19d63. Once the HTML page merged first, the gate refused it for conflicting with main and sent it back to its build loop on its own. This is its new tip. The feature is unchanged: you save the board listing, add `: TEXT` after the slug of each entry you want to answer, and one run sends every such line through the existing `answer` code, across all projects (design note `docs/working/design-2026-11-23-board-html-and-answers-file.md`).

What changed since Q-373 (the loop's report, checked against the gate's lines below):
- **The merge of main** (e3c0d605) keeps both features: `scripts/board.sh`'s usage text, missing-file refusal (now 7 files) and argument check cover `answer-file` and `html`; the guide and the tests name both libraries.
- **One fix from the re-review** (498651b4, an amber row): `answer-file` did not skip the `board: wrote the page …` line that `html` prints, so a saved `html` run with answers filled in exited 1 with an `IGNORED LINE`. Now skipped, with a test and a guide line.
- **A review rubric this time:** `docs/reviews/code-review-rubric-2026-11-24-feat-board-answer-file.md`, 0 red and 2 amber rows, both fixed (Q-373's tip had none).
- **Left as is (the reviewer's green notes):** `board.sh html --dry-run` writes a page file named `--dry-run` (the HTML unit's argument handling, outside this brief); the page's "(nothing open)" line pasted into an answers file shows as an `IGNORED LINE` (cosmetic, same exit).

- **Why a `merge-gate-` entry:** the parser `scripts/lib/board-answer-file.sh` and the changed `scripts/lib/board-answer.sh` sit under `scripts/lib/`, which the gate treats as its own code by path. No gate script uses them.
- **What an attacker would want here:** an answer written into the wrong repo or the wrong entry, or text in another repo's questions file steering what gets written. The parser reads only your saved file; each line still passes `answer`'s own checks, and a stale slug (one that differs from the entry's slug on main) is refused.
- **Tests (the loop's report):** `test/scripts/board.bats` 58 of 58; health check exit 0 at 498651b4; hermeticity lint and shellcheck clean; `confine-tests.sh --probe` exit 3 (no confinement primitive here, so tests ran unconfined).
- **Read:** the diff, `git diff 1908bd3e 2798b011 -- scripts/ test/ guides/`; the rubric above; the research doc `docs/working/research-2026-11-24-board-answer-file.md` on the branch ("Dispatch 2" section); the brief `docs/working/briefs/2026-11-24-board-answer-file.md`.

TIP: 2798b011e35582a6df78d3bcba8f1da36af0847b

`--check`'s lines:

```
ok docs/working/briefs/2026-11-24-board-answer-file.md 2798b011e35582a6df78d3bcba8f1da36af0847b c7873cf5b9337d59128a1fa53749ced618229c69
path docs/working/briefs/2026-11-24-board-answer-file.md A docs/reviews/code-review-rubric-2026-11-24-feat-board-answer-file.md
path docs/working/briefs/2026-11-24-board-answer-file.md M docs/working/briefs/2026-11-24-board-answer-file.md
path docs/working/briefs/2026-11-24-board-answer-file.md A docs/working/research-2026-11-24-board-answer-file.md
path docs/working/briefs/2026-11-24-board-answer-file.md M guides/cross-project-board.md
path docs/working/briefs/2026-11-24-board-answer-file.md M scripts/board.sh
path docs/working/briefs/2026-11-24-board-answer-file.md A scripts/lib/board-answer-file.sh
path docs/working/briefs/2026-11-24-board-answer-file.md M scripts/lib/board-answer.sh
path docs/working/briefs/2026-11-24-board-answer-file.md M test/scripts/board.bats
rubric docs/working/briefs/2026-11-24-board-answer-file.md: clean docs/reviews/code-review-rubric-2026-11-24-feat-board-answer-file.md: 0 red and 2 amber rows, none open
```

Self-merge's floor would have refused `scripts/lib/board-answer-file.sh` and `scripts/lib/board-answer.sh` (gate code by path), which is why this brief is a review brief.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The answers file lands on main; it reaches the image with the next release. | One line now. | A defect in the parser reaches your cross-project answers; `git revert` of the merge undoes it. |
| **[2] drop** | The brief closes; the branch is not merged. | One line. | The HTML page keeps naming a missing command until someone rebuilds this. |
| **[3] changes needed** | Your note goes back to the loop (its 3rd of 4 runs). | One line plus the note. | Another round before it lands. |

- **Blocks:** In flight "Owner request, unit 2: `board.sh answer-file FILE`".
- **Interim:** nothing merges; the branch waits at 2798b011.
- **If the answer differs:** [2] closes the brief and moves its roadmap line to Ideas; [3] re-dispatches the loop with your note.

### Q-374 · image-lag
**Needs:** you: terminal · **Opened:** 2026-11-24 · **Status:** OPEN

Install the release that carries the board's HTML page (`board.sh html`), which you approved in Q-372 and which merged a few minutes ago.

**If you say no:** sessions keep running the image built from main c7ad320b (the release you just installed). `board.sh html` is on main but not in the image, so the installed board stays text-only. Nothing else waits on it.

- **Why it's yours:** the release runs on your host machine, not in a sandbox session.
- **C (the image's commit):** c7ad320b6c4b5af2cf2ebafcad4199e4a1ce1399 · **M (main):** 1908bd3e356c06ab538b496f5823fcd0faecd6e8
- **Merged without your review:** none (no self-merges since C).
- **What changes for you:** one merge, 8d89a32b "Merge branch 'feat/board-html' (build-loop approved merge)": `board.sh html [OUT]` writes a static, read-only HTML page of the cross-project board (four columns: Waiting on you, Playable, Active, Parked), with no JavaScript and no external resources. Its renderer and collector change sit under `scripts/lib/`, which the gate counts as its own code by path, so the image counts as behind even though no gate script uses them.
- **Routine merges:** 2 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' c7ad320b6c4b5af2cf2ebafcad4199e4a1ce1399..1908bd3e356c06ab538b496f5823fcd0faecd6e8`
- **Paths changed outside `docs/`:** `guides/cross-project-board.md`, `scripts/board.sh`, `scripts/lib/board-collect.sh`, `scripts/lib/board-html.py`, `test/scripts/board.bats` (and 9 under `docs/`, which the image does not carry).

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "1908bd3e356c06ab538b496f5823fcd0faecd6e8:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Blocks:** nothing.
- **Interim:** the image's gate (main c7ad320b) runs; it holds every gate script main has, since only the board's library files changed.
- **If the answer differs:** nothing is redone; the next release carries this merge too.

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

