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
| [Q-416](#q-416--merge-gate-2026-12-02-check-answer-callers-3155f483d3eb) | you: judgment | Merge the fix to `check_answer`'s callers (the board and rubric-check) as it stands, though its loop went p... | 2026-12-03 |
| [Q-417](#q-417--merge-gate-2026-12-03-check-answer-contract-table-4a599d6e385d) | you: judgment | Merge the `check_answer` cleanup: its contract written as a table pinned to tests, one rule for which answe... | 2026-12-03 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-392](#q-392--image-lag) | you: terminal | Install the release that carries the fourteen changes you approved: build loops review with the code-review... | 2026-12-01 |
<!-- index:end -->

## Open

### Q-417 · merge-gate-2026-12-03-check-answer-contract-table-4a599d6e385d
**Needs:** you: judgment · **Opened:** 2026-12-03 · **Status:** OPEN

Merge the `check_answer` cleanup: its contract written as a table pinned to tests, one rule for which answers files count, and the file named when the gate refuses an approval?

**If you say no:** `check_answer`, the gate's reader of your answers, keeps its prose contract and the mode rule written twice, and a refused `--approved` keeps not saying which answers file it read; nothing it decides changes either way.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it; it runs from the next image release (Q-392's paste) | reading the summary below | one `git revert` undoes it |
| **[2] drop** | The brief closes; the cleanup is not made | none | the contract stays prose, hard to check against the code |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | one line naming the change | another loop run and a new entry |

- **Why it's yours:** gate code (`scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`), which self-merge never lands.
- **What it changes, by the loop's account:** the contract comment becomes a 21-row table, each row naming the tests that pin it, and a new test fails when a named test is missing or ambiguous. `isanswers PATH [MODE]` holds the rule that an answers file must be a plain, non-executable file (mode 100644), used by both readers. A refused `--merge --approved` whose answer came from an answers file now ends " (from FILE:LINE)". No decision changes: `--check-answer` over all 384 IDs on main gives byte-identical output before and after (213 keep, 37 drop, 21 done, 99 unrecognized, 3 open, 11 skip), re-run by two fact-checkers. Two refusal messages read differently, for cases main does not have; both still refuse.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-02-fix-check-answer-contract-table.md`: 0 red and 14 amber rows, none open; three `/code-review` passes with the security, performance and API critics (security and performance found nothing). The final pass's four wording fixes (comments, docs, one test title) were not re-reviewed, so the rubric reads as a conditional pass. Four touched suites pass (293 cases); shellcheck and the hermeticity lint pass; the health check passed at 006fc160, before comment, doc and test-only commits.
- **What an attacker would want here:** an answers file the gate reads as your approval that a plain file rule would refuse (an executable or a symlink); the rule now lives in one function both readers call, and a test pins each case.
- **Left out:** row 11 (the answers files cannot be listed) has no test; pinning it needs a git failure injected mid-listing.
- **Read:** `git diff main...4a599d6e385d648f682aee412040eb6399b8c700 -- scripts/ test/` · the loop's research doc `docs/working/research-2026-12-03-check-answer-contract-table.md` on that branch.

TIP: 4a599d6e385d648f682aee412040eb6399b8c700

`--check`'s lines:

```
ok docs/working/briefs/2026-12-03-check-answer-contract-table.md 4a599d6e385d648f682aee412040eb6399b8c700 7053acb9b11d8dca672ffaf674f9a1fed1450c2f
path docs/working/briefs/2026-12-03-check-answer-contract-table.md A docs/reviews/code-review-rubric-2026-12-02-fix-check-answer-contract-table.md
path docs/working/briefs/2026-12-03-check-answer-contract-table.md M docs/working/briefs/2026-12-03-check-answer-contract-table.md
path docs/working/briefs/2026-12-03-check-answer-contract-table.md A docs/working/research-2026-12-03-check-answer-contract-table.md
path docs/working/briefs/2026-12-03-check-answer-contract-table.md M scripts/build-loop.sh
path docs/working/briefs/2026-12-03-check-answer-contract-table.md M scripts/lib/dev-cycle-read.sh
path docs/working/briefs/2026-12-03-check-answer-contract-table.md M test/scripts/build-loop-merge.bats
path docs/working/briefs/2026-12-03-check-answer-contract-table.md M test/scripts/dev-cycle.bats
rubric docs/working/briefs/2026-12-03-check-answer-contract-table.md: clean docs/reviews/code-review-rubric-2026-12-02-fix-check-answer-contract-table.md: 0 red and 14 amber rows, none open
```

### Q-416 · merge-gate-2026-12-02-check-answer-callers-3155f483d3eb
**Needs:** you: judgment · **Opened:** 2026-12-03 · **Status:** OPEN

Merge the fix to `check_answer`'s callers (the board and rubric-check) as it stands, though its loop went past the three-round review cap and its last wording fix was never re-reviewed?

**If you say no:** the board keeps hiding a whole project's open questions whenever one of its entries has an answer conflict, and the answer checks stay about 4-5x slower per call; nothing that runs today breaks.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it; it runs from the next image release (Q-392's paste) | reading the summary below | a doc sentence may be slightly off; one `git revert` undoes it |
| **[2] one more review** | The loop runs one full `/code-review` with all critics, then a new merge entry | another entry like this one | likely more wording nits, and the same cap question |
| **[3] drop** | The brief closes; the fix is not made | none | the board's hiding stays |

- **Why it's yours:** gate code (`scripts/lib/`), which self-merge never lands, and the loop ended `blocked`: it ran 6 review rounds against the cap of 3 (`workflows/review-fix-loop.md`) without recording the cap decision, then recorded it as "escalate" to you.
- **What it changes, by the loop's account:** when one entry's answer check is a skip (two answers files that disagree, say), the board lists that entry as `UNREADABLE Q-NNN (check_answer: REASON)` and keeps the alarm, instead of ending the project's listing. `board.sh answer` reads an answer's ` from PATH:LINE` suffix through the gate's shared helper (its own pattern named the wrong file for some skips). The answers index is built once before the per-entry loops in `board-collect.sh` and `rubric-check.sh` (measured 4-5x faster per call). The guide `guides/cross-project-board.md` says so. Two new failure-pattern entries: FP-207 (one skip hides a whole list) and FP-208 (two parsers for one output format).
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-02-fix-check-answer-callers.md`, fact-check runs 1, 1, 1, 3, 3, 3. Rounds 3-6 found nothing incorrect in code; rounds 4-6 only wording in docs the previous round had changed. Round 6's two wording fixes (rows A18, A19) were made after it and not re-reviewed, and round 6 ran no security, performance or API critics; round 5's critics read all the code, and the code has changed since only in one header comment. Touched suites pass (board 74/74, landings 13/13), as do the hermeticity lint and the health check.
- **What an attacker would want here:** an answers line that the board shows as an answer from a file it did not come from; the change makes the board use the gate's own reader for that suffix, and an unreadable entry now shows instead of vanishing.
- **Read:** `git diff main...3155f483d3eb6f38fecdd776176607adda46c738 -- scripts/ test/ guides/` · the loop's research doc `docs/working/research-2026-12-02-check-answer-callers.md` on that branch (pre-mortem, measurements, "For the dev cycle").

TIP: 3155f483d3eb6f38fecdd776176607adda46c738

`--check`'s lines:

```
ok docs/working/briefs/2026-12-02-check-answer-callers.md 3155f483d3eb6f38fecdd776176607adda46c738 94b280773cecee0a2bf580b6b42c4693d08095b9
path docs/working/briefs/2026-12-02-check-answer-callers.md M docs/failure-patterns.md
path docs/working/briefs/2026-12-02-check-answer-callers.md A docs/reviews/code-review-rubric-2026-12-02-fix-check-answer-callers.md
path docs/working/briefs/2026-12-02-check-answer-callers.md M docs/working/briefs/2026-12-02-check-answer-callers.md
path docs/working/briefs/2026-12-02-check-answer-callers.md A docs/working/research-2026-12-02-check-answer-callers.md
path docs/working/briefs/2026-12-02-check-answer-callers.md M guides/cross-project-board.md
path docs/working/briefs/2026-12-02-check-answer-callers.md M scripts/lib/board-answer.sh
path docs/working/briefs/2026-12-02-check-answer-callers.md M scripts/lib/board-collect.sh
path docs/working/briefs/2026-12-02-check-answer-callers.md M scripts/lib/rubric-check.sh
path docs/working/briefs/2026-12-02-check-answer-callers.md M test/scripts/board.bats
path docs/working/briefs/2026-12-02-check-answer-callers.md M test/scripts/dev-cycle-landings.bats
rubric docs/working/briefs/2026-12-02-check-answer-callers.md: open docs/reviews/code-review-rubric-2026-12-02-fix-check-answer-callers.md A18 amber: ✅ Fixed, not re-reviewed (cap decision: escalate)
rubric docs/working/briefs/2026-12-02-check-answer-callers.md: open docs/reviews/code-review-rubric-2026-12-02-fix-check-answer-callers.md A19 amber: ✅ Fixed, not re-reviewed (cap decision: escalate)
```

### Q-392 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-01 · **Status:** OPEN

Install the release that carries the fourteen changes you approved: build loops review with the code-review skill on every pass (Q-390), the Android egress profile's wording fixes (Q-388), the questions-script, feedback-script and write-guard fixes (Q-394), the review-fix discipline (Q-395), the land that carries or restores safe stray edits (Q-396), the gate's union merge of the override log (Q-402), pr-prep's size cap leaving generated output out (Q-403), the live-verify hook's comments (Q-401) one decision per owner entry in the dev-cycle skill (Q-399), the auto send-back at the cap skipping the cap gate (Q-404), the live-verify hook's wording fixes (Q-406), the dev-cycle skill's shell-parking and `Fact-check runs` wording (Q-408), the fixes to `check_answer`, the gate's reader of your answers (Q-412), and the gate's union merge of the failure-pattern list (Q-414).

**If you say no:** sessions keep running the image built from main 26824ebe (the release you installed for Q-374). Loops keep being told to use the code-review skill on every pass only by a line in each brief, the gate does not print a rubric's `Fact-check runs` line, any tracked edit left in the main checkout keeps stopping every land and merge until someone clears it at a terminal, and an approved branch that conflicts with main only in `docs/reviews/override-log.md` keeps going back to its loop, as does one whose only conflict is in `docs/failure-patterns.md`. Watch Q-413 (when to build the approval carry) counts from the merge, not the install. Nothing else waits on it.

- **Why it's yours:** the release runs on your host machine, not in a sandbox session.
- **C (the image's commit):** 26824ebefe9a97d955463af51f3679e9bf19b188 · **M (main):** 36da653974cc85d80911db3a133b87aefdd116af
- **Merged without your review:**
  - 6453f6e3 "Merge branch 'docs/review-loop-cap-research' (build-loop self-merge)": one research doc under `docs/` (why every review-fix loop ended at its cap) and its brief's status line. The image carries none of `docs/`.
  - 1205b9fa "Merge branch 'docs/main-checkout-leftover-recovery' (build-loop self-merge)": one research doc under `docs/` (how the cycle can recover when the main checkout holds stray tracked edits) and its brief's status line.
  - 1212ceed "Merge branch 'docs/gate-merge-union-review-logs' (build-loop self-merge)": one research doc under `docs/` (what the gate's merge would need to union-merge the append-only review logs) and its brief's status line.
  - 8335858c "Merge branch 'docs/031-fix-drift-widen-or-accept' (build-loop self-merge)": one research doc under `docs/` (decision 031's fourth revisit trigger: accept the full-pass cost) and its brief's status line.
  - 2c58781b "Merge branch 'research/approval-carries-to-unchanged-tip' (build-loop self-merge)": one research doc under `docs/` (the design pass behind Q-411) and its brief's status line.
  - 154829a0 "Merge branch 'research/check-answer-follow-ups' (build-loop self-merge)": one research doc under `docs/` (loop 2's seven `check_answer` follow-ups sorted into units; behind Q-415) and its brief's status line.
  - 559e42c5 "Merge branch 'feat/approval-reask-scan' (build-loop self-merge)": a new read-only script, `scripts/approval-reask-scan.sh`, and its test suite: it lists merge entries that asked again for a branch you had approved and sorts each by whether an approval carry would have saved it (your Q-411 note). Nothing calls it but you and watch Q-413.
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
  - 36da6539 "Merge branch 'feat/gate-union-failure-patterns' (build-loop approved merge)": the gate's merge also unions `docs/failure-patterns.md` when each side only added entries, and refuses an added line that names an FP number but is not written as an entry (Q-414). Gate code.
- **Routine merges:** 58 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' 26824ebefe9a97d955463af51f3679e9bf19b188..36da653974cc85d80911db3a133b87aefdd116af`
- **Paths changed outside `docs/`:** `devcontainer-config/egress/android.txt`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/completion-signals.md`, `guides/devcontainer-setup.md`, `guides/harness-feedback.md`, `guides/pr-prep-quick-ref.md`, `guides/validation-gates.md`, `hooks/guard-trusted-writes.py`, `hooks/live-verify-gate.sh`, `scripts/approval-reask-scan.sh`, `scripts/build-loop.sh`, `scripts/d6.sh`, `scripts/dev-cycle.sh`, `scripts/harness-feedback.py`, `scripts/lib/dev-cycle-read.sh`, `scripts/lib/landings.sh`, `scripts/lib/rubric-check.sh`, `scripts/lite-review.py`, `scripts/questions.sh`, `skills/code-review/SKILL.md`, `skills/code-review/references/chat-synthesis.md`, `skills/code-review/references/rubric.md`, `skills/dev-cycle/SKILL.md`, `workflows/pr-prep.md`, `workflows/review-fix-loop.md`, and 18 test files (and 187 under `docs/`, which the image does not carry).

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: right after the install and before any probe, send back three lines: the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'`. This release changes files under `devcontainer-config/` and `hooks/`, so the install re-blesses and the ask applies. (for watch Q-167, which waits for proof that a bless reads as a review, not a test)
- Ask: on the host, outside any container, run `b=$(mktemp); probe() { r=$(curl -sS -m 10 -o "$b" -w '%{http_code}' "$@" 2>&1); t=$(grep -o -i -m1 '<title>[^<]*' "$b" | head -c 50); echo "$r $t"; }; for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"; done; rm -f "$b"` and send back its five lines. (for watch Q-393, which waits to learn whether the Gradle plugin host's front end serves other sites by Host header, something the sandbox cannot test)

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "36da653974cc85d80911db3a133b87aefdd116af:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Blocks:** nothing.
- **Interim:** the image's gate (main 26824ebe) runs; what it lacks is the code-review-every-pass prompt line, the rubric line's report, the land's carry-and-restore of safe stray edits, the override-log union merge, the dev-cycle skill's one-decision entries and shell-parking wording, the auto send-back's cap-gate skip, the answer reader's fixes and the failure-pattern union.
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

