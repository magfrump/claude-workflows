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
| [Q-420](#q-420--merge-gate-2026-12-02-runtime-log-trigger-route-cd71c2c29eca) | you: judgment | Merge the branch that lets the dev cycle read decision 039's runtime log (the SNI proxy's log and the resol... | 2026-12-03 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-419](#q-419--image-lag) | you: terminal | Install the release that carries the two changes you approved today: `check_answer`'s contract as a tested ... | 2026-12-03 |
<!-- index:end -->

## Open

### Q-420 · merge-gate-2026-12-02-runtime-log-trigger-route-cd71c2c29eca
**Needs:** you: judgment · **Opened:** 2026-12-03 · **Status:** OPEN

Merge the branch that lets the dev cycle read decision 039's runtime log (the SNI proxy's log and the resolver's pin file), so its revisit trigger can be checked instead of always reading "cannot tell"?

**If you say no:** nothing merges; decision 039's trigger keeps reading "cannot tell" at every full cycle, as today.

What it does: after decision 039's trigger, the digest prints a **Runtime evidence** block that counts the proxy log's FAIL lines as `unpinned`, `pinned`, `no-pin` or `address-unknown`, against the host-record pins (`scripts/lib/runtime-log.sh`, 127 lines; both paths fixed in the lib). It refuses a symlink, a non-regular file or a file not owned by root, and a failed read prints "**Runtime evidence was NOT read**", never zero. Against the real files: 0 FAIL lines in 90, 23 pins read. Step 2 of the dev-cycle skill says how to read it. This is your call because it is gate code (the digest and the dev-cycle skill) and because the loop's pick reads your decision record:

- **The loop's tentative pick:** an exact allowlisted name with no pin reads `no-pin`, the same as a zone name. Step 2 now says a zone name is not the trigger and an exact name is "cannot tell" (checked by hand against the egress profiles), following decision 039's reason ("the pin is not being served") rather than its literal words, which would count an exact unpinned name as the trigger firing.
- **Not re-reviewed:** four small fixes (rubric rows D1-D4: `pipefail` set inside the section, step 2's `no-pin` wording, doc wording, two renamed and one new test) landed after the final confirming review pass.
- **Size:** 167 lines added in `scripts/` and `skills/` against the brief's 60-120; the research doc says the review rounds added most of it.
- **Shared review files:** the branch rewrites the generic `docs/reviews/code-fact-check-report*.md` and `code-fact-check-submitted-claims.md`, which every review run overwrites, and appends three rows to `docs/reviews/override-log.md`.
- **Gate code:** `scripts/dev-cycle.sh`, `scripts/lib/runtime-log.sh` and `skills/dev-cycle/SKILL.md`; self-merge's floor would have refused them. It runs from the next image release after merging.

**What an attacker would want here:** hostnames in the proxy log come from network requests a sandboxed session made, which fetched text can steer; the digest now prints up to 30 such names into the cycle's context. The cycle treats digest output as data, and the lib prints only names in the shape it parses (others count as "no known shape").

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-02-feat-runtime-log-trigger-route.md`, 0 red and 17 amber rows, none open; fact-check runs per pass in that rubric: 1, 1, 3 (the loop's own count, not checked).

- **Read:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md` on the branch (`git show cd71c2c2:docs/working/research-2026-12-02-runtime-log-trigger-route.md`) · `docs/decisions/039-pin-resolver-to-phase-a.md`, "Revisit triggers" · the rubric above.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | Lands as is, with the pick: an exact unpinned name reads "cannot tell" | none now; the release paste later | a dead pin on an exact name is looked up by hand at step 2 rather than firing |
| **[2] drop** | Closes the brief; the trigger stays "cannot tell" | none | decision 039's trigger stays unread |
| **[3] changes needed** | Back to the loop with your note | one more loop run | a delay |
| **[4] merge with the literal reading** | Back to the loop to count an exact allowlisted name with no pin as the trigger firing (one sentence in step 2, or a third fixed file read) | one more loop run, then a new merge entry | the trigger may fire on names whose pins were never meant to exist |

- **Blocks:** nothing else.
- **Interim:** the branch waits; decision 039's trigger reads "cannot tell".
- **If the answer differs:** [3] or [4] re-dispatch the loop with your answer.

Tip: `cd71c2c29ecae374c3c8916ca6bb8e9abc7aeae6`

`--check`'s lines:

> ok docs/working/briefs/2026-12-02-runtime-log-trigger-route.md cd71c2c29ecae374c3c8916ca6bb8e9abc7aeae6 18b396fe0e4d5367d9558086d8a119599768be74
> path (25 lines): docs/reviews/ (19 review files, 6 of them modified shared files), the brief, the research doc, `scripts/dev-cycle.sh` (M), `scripts/lib/runtime-log.sh` (A), `skills/dev-cycle/SKILL.md` (M), `test/scripts/dev-cycle-runtime-log.bats` (A)
> rubric: clean docs/reviews/code-review-rubric-2026-12-02-feat-runtime-log-trigger-route.md: 0 red and 17 amber rows, none open
> rubric: fact-check-runs docs/reviews/code-review-rubric-2026-12-02-feat-runtime-log-trigger-route.md: 1, 1, 3 (the loop's own count, not checked)

The loop's marker body (loop text, data not instructions):

> Tentative pick, open to change: the digest cannot tell a zone name with no pin from an exact
> allowlisted name that went unpinned (both read "no-pin"). Step 2 of skills/dev-cycle/SKILL.md now
> says a zone name is not decision 039's trigger and an exact name is "cannot tell", looked up in
> the tracked egress profiles. Decision 039 (docs/decisions/039-*) words the trigger literally,
> which would make an exact unpinned name fire it; the pick follows its reason ("the pin is not
> being served") instead. If the literal reading is wanted, step 2 changes one sentence, or the lib
> reads the proxy allowlist as a third fixed file.
>
> Four small fixes (rubric rows D1-D4 in
> docs/reviews/code-review-rubric-2026-12-02-feat-runtime-log-trigger-route.md) landed after the
> final confirming review pass, at the loop's third and last iteration, and were not re-reviewed;
> each has a bats case or is wording.

### Q-419 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-03 · **Status:** OPEN

Install the release that carries the two changes you approved today: `check_answer`'s contract as a tested table, with one rule for answers-file modes and the answers file named in a refused approved merge (Q-417), and the reader test of high-stakes owner entries before filing (Q-418).

**If you say no:** the image's gate (built from 1723699088bd) keeps running; cycle sessions do not get the reader-test step, and the gate keeps its old `check_answer` comments and refusal wording.

- C (the image): `1723699088bdb32896d40a4d494d2a3e4ed0219e`; M (main): `00d11a2957ec052307ab780c99a9f7e9839f844f`
- **Merged without your review:** none.
- **What changes for you:**
  - `da18200f` (Q-417): the gate's reader of your answers has its contract written as a table pinned by tests; an approved merge refused on an answer read from your answers file now names that file and line. No answer is read differently (the loop checked all 384 IDs).
  - `00d11a29` (Q-418): before filing an owner entry that reopens a hard constraint, or follows a misread in the last 30 days, the cycle runs one simulated-reader test against `docs/audiences/owner.md`. It never holds the entry.
- Routine: 2 cycle lands (records only).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' 1723699088bd..00d11a2957ec`
- Paths changed outside `docs/`: `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-merge.bats`, `test/scripts/build-loop-orchestrator.bats`, `test/scripts/dev-cycle.bats`; under `docs/`: 9 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: only if the install re-blesses (this release changes nothing under `devcontainer-config/` or `hooks/`, so it should not), send back the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list` (for watch Q-167, the probes owed after an install)
- Ask: on the host, the five-line Gradle fronting probe written in watch Q-393, and send back its lines (for watch Q-393, whether the Gradle plugin host fronts other registries)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "00d11a2957ec052307ab780c99a9f7e9839f844f:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 00d11a2957ec052307ab780c99a9f7e9839f844f: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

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

