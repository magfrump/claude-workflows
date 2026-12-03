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
| [Q-414](#q-414--merge-gate-2026-12-02-gate-union-failure-patterns-eb622ca0e0c3) | you: judgment | Q-414: [1] | 2026-12-02 |
| [Q-415](#q-415--bare-answer-line-next-line) | you: judgment | Q-415: [1], with a note: the owner separates lines when clarification is needed, and a delay that buys extr... | 2026-12-02 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-392](#q-392--image-lag) | you: terminal | Install the release that carries the twelve changes you approved: build loops review with the code-review s... | 2026-12-01 |
<!-- index:end -->

## Open

### Q-415 · bare-answer-line-next-line
**Needs:** you: judgment · **Opened:** 2026-12-02 · **Status:** ANSWERED
Q-415: [1], with a note: the owner separates lines when clarification is needed, and a delay that buys extra consideration is working as intended; spot-check how well that has worked

When you write `Q-NNN:` alone on a line in an answers file and your answer on the next line, should the gate read that next line as your answer?

**If you say no:** nothing changes: such a next line can only refuse an answer already recorded, and the cycle records your option from the prose one iteration later, so a merge you approve that way waits one iteration.

- **Why it's yours:** it decides what the gate treats as your consent, including `[1]` on a merge entry. Q-345 [1], your earlier answer, is what made the gate read answers files at all.
- **The data, from the research pass:** 56 of the 124 answer lines in your answers files (`docs/human-author/answers-*`) are a bare `Q-NNN:` line. Only 6 of the 56 next lines start with an option. Five are bracketed: four match what the cycle recorded (Q-179, Q-165, Q-038, Q-050), and Q-068's is "[3] has been my intent; ..." with a hedge after it. Q-176's next line is "1. denied", the first item of a list of command results; option [3] would read that as keep, which you did not mean.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Status quo** | A next line only refuses; the cycle records the option | none; a bare-line answer counts one iteration later | a merge you approved that way waits one iteration |
| **[2] Bracket only** | A next line starting `[1]`, `[2]` or `[3]` is the answer | none | a hedge that opens with a bracket ("[3] has been my intent; ...") reads as that option |
| **[3] Any option** | Same rule as an answer on the colon's line ("1.", "keep" count too) | none | a numbered list under a bare line (Q-176) reads as keep |

- **Interim:** [1], nothing built; the loop's tentative pick. Its tiebreaker: [2] widens what the gate reads as consent to save one iteration on 4 lines so far.
- **Blocks:** nothing.
- **If the answer differs:** [2] or [3] becomes a small gate-code unit in `check_answer` (`scripts/lib/dev-cycle-read.sh`), with a merge entry for you.
- **Read:** the research doc `docs/working/research-2026-12-02-check-answer-follow-ups.md`, item 4 and "For the dev cycle" (merged at 154829a0). The data lines above were edited after the loop's last review pass, so the doc's figures are the ones to trust if they differ.

### Q-414 · merge-gate-2026-12-02-gate-union-failure-patterns-eb622ca0e0c3
**Needs:** you: judgment · **Opened:** 2026-12-02 · **Status:** ANSWERED
Q-414: [1]

Merge the change you chose in Q-411 [1]: the gate's own merge also unions `docs/failure-patterns.md`, so an approved branch that only conflicts there no longer comes back to you?

**If you say no:** an approved branch whose only conflict with main is in the failure-pattern list keeps going back to its loop and then back to you as a new merge entry (Q-361's case); watch Q-413 (when to build the approval carry) never starts its 30 days.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it; it runs from the next image release (Q-392's paste) | reading the summary below | one `git revert` undoes it |
| **[2] drop** | The brief closes; the list is not unioned | none | re-asks like Q-361 continue |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | one line naming the change | another loop run and a new entry |

- **Why it's yours:** the change is gate code (`scripts/build-loop.sh`), which self-merge never lands.
- **What it changes, by the loop's account:** `UNION_LOGS` (the files the gate's merge may combine line by line, today only `docs/reviews/override-log.md`) gains `docs/failure-patterns.md`. A new check, `fp_form`, refuses a branch line that names an FP number but is not written as an entry (`- **FP-NNN**`), because the duplicate-number check would not count it and it could land as a silent duplicate. Two sides taking the same FP number still merge and are then refused as a duplicate, which step 7 already sends back. The comment names why `--land-cycle` stays safe (the cycle's own rules refuse any change to the list), and a test pins that. `scripts/build-loop.sh` gains 50 lines and loses 13 (the brief estimated about 40; most of the excess is comments).
- **Two limits the loop left documented, both already true before:** `--main-log` may classify a hand-made merge holding one FP number twice as a gate or chore merge; a malformed FP line that main added (not the branch) is not form-checked.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-02-feat-gate-union-failure-patterns.md`: 0 red and 3 amber rows, none open; two `/code-review` passes, the final one over the whole branch with the fact-check run three times (0 Incorrect claims). Touched suites 180 ok; shellcheck, hermeticity lint and the health check pass. `confine-tests.sh --probe` exit 3 (no confinement primitive in the sandbox), so the suites ran unconfined, as the brief allows.
- **What an attacker would want here:** a branch line in the failure-pattern list that slips past the duplicate-number check by union-merging beside main's entry; `fp_form` refuses the malformed shape, and a well-formed duplicate still refuses as a gap.
- **Read:** `git diff main...eb622ca0e0c310b656cc8e09991f4fb10cacf32c -- scripts/ test/` · the loop's research doc `docs/working/research-2026-12-02-gate-union-failure-patterns.md` on that branch (section 4, items 6 and 7; "For the dev cycle") · the design pass `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md`, section 6, unit A.

TIP: eb622ca0e0c310b656cc8e09991f4fb10cacf32c

`--check`'s lines:

```
ok docs/working/briefs/2026-12-02-gate-union-failure-patterns.md eb622ca0e0c310b656cc8e09991f4fb10cacf32c 2e028ec8af51d7dfca5ae634780de5b282f81b23
path docs/working/briefs/2026-12-02-gate-union-failure-patterns.md A docs/reviews/code-review-rubric-2026-12-02-feat-gate-union-failure-patterns.md
path docs/working/briefs/2026-12-02-gate-union-failure-patterns.md M docs/working/briefs/2026-12-02-gate-union-failure-patterns.md
path docs/working/briefs/2026-12-02-gate-union-failure-patterns.md A docs/working/research-2026-12-02-gate-union-failure-patterns.md
path docs/working/briefs/2026-12-02-gate-union-failure-patterns.md M scripts/build-loop.sh
path docs/working/briefs/2026-12-02-gate-union-failure-patterns.md M test/scripts/build-loop-check.bats
path docs/working/briefs/2026-12-02-gate-union-failure-patterns.md M test/scripts/build-loop-merge.bats
rubric docs/working/briefs/2026-12-02-gate-union-failure-patterns.md: clean docs/reviews/code-review-rubric-2026-12-02-feat-gate-union-failure-patterns.md: 0 red and 3 amber rows, none open
```

### Q-392 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-01 · **Status:** OPEN

Install the release that carries the twelve changes you approved: build loops review with the code-review skill on every pass (Q-390), the Android egress profile's wording fixes (Q-388), the questions-script, feedback-script and write-guard fixes (Q-394), the review-fix discipline (Q-395), the land that carries or restores safe stray edits (Q-396), the gate's union merge of the override log (Q-402), pr-prep's size cap leaving generated output out (Q-403), the live-verify hook's comments (Q-401) one decision per owner entry in the dev-cycle skill (Q-399), the auto send-back at the cap skipping the cap gate (Q-404), the live-verify hook's wording fixes (Q-406), and the dev-cycle skill's shell-parking and `Fact-check runs` wording (Q-408).

**If you say no:** sessions keep running the image built from main 26824ebe (the release you installed for Q-374). Loops keep being told to use the code-review skill on every pass only by a line in each brief, the gate does not print a rubric's `Fact-check runs` line, any tracked edit left in the main checkout keeps stopping every land and merge until someone clears it at a terminal, and an approved branch that conflicts with main only in `docs/reviews/override-log.md` keeps going back to its loop. Nothing else waits on it.

- **Why it's yours:** the release runs on your host machine, not in a sandbox session.
- **C (the image's commit):** 26824ebefe9a97d955463af51f3679e9bf19b188 · **M (main):** c62c12bcc1aedaf28e401df5ba0651e62a1d7a08
- **Merged without your review:**
  - 6453f6e3 "Merge branch 'docs/review-loop-cap-research' (build-loop self-merge)": one research doc under `docs/` (why every review-fix loop ended at its cap) and its brief's status line. The image carries none of `docs/`.
  - 1205b9fa "Merge branch 'docs/main-checkout-leftover-recovery' (build-loop self-merge)": one research doc under `docs/` (how the cycle can recover when the main checkout holds stray tracked edits) and its brief's status line.
  - 1212ceed "Merge branch 'docs/gate-merge-union-review-logs' (build-loop self-merge)": one research doc under `docs/` (what the gate's merge would need to union-merge the append-only review logs) and its brief's status line.
  - 8335858c "Merge branch 'docs/031-fix-drift-widen-or-accept' (build-loop self-merge)": one research doc under `docs/` (decision 031's fourth revisit trigger: accept the full-pass cost) and its brief's status line.
  - 2c58781b "Merge branch 'research/approval-carries-to-unchanged-tip' (build-loop self-merge)": one research doc under `docs/` (the design pass behind Q-411) and its brief's status line.
- **What changes for you:**
  - 023cc81e "Merge branch 'feat/code-review-every-pass' (build-loop approved merge)": every build loop's prompt says each review pass is a run of the code-review skill (`--loop-pass` on every pass but the last, which makes three fact-check runs); the rubric format gains a `Fact-check runs: 1, 1, 3` line, which the gate prints, advisory, in merge entries; pr-prep step 3a says the same of the first pass. This changes the gate's own code (`scripts/build-loop.sh`, `scripts/lib/`), so it is what makes the image count as behind.
  - b0570f92 "Merge branch 'fix/egress-android-review-fix-loop' (build-loop approved merge)": comment lines only in `devcontainer-config/egress/android.txt` (no allowed host changes) and wording in two guides. Because the profile's file changes, the install re-blesses it: see the first ask below.
  - 77aafe9a "Merge branch 'fix/questions-feedback-guard-review-fix-loop' (build-loop approved merge)": `questions.sh migrate` no longer splits an entry at a heading inside a code fence, and `check` warns where it refused; the write guard gives the right reason for `..` paths; the feedback script's `rename` hint works outside the checkout's top directory. This changes `scripts/questions.sh`, gate code.
  - 9a268937 "Merge branch 'feat/review-fix-discipline' (build-loop approved merge)": review loops fix only what a finding names; a finding about a loop's own records no longer blocks; one exit rule, with the pass count carried across dispatches. Skill and workflow text only (`skills/code-review/`, `workflows/`).
  - eb75f60e "Merge branch 'feat/land-carries-safe-edits' (build-loop approved merge)": the land (`build-loop.sh --merge` and `--land-cycle`) carries tracked edits in the main checkout at paths the merge leaves alone, restores one at a changed path only when git already holds those exact bytes (printing `restored PATH`), and refuses anything else, naming each path; `d6.sh` refuses to run `questions.sh` and `dev-cycle.sh` from the main checkout. Gate code (`scripts/build-loop.sh`, `scripts/d6.sh`).
  - f6571bd0 "Merge branch 'feat/gate-merge-union-override-log' (build-loop approved merge)": when an approved branch conflicts with main only in `docs/reviews/override-log.md` and each side only added lines, the gate's merge unions the two sides instead of refusing. Gate code (`scripts/build-loop.sh`).
  - a9d02873 "Merge branch 'docs/size-cap-excludes-generated-output' (build-loop approved merge)": pr-prep's ~400-line size cap no longer counts `runs/` or `test/skills/*/output/`. Workflow and guide text, and one new test.
  - ffb176ce "Merge branch 'docs/live-verify-hook-says-what-it-sees' (build-loop approved merge)": comment lines only in `hooks/live-verify-gate.sh`, and two guides: which commits the hook sees and which it misses. No behaviour change.
  - e4977f85 "Merge branch 'feat/dev-cycle-one-decision-entries' (build-loop approved merge)": the dev-cycle skill files one decision per owner entry, puts the options table above quoted material, and offers a loop's alternative as "[4] merge with ALT". Gate code by the lib's list (`skills/dev-cycle/`).
  - fa6b1e6e "Merge branch 'docs/decision-records-match-what-runs' (build-loop approved merge)": the decision-record amendments you approved in Q-398 (decision 031, decision 039, log rows 76 and 91). Records under `docs/` only, which the image does not carry.
  - 38427192 "Merge branch 'fix/auto-send-back-skips-cap-gate' (build-loop approved merge)": an auto send-back at a review loop's pass cap goes back to the loop without the cap gate, counting a pass done only on a clean final pass (your Q-404 [1]). Gate code and the review-fix workflow, with tests.
  - 9320aaf6 "Merge branch 'docs/log-row-62-size-cap-exclusions' (build-loop approved merge)": the dated amendment to decision-log row 62 (Q-405). Records under `docs/` only, which the image does not carry.
  - f251fc7e "Merge branch 'docs/live-verify-hook-wording-fixes' (build-loop approved merge)": comment lines only in `hooks/live-verify-gate.sh` and two guides (Q-406). No behaviour change.
  - 3d47f5e2 "Merge branch 'feat/dev-cycle-fact-check-runs-and-shell-parking' (build-loop approved merge)": the dev-cycle skill parks the cycle's shell in `.worktrees` for the whole iteration, words the gate's `Fact-check runs` line and says what the land carries (Q-408). Gate code, with test pins.
  - 6c5eb957 "Merge branch 'docs/log-row-031-trigger-4-accept' (build-loop approved merge)": the decision-log row answering decision 031's fourth revisit trigger (Q-409). Records under `docs/` only, which the image does not carry.
  - d80084a7 "Merge branch 'docs/log-row-62-headline-800-line' (build-loop approved merge)": the dated amendment to decision-log row 62's headline and its 800-line sentence (Q-410). Records under `docs/` only, which the image does not carry.
  - c62c12bc "Merge branch 'fix/cycle-readers-answers-review-fix-loop' (build-loop approved merge)": the review-fix loop's fixes to `check_answer`, the gate's reader of your answers (Q-412): a bare `Q-NNN:` line whose next line refuses a recorded option is a skip, an `Opened:` date that is not a real day is no date, answered entries meet refusals in older answers files, an executable answers file is named unreadable; plus `d6.sh`'s header and skill step 7 wording. No output line changes shape. Gate code (`scripts/build-loop.sh`, `scripts/d6.sh`, `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/dev-cycle/`), with tests.
- **Routine merges:** 51 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' 26824ebefe9a97d955463af51f3679e9bf19b188..c62c12bcc1aedaf28e401df5ba0651e62a1d7a08`
- **Paths changed outside `docs/`:** `devcontainer-config/egress/android.txt`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/completion-signals.md`, `guides/devcontainer-setup.md`, `guides/harness-feedback.md`, `guides/pr-prep-quick-ref.md`, `guides/validation-gates.md`, `hooks/guard-trusted-writes.py`, `hooks/live-verify-gate.sh`, `scripts/build-loop.sh`, `scripts/d6.sh`, `scripts/dev-cycle.sh`, `scripts/harness-feedback.py`, `scripts/lib/dev-cycle-read.sh`, `scripts/lib/landings.sh`, `scripts/lib/rubric-check.sh`, `scripts/lite-review.py`, `scripts/questions.sh`, `skills/code-review/SKILL.md`, `skills/code-review/references/chat-synthesis.md`, `skills/code-review/references/rubric.md`, `skills/dev-cycle/SKILL.md`, `workflows/pr-prep.md`, `workflows/review-fix-loop.md`, and 17 test files (and 177 under `docs/`, which the image does not carry).

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: right after the install and before any probe, send back three lines: the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'`. This release changes files under `devcontainer-config/` and `hooks/`, so the install re-blesses and the ask applies. (for watch Q-167, which waits for proof that a bless reads as a review, not a test)
- Ask: on the host, outside any container, run `b=$(mktemp); probe() { r=$(curl -sS -m 10 -o "$b" -w '%{http_code}' "$@" 2>&1); t=$(grep -o -i -m1 '<title>[^<]*' "$b" | head -c 50); echo "$r $t"; }; for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"; done; rm -f "$b"` and send back its five lines. (for watch Q-393, which waits to learn whether the Gradle plugin host's front end serves other sites by Host header, something the sandbox cannot test)

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "c62c12bcc1aedaf28e401df5ba0651e62a1d7a08:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Blocks:** nothing.
- **Interim:** the image's gate (main 26824ebe) runs; what it lacks is the code-review-every-pass prompt line, the rubric line's report, the land's carry-and-restore of safe stray edits, the override-log union merge, the dev-cycle skill's one-decision entries and shell-parking wording, and the auto send-back's cap-gate skip.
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

