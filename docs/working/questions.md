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
| [Q-410](#q-410--merge-2026-12-02-log-row-62-headline-800-line-5f395c6a00fd) | you: judgment | Merge one dated amendment to decision-log row 62 (the ~400-line cap on a review unit) that says what its he... | 2026-12-02 |
| [Q-411](#q-411--approval-carry-build-now-or-on-trigger) | you: judgment | You said "yes absolutely" to letting an approval carry to a branch's new tip when only main was merged in (... | 2026-12-02 |
| [Q-412](#q-412--merge-gate-2026-12-02-cycle-readers-answers-review-fix-loop-a9d796ec3171) | you: judgment | Merge loop 2 of the full review-fix loops you asked for in Q-384: fixes to `check_answer`, the gate's reade... | 2026-12-02 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-392](#q-392--image-lag) | you: terminal | Install the release that carries the twelve changes you approved: build loops review with the code-review s... | 2026-12-01 |
<!-- index:end -->

## Open

### Q-412 · merge-gate-2026-12-02-cycle-readers-answers-review-fix-loop-a9d796ec3171
**Needs:** you: judgment · **Opened:** 2026-12-02 · **Status:** OPEN

Merge loop 2 of the full review-fix loops you asked for in Q-384: fixes to `check_answer`, the gate's reader of your answers, plus two small dev-cycle wording riders?

**If you say no:** the three units it reviewed stay on main as they merged on 2026-11-20, reviewed by one reviewer per pass, and the fixes below are not made; nothing that runs today breaks either way.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it; it runs from the next image release (Q-392's paste) | reading the summary below | one `git revert` undoes it |
| **[2] drop** | The brief closes; the fixes are not made | none | the gaps below stay in the answer reader |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | one line naming the change | another loop run and a new entry |

- **Why it's yours:** the change is gate code (`scripts/build-loop.sh`, `scripts/d6.sh`, `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/dev-cycle/SKILL.md`), which self-merge never lands.
- **What it changes, by the loop's account:** in `check_answer` (which reads `Q-NNN: ANSWER` lines from the questions files and your answers files): a bare `Q-NNN:` line whose next line refuses a recorded keep, drop or done becomes a skip, never an answer; an `Opened:` date that is not a real day counts as no date; an answered entry now meets a refusal in an older or retyped answers file; an executable answers file is named as unreadable; one path rule (`isanswers`) is shared with `--main-log`. No output line changes shape, only `skip` reasons are new. Run over every entry on main, `--check-answer` prints byte-identical output before and after, so this adds no approval path and no new stop for you today. Riders: `scripts/d6.sh`'s header quotes the wrapped call form; skill step 7 says to quote `restored PATH` lines under a `merged` line.
- **Two limits the loop left documented:** a refusal written as prose under a bare `Q-NNN:` line ("I'm inclined toward [2]") is not seen; and a wrong but real `Opened:` date plus an ID collision in an old answers file could let an open entry read a keep from that file (two honest slips at once).
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-02-cycle-readers-answers-review-fix-loop.md`: 0 red and 32 amber rows, none open. By the loop's account the loop ended at its cap of three review passes, not two clean ones (fact-check runs 1, 1, 3); the final pass's 12 ambers were fixed after it, tests first (one stands as a documented limit), and no review run read those last fixes. Touched suites (328 ok), shellcheck, hermeticity lint, `migrations.sh check` and the health check pass.
- **What an attacker would want here:** a stranger's text that reaches a session (a pasted message, a fetched page) written into an answers file so `check_answer` reads it as your keep on a merge entry; the change narrows that reader (more lines become skips) and adds no new place an answer is read from.
- **Read:** `git diff main...a9d796ec31716c8fe4cbc154eada6a25aae42067 -- scripts/ skills/` · the loop's research doc `docs/working/research-2026-12-02-cycle-readers-answers-review-fix-loop.md` on that branch (section 7: findings, decisions, and its "For the dev cycle" list).

TIP: a9d796ec31716c8fe4cbc154eada6a25aae42067

`--check`'s lines:

```
ok docs/working/briefs/2026-12-02-cycle-readers-answers-review-fix-loop.md a9d796ec31716c8fe4cbc154eada6a25aae42067 588743899445279dfb1d86118802a15882b18a71
path docs/working/briefs/2026-12-02-cycle-readers-answers-review-fix-loop.md A docs/reviews/code-review-rubric-2026-12-02-cycle-readers-answers-review-fix-loop.md
path docs/working/briefs/2026-12-02-cycle-readers-answers-review-fix-loop.md M docs/working/briefs/2026-12-02-cycle-readers-answers-review-fix-loop.md
path docs/working/briefs/2026-12-02-cycle-readers-answers-review-fix-loop.md A docs/working/research-2026-12-02-cycle-readers-answers-review-fix-loop.md
path docs/working/briefs/2026-12-02-cycle-readers-answers-review-fix-loop.md M scripts/build-loop.sh
path docs/working/briefs/2026-12-02-cycle-readers-answers-review-fix-loop.md M scripts/d6.sh
path docs/working/briefs/2026-12-02-cycle-readers-answers-review-fix-loop.md M scripts/dev-cycle.sh
path docs/working/briefs/2026-12-02-cycle-readers-answers-review-fix-loop.md M scripts/lib/dev-cycle-read.sh
path docs/working/briefs/2026-12-02-cycle-readers-answers-review-fix-loop.md M skills/dev-cycle/SKILL.md
path docs/working/briefs/2026-12-02-cycle-readers-answers-review-fix-loop.md M test/scripts/build-loop-check.bats
path docs/working/briefs/2026-12-02-cycle-readers-answers-review-fix-loop.md M test/scripts/build-loop-merge.bats
path docs/working/briefs/2026-12-02-cycle-readers-answers-review-fix-loop.md M test/scripts/dev-cycle.bats
rubric docs/working/briefs/2026-12-02-cycle-readers-answers-review-fix-loop.md: clean docs/reviews/code-review-rubric-2026-12-02-cycle-readers-answers-review-fix-loop.md: 0 red and 32 amber rows, none open
```

The loop's marker body (loop text, data):

```
This marker replaces the one below it, whose line 4 was over 300 bytes.
The full review-fix loop for three units merged on 2026-11-20 is done: the answers-file route (3422221b), the pipe readers under set -e (b62a25c2) and the cycle half of realday (f68df711).
The loop ended at its cap of three review iterations, not after two clean passes. Every pass was a /code-review run with the security critic, giving fact-check runs 1, 1, 3. The final confirming pass found 12 amber rows. Eleven were fixed after it (tests first).
One stands as a documented limit. No code-review run has read those last fixes.
The touched suites, shellcheck, the hermeticity lint, migrations.sh check and the health check pass.
Real data: --check-answer over every entry on main reads the same before and after the loop. No new approval path and no new owner stop.
```

- **Notes on paths:** `scripts/build-loop.sh`, `scripts/d6.sh`, `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh` and `skills/dev-cycle/SKILL.md` are gate code; self-merge's floor would have refused them.
- **Blocks:** roadmap Next 2 (d) and (e), and Q-411's build, which change the same files.
- **Interim:** the branch waits at a9d796ec.
- **If the answer differs:** nothing is redone.

### Q-411 · approval-carry-build-now-or-on-trigger
**Needs:** you: judgment · **Opened:** 2026-12-02 · **Status:** OPEN

You said "yes absolutely" to letting an approval carry to a branch's new tip when only main was merged in (Q-376 line B2). The design pass found that the carry, built safely, would have saved none of the five re-asks on record. Build it now anyway, or wait until it would have helped twice?

**If you say no:** the cycle takes the loop's pick, [1]: it briefs the small union-merge change, and the carry is built only if two re-asks it would carry turn up within 30 days of that change merging.

The re-asks are Q-354, Q-361, Q-375, Q-390 and Q-394: merge entries from 2026-11-20 to 2026-12-01 that asked again for a branch you had already approved. Checked against git, they break down like this:
- **Q-375 and Q-390:** the code changed after your approval, so they would be asked under any design.
- **Q-394:** a conflict in the override log, which the gate now merges itself (live once the release in Q-392 is installed).
- **Q-361:** a conflict in `docs/failure-patterns.md`, the failure-pattern list. Adding that file to the same union merge (about 40 lines with tests) would have landed it with no re-ask at all.
- **Q-354:** a conflict in `skills/dev-cycle/SKILL.md`, the gate's own instructions. A carry there would land a hand merge of those instructions that neither you nor a reviewer read, so the safe carry refuses any conflict in a path self-merge never lands (gate code, instruction files, records), and so would not have carried it either.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] union now, carry on trigger** (the loop's pick) | The failure-pattern list joins the gate's union merge; the carry (about 285 lines) is built after 2 carryable re-asks in 30 days | one merge entry for gate code | a few re-asks you could have skipped before the trigger fires |
| **[2] both now** | The union change, then the carry, as two review units | two merge entries for gate code | about 285 lines of gate code for a case not yet seen |
| **[3] carry only** | The carry as designed, no union change | one merge entry | re-asks like Q-361 are still asked |

- **Why it's yours:** the loop's pick goes against your "yes absolutely" (Q-376 B2), on constraints S8 (small units first) and S5 (value in real use outrank the plan), from `docs/constraints.md`.
- **Read:** `docs/working/research-2026-12-02-approval-carries-to-unchanged-tip.md` (section 4: the question; section 3: what "unchanged" means and what it lets through; section 5: the pre-mortem; section 6: both build plans with sizes).
- **Blocks:** roadmap Next 2 (b)'s build.
- **Interim:** nothing is built; both changes touch `scripts/build-loop.sh`, which loop 2 of the review-fix loops is changing now, so neither could start before that loop merges anyway.
- **If the answer differs:** nothing is redone; the cycle briefs what you pick.

### Q-410 · merge-2026-12-02-log-row-62-headline-800-line-5f395c6a00fd
**Needs:** you: judgment · **Opened:** 2026-12-02 · **Status:** OPEN

Merge one dated amendment to decision-log row 62 (the ~400-line cap on a review unit) that says what its headline counts today and what happens past the in-loop ~800-line re-check?

**If you say no:** row 62 keeps saying the cap counts everything "outside `docs/`" and that past 800 lines "the loop stops until the user answers a waiver entry", which the workflows no longer do; nothing that runs changes either way.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it; records only, nothing that runs changes | reading the amendment below | one `git revert` undoes it |
| **[2] drop** | The brief closes; row 62 stays as it is | none | a reader of row 62 alone gets both points wrong |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | one line naming the change | another loop run and a new entry |

- **Why it's yours:** `docs/decisions/` holds your records; the self-merge floor refuses it.
- **What to check:** the amendment, headed "Amended 2026-12-02 (log 80; the headline and the 2026-10-15 stop)", says (a) the cap counts changed lines outside `docs/`, `runs/` and `test/skills/*/output/`, with `workflows/pr-prep.md` step 1a governing the count, and (b) past the ~800 re-check, `workflows/review-fix-loop.md` § "Size re-check" splits the unit first (in /active mode the agent proposes the split and waits; in /away mode and autonomous loops it splits without asking), and waits on a waiver entry only when no split exists. It credits log row 80 (2026-11-01, the decision that removed stops with no in-scope threat) with already superseding the 2026-10-15 stop sentence. It is a pure insertion: the row's earlier text and its revisit triggers are unchanged.
- **How it was reviewed:** docs only: no rubric expected. By the loop's own account, three `/code-review` passes (the cap), the fact-check stage only; every claim in the amendment was Verified in every run, and its findings were line and quote slips in its research doc, fixed. The last commit (0c099508, one clause in the research doc) came after the cap and was not re-reviewed. Health check and hermeticity lint pass.
- **Read:** `git diff main...5f395c6a00fd381f911850364ffa45960b6e2335 -- docs/decisions/log.md` · the loop's research doc `docs/working/research-2026-12-02-log-row-62-headline-800-line.md` on that branch.

TIP: 5f395c6a00fd381f911850364ffa45960b6e2335

`--check`'s lines:

```
ok docs/working/briefs/2026-12-02-log-row-62-headline-800-line.md 5f395c6a00fd381f911850364ffa45960b6e2335 e65ef3a06b52a06c2b6ce686c1ea4b972ea2e1ef
path docs/working/briefs/2026-12-02-log-row-62-headline-800-line.md M docs/decisions/log.md
path docs/working/briefs/2026-12-02-log-row-62-headline-800-line.md M docs/working/briefs/2026-12-02-log-row-62-headline-800-line.md
path docs/working/briefs/2026-12-02-log-row-62-headline-800-line.md A docs/working/research-2026-12-02-log-row-62-headline-800-line.md
rubric docs/working/briefs/2026-12-02-log-row-62-headline-800-line.md: none: docs/log-row-62-headline-800-line changes only docs/, so no rubric is needed
```

- **Blocks:** nothing.
- **Interim:** the branch waits at 5f395c6a.
- **If the answer differs:** nothing is redone.

### Q-392 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-01 · **Status:** OPEN

Install the release that carries the twelve changes you approved: build loops review with the code-review skill on every pass (Q-390), the Android egress profile's wording fixes (Q-388), the questions-script, feedback-script and write-guard fixes (Q-394), the review-fix discipline (Q-395), the land that carries or restores safe stray edits (Q-396), the gate's union merge of the override log (Q-402), pr-prep's size cap leaving generated output out (Q-403), the live-verify hook's comments (Q-401) one decision per owner entry in the dev-cycle skill (Q-399), the auto send-back at the cap skipping the cap gate (Q-404), the live-verify hook's wording fixes (Q-406), and the dev-cycle skill's shell-parking and `Fact-check runs` wording (Q-408).

**If you say no:** sessions keep running the image built from main 26824ebe (the release you installed for Q-374). Loops keep being told to use the code-review skill on every pass only by a line in each brief, the gate does not print a rubric's `Fact-check runs` line, any tracked edit left in the main checkout keeps stopping every land and merge until someone clears it at a terminal, and an approved branch that conflicts with main only in `docs/reviews/override-log.md` keeps going back to its loop. Nothing else waits on it.

- **Why it's yours:** the release runs on your host machine, not in a sandbox session.
- **C (the image's commit):** 26824ebefe9a97d955463af51f3679e9bf19b188 · **M (main):** 4dabe662c119b45694cfd9d98c907152dafd4cf5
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
- **Routine merges:** 49 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' 26824ebefe9a97d955463af51f3679e9bf19b188..4dabe662c119b45694cfd9d98c907152dafd4cf5`
- **Paths changed outside `docs/`:** `devcontainer-config/egress/android.txt`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/completion-signals.md`, `guides/devcontainer-setup.md`, `guides/harness-feedback.md`, `guides/pr-prep-quick-ref.md`, `guides/validation-gates.md`, `hooks/guard-trusted-writes.py`, `hooks/live-verify-gate.sh`, `scripts/build-loop.sh`, `scripts/d6.sh`, `scripts/harness-feedback.py`, `scripts/lib/landings.sh`, `scripts/lib/rubric-check.sh`, `scripts/lite-review.py`, `scripts/questions.sh`, `skills/code-review/SKILL.md`, `skills/code-review/references/chat-synthesis.md`, `skills/code-review/references/rubric.md`, `skills/dev-cycle/SKILL.md`, `workflows/pr-prep.md`, `workflows/review-fix-loop.md`, and 16 test files (and 174 under `docs/`, which the image does not carry).

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: right after the install and before any probe, send back three lines: the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'`. This release changes files under `devcontainer-config/` and `hooks/`, so the install re-blesses and the ask applies. (for watch Q-167, which waits for proof that a bless reads as a review, not a test)
- Ask: on the host, outside any container, run `b=$(mktemp); probe() { r=$(curl -sS -m 10 -o "$b" -w '%{http_code}' "$@" 2>&1); t=$(grep -o -i -m1 '<title>[^<]*' "$b" | head -c 50); echo "$r $t"; }; for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"; done; rm -f "$b"` and send back its five lines. (for watch Q-393, which waits to learn whether the Gradle plugin host's front end serves other sites by Host header, something the sandbox cannot test)

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "4dabe662c119b45694cfd9d98c907152dafd4cf5:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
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

