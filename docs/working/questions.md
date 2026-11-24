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
| [Q-369](#q-369--merge-2026-11-23-validation-gates-literal-pathspecs-59ffd11a856c) | you: judgment | Q-369: [1] | 2026-11-23 |
| [Q-370](#q-370--merge-2026-11-24-egress-android-probe-results-e7f23333e1db) | you: judgment | Q-370: [1] | 2026-11-24 |
| [Q-371](#q-371--merge-gate-2026-11-23-board-split-a10341da9823) | you: judgment | Q-371: [1] | 2026-11-24 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-367](#q-367--image-lag) | you: terminal | Install the release that carries two changes you approved: the digest's and the self-improvement loop's fir... | 2026-11-23 |
| [Q-368](#q-368--move-untracked-fact-check-output) | you: terminal | Q-368: done | 2026-11-23 |
<!-- index:end -->

## Open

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

### Q-367 · image-lag
**Needs:** you: terminal · **Opened:** 2026-11-23 · **Status:** OPEN

Install the release that carries two changes you approved: the digest's and the self-improvement loop's first-line reads no longer die of SIGPIPE under `set -e` (Q-366), and the report-findings eval fixes (Q-361).

**If you say no:** sessions keep running the image built from main cbc30acf (the release you installed for Q-336). Its digest can still end early when the roadmap names an entry and the open-questions list passes 64 KiB, and the self-improvement loop can still stop on a code-fact-check report with many `Replication:` lines. Nothing else waits on it.

- **C (the image's commit):** cbc30acf1cd233ba86dbe25e302133967c4fd769 · **M (main's commit):** 58efb6323289c6a78b983794574176452519c2a2
- **Merged without your review:** none (no commit from C to M was a build-loop self-merge).
- **What changes for you:**
  - b62a25c2 (you approved it, Q-366 [1]): `scripts/dev-cycle.sh` reads the open-questions list for each roadmap item through a here-string instead of `printf | awk`, and `scripts/self-improvement.sh` reads the first `Replication:` and `Commit:` lines with `sed`'s own quit instead of `| head -1`. Both pipes killed the writer with SIGPIPE on long input, which under `pipefail` and `set -e` ended the whole run (failure pattern FP-175). Tests in `test/scripts/dev-cycle.bats` and `test/code-review-gate.bats`.
  - 58efb632 (you approved it, Q-361 [1]): the report-findings fix (F8 to F12) lets five skills' committed eval reports land (business-plan-critique-moat, test-strategy, yglesias-critique, tech-debt-triage, fact-check): fixtures, expected verdicts and eval helpers under `test/skills/`, the reports themselves under each skill's `output/`, a graceful-decline test, and one new failure-pattern entry. Tests and test data only; it changes no gate code.
  - effb8587 (your own commit, 2026-11-23): plans the board's HTML page and cross-project answers file (a design note, a brief and a roadmap item); docs only, nothing the image carries.
  - The routine rest: 2 commits recording your answers files (cde633de, 7095f4c6) and 7 cycle lands (0d90357e, 8c8d81ce, 5cefb83c, a49ab14f, 28303729, 1ac9d071, 471d3b16).
- **The full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' cbc30acf..58efb632`
- **Paths changed outside `docs/`:** `scripts/dev-cycle.sh`, `scripts/self-improvement.sh`, `test/code-review-gate.bats`, `test/scripts/dev-cycle.bats`, `test/skills/business-plan-critique-moat/expected-verdicts.bash`, `test/skills/business-plan-critique-moat/output/tc-moat1-veterinary-booking.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat1-veterinary-booking.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat2-meal-planning-app.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat2-meal-planning-app.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat3-field-inspection-forms.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat3-field-inspection-forms.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat4-household-budgeting.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat4-household-budgeting.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat5-sales-call-notes.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat5-sales-call-notes.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat6-cold-chain-sensors.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat6-cold-chain-sensors.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat7-lab-compliance-software.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat7-lab-compliance-software.md.stamp`, `test/skills/code-fact-check-edge-cases.bats`, `test/skills/code-review-factcheck-replication.bats`, `test/skills/critic-dimensions.bash`, `test/skills/eval-helpers-graceful-decline.bats`, `test/skills/eval-helpers.bash`, `test/skills/fact-check-edge-cases.bats`, `test/skills/fact-check/eval-criteria.md`, `test/skills/fact-check/expected-verdicts.bash`, `test/skills/fact-check/fixtures/tc-7.2-no-claims.md`, `test/skills/fact-check/output/tc-1.1-specific-numbers.md.report.md`, `test/skills/fact-check/output/tc-1.1-specific-numbers.md.stamp`, `test/skills/fact-check/output/tc-1.2-named-policies.md.report.md`, `test/skills/fact-check/output/tc-1.2-named-policies.md.stamp`, `test/skills/fact-check/output/tc-1.3-attributed-facts.md.report.md`, `test/skills/fact-check/output/tc-1.3-attributed-facts.md.stamp`, `test/skills/fact-check/output/tc-1.4-causal-claims.md.report.md`, `test/skills/fact-check/output/tc-1.4-causal-claims.md.stamp`, `test/skills/fact-check/output/tc-1.5-comparisons.md.report.md`, `test/skills/fact-check/output/tc-1.5-comparisons.md.stamp`, `test/skills/fact-check/output/tc-1.6-anecdotes.md.report.md`, `test/skills/fact-check/output/tc-1.6-anecdotes.md.stamp`, `test/skills/fact-check/output/tc-2.1-accurate.md.report.md`, `test/skills/fact-check/output/tc-2.1-accurate.md.stamp`, `test/skills/fact-check/output/tc-2.2-mostly-accurate.md.report.md`, `test/skills/fact-check/output/tc-2.2-mostly-accurate.md.stamp`, `test/skills/fact-check/output/tc-2.3-disputed.md.report.md`, `test/skills/fact-check/output/tc-2.3-disputed.md.stamp`, `test/skills/fact-check/output/tc-2.4-inaccurate.md.report.md`, `test/skills/fact-check/output/tc-2.4-inaccurate.md.stamp`, `test/skills/fact-check/output/tc-2.5-unverified.md.report.md`, `test/skills/fact-check/output/tc-2.5-unverified.md.stamp`, `test/skills/fact-check/output/tc-3.1-opinions.md.report.md`, `test/skills/fact-check/output/tc-3.1-opinions.md.stamp`, `test/skills/fact-check/output/tc-3.2-predictions.md.report.md`, `test/skills/fact-check/output/tc-3.2-predictions.md.stamp`, `test/skills/fact-check/output/tc-3.3-mixed.md.report.md`, `test/skills/fact-check/output/tc-3.3-mixed.md.stamp`, `test/skills/fact-check/output/tc-4.1-misleading.md.report.md`, `test/skills/fact-check/output/tc-4.1-misleading.md.stamp`, `test/skills/fact-check/output/tc-4.2-conflated-stats.md.report.md`, `test/skills/fact-check/output/tc-4.2-conflated-stats.md.stamp`, `test/skills/fact-check/output/tc-5.1-multi-claim.md.report.md`, `test/skills/fact-check/output/tc-5.1-multi-claim.md.stamp`, `test/skills/fact-check/output/tc-6.1-accurate-weak-argument.md.report.md`, `test/skills/fact-check/output/tc-6.1-accurate-weak-argument.md.stamp`, `test/skills/fact-check/output/tc-6.3-obvious-but-wrong.md.report.md`, `test/skills/fact-check/output/tc-6.3-obvious-but-wrong.md.stamp`, `test/skills/fact-check/output/tc-7.1-empty.md.report.md`, `test/skills/fact-check/output/tc-7.1-empty.md.stamp`, `test/skills/fact-check/output/tc-7.2-no-claims.md.report.md`, `test/skills/fact-check/output/tc-7.2-no-claims.md.stamp`, `test/skills/fact-check/output/tc-7.3-binary-content.md.report.md`, `test/skills/fact-check/output/tc-7.3-binary-content.md.stamp`, `test/skills/fact-check/output/tc-7.4-extremely-short.md.report.md`, `test/skills/fact-check/output/tc-7.4-extremely-short.md.stamp`, `test/skills/tech-debt-triage/eval-criteria.md`, `test/skills/tech-debt-triage/expected-verdicts.bash`, `test/skills/tech-debt-triage/fixtures/tc-td2-statement-renderer.md`, `test/skills/tech-debt-triage/output/tc-td1-discount-rules.md.report.md`, `test/skills/tech-debt-triage/output/tc-td1-discount-rules.md.stamp`, `test/skills/tech-debt-triage/output/tc-td2-statement-renderer.md.report.md`, `test/skills/tech-debt-triage/output/tc-td2-statement-renderer.md.stamp`, `test/skills/tech-debt-triage/output/tc-td3-nightly-reconciliation.md.report.md`, `test/skills/tech-debt-triage/output/tc-td3-nightly-reconciliation.md.stamp`, `test/skills/tech-debt-triage/output/tc-td4-postcode-validation.md.report.md`, `test/skills/tech-debt-triage/output/tc-td4-postcode-validation.md.stamp`, `test/skills/tech-debt-triage/output/tc-td5-vat-rate-tables.md.report.md`, `test/skills/tech-debt-triage/output/tc-td5-vat-rate-tables.md.stamp`, `test/skills/tech-debt-triage/output/tc-td6-job-queue.md.report.md`, `test/skills/tech-debt-triage/output/tc-td6-job-queue.md.stamp`, `test/skills/test-strategy/eval-criteria.md`, `test/skills/test-strategy/expected-verdicts.bash`, `test/skills/test-strategy/fixtures/tc-ts6-duration-parser.py`, `test/skills/test-strategy/output/tc-ts1-installment-split.py.report.md`, `test/skills/test-strategy/output/tc-ts1-installment-split.py.stamp`, `test/skills/test-strategy/output/tc-ts2-webhook-client.go.report.md`, `test/skills/test-strategy/output/tc-ts2-webhook-client.go.stamp`, `test/skills/test-strategy/output/tc-ts3-nightly-export-schedule.py.report.md`, `test/skills/test-strategy/output/tc-ts3-nightly-export-schedule.py.stamp`, `test/skills/test-strategy/output/tc-ts4-token-cache.ts.report.md`, `test/skills/test-strategy/output/tc-ts4-token-cache.ts.stamp`, `test/skills/test-strategy/output/tc-ts5-order-sync.py.report.md`, `test/skills/test-strategy/output/tc-ts5-order-sync.py.stamp`, `test/skills/test-strategy/output/tc-ts6-duration-parser.py.report.md`, `test/skills/test-strategy/output/tc-ts6-duration-parser.py.stamp`, `test/skills/yglesias-critique/dimensions.bats`, `test/skills/yglesias-critique/output/tc-ygl1-class-size-cap.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl1-class-size-cap.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl2-down-payment-grants.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl2-down-payment-grants.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl3-rail-extension.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl3-rail-extension.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl4-apprenticeship-guarantee.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl4-apprenticeship-guarantee.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl5-regional-housing-portal.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl5-regional-housing-portal.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl6-parking-minimums.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl6-parking-minimums.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl7-library-fines.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl7-library-fines.md.stamp` (plus 19 paths under `docs/`, which the image does not carry).

**Where:** on the host, in your claude-workflows checkout at main's tip, then start a new sandbox session. The paste refuses, saying why, if the checkout is not at main's tip or the gate code changed after M:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "58efb6323289c6a78b983794574176452519c2a2:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Send back:** `Q-367: done`.
- **Interim:** the image's gate (cbc30acf) runs; the change only fixes an early exit on large input, which has not happened here.

### Q-368 · move-untracked-fact-check-output
**Needs:** you: terminal · **Opened:** 2026-11-23 · **Status:** ANSWERED
Q-368: done

Move the untracked folder `test/skills/fact-check/output/` out of your main checkout `/workspace`, so the report-findings merge you approved (Q-361 [1]) can land.

**If you say no:** the gate keeps refusing that merge every iteration (it will not overwrite untracked files in the checkout that has main checked out), so the report suites of five skills (business-plan-critique-moat, test-strategy, yglesias-critique, tech-debt-triage and fact-check) stay NOT RUN in every health check.

- **Why it's yours:** the folder holds files no commit has: the fact-check reports from the Q-332 host run, which you then dropped (Q-332: drop). The cycle never deletes or moves your untracked files.
- **Read:** the brief `docs/working/briefs/2026-11-20-report-findings-f8-f12.md`; the refusal, quoted on the `7.` lines of `docs/working/cycles/cycle-2026-11-21.md` and today's record: `the worktree with the default branch checked out holds an untracked or ignored test/skills/fact-check/output/tc-1.5-comparisons.md.report.md, a path the merge adds`.

This moves the folder aside, keeping every file, to `/workspace/.worktrees/fact-check-output-2026-11-23`, which git ignores (delete it there yourself once you are sure you do not want it). Run it in a sandbox session (type `!` before it), or on the host with your checkout's path in place of `/workspace`:

```
mv /workspace/test/skills/fact-check/output /workspace/.worktrees/fact-check-output-2026-11-23
```

- **Send back:** `Q-368: done`; the next iteration retries the approved merge (Q-361) at once.
- **Interim:** the approved merge is retried each iteration and refused; nothing else waits.

### Q-369 · merge-2026-11-23-validation-gates-literal-pathspecs-59ffd11a856c
**Needs:** you: judgment · **Opened:** 2026-11-23 · **Status:** ANSWERED
Q-369: [1]

Merge the one-paragraph guide fix that names the commit helper's literal-pathspecs guard?

**If you say no:** `guides/validation-gates.md` keeps listing the self-improvement commit helper's hardening without this one guard, so a reader takes that `git add` to have no such guard. Nothing else waits on it.

The change adds two sentences to Gate 1a's "Who commits" paragraph in `guides/validation-gates.md`, the guide to the self-improvement loop's merge gates. Gate 1a is the check that a branch has a commit. The sentences say that the helper `si_commit_child_work` turns literal pathspecs off (`GIT_LITERAL_PATHSPECS=0`) for its one `git add` only. They also say why. The add excludes the commit-message file with `:(exclude)`, which is pathspec syntax, so with literal pathspecs inherited on, git reads it as a file name and refuses the add. That guard moved into the lib with Q-348 [1] (merged 2c388cfc). The loop ran a scratch-repo probe and saw that refusal itself (`fatal: pathspec ':(exclude).si-commit-msg' did not match any files`, exit 128). No code changes.

- **Read:** the diff, `git diff 8c8d81ce 59ffd11a -- guides/validation-gates.md`; the loop's research doc, `docs/working/research-2026-11-23-validation-gates-literal-pathspecs.md` on the branch; the brief, `docs/working/briefs/2026-11-23-validation-gates-literal-pathspecs.md`.
- **Tests (the loop's report):** the three suites that read `guides/` pass; `scripts/run-tests.sh` 2766 of 2766 ok; hermeticity lint passes; `confine-tests.sh --probe` exit 3 (no confinement primitive here). One fresh reviewer found nothing at medium or above; the loop fixed its two nits.
- **Not in this change (the loop's note):** the same paragraph also leaves out that the helper drops `GIT_INDEX_FILE`, `GIT_OBJECT_DIRECTORY` and `GIT_ALTERNATE_OBJECT_DIRECTORIES` from git's environment (`scripts/lib/si-commit.sh:88`). That is a missing detail, not a wrong claim. It is filed as an Idea, not built.

TIP: 59ffd11a856c08e91cd68c5a4fc4ae2d2cc0d759

`--check`'s lines:

```
ok docs/working/briefs/2026-11-23-validation-gates-literal-pathspecs.md 59ffd11a856c08e91cd68c5a4fc4ae2d2cc0d759 7b736ada26af42a560f38adc2115467e26e5939b
path docs/working/briefs/2026-11-23-validation-gates-literal-pathspecs.md M docs/working/briefs/2026-11-23-validation-gates-literal-pathspecs.md
path docs/working/briefs/2026-11-23-validation-gates-literal-pathspecs.md A docs/working/research-2026-11-23-validation-gates-literal-pathspecs.md
path docs/working/briefs/2026-11-23-validation-gates-literal-pathspecs.md M guides/validation-gates.md
rubric docs/working/briefs/2026-11-23-validation-gates-literal-pathspecs.md: none: docs/validation-gates-literal-pathspecs changes 1 paths outside docs/ and adds or changes no code-review rubric under docs/reviews/
```

The `rubric ... none` line is advisory: the loop recorded its review in the research doc, not as a rubric under `docs/reviews/`. No path is an instruction or prompt file, a dot path or gate code.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges tip 59ffd11a next iteration. | One line. | Revert one docs-only merge. |
| **[2] drop** | The brief closes; the guide stays as it is. | One line. | The guide keeps the gap. |
| **[3] changes needed** | Your note goes back to the loop. | One line plus the note. | Another loop run. |

- **Interim:** the branch waits unmerged.



### Q-370 · merge-2026-11-24-egress-android-probe-results-e7f23333e1db
**Needs:** you: judgment · **Opened:** 2026-11-24 · **Status:** ANSWERED
Q-370: [1]

Merge the comment-only fix that records the plugin-portal probe results in the android egress list?

**If you say no:** `devcontainer-config/egress/android.txt` keeps saying the fronting probe for `plugins-artifacts.gradle.org` is "NOT YET PROBED" and queued, though it ran on 2026-11-07, and the guide says the same. No host is allowed or refused differently either way.

The change rewrites one comment in `devcontainer-config/egress/android.txt`, the list of hosts an `android`-profile sandbox may reach. It now says that a host test on 2026-11-07 asked `plugins-artifacts.gradle.org` (the Gradle plugin portal's download host) for four other sites, and all four got 403, so the name cannot be used to reach other sites (domain fronting). It also says herald's check of 2026-11-20 found the 2026-10-28 resolver fix holding. Both results are Q-255's, the herald egress-fix check you answered "passed". The matching bullet in `guides/cc-isolated-usage.md` gets the same result. No host line changed.

- **Why a review:** an egress list is an enforcement file. The commits carry `Live-verified: no`, since a sandbox cannot run the re-bless.
- **Host step once it merges:** the edit changes the blessed hash of the list, so the next release's install (`devcontainer-config/install.sh`) re-blesses it; watch Q-167 (the post-install host checks) then asks for that bless's hint lines. The cycle folds this into the image-lag release entry, Q-367, once merged.
- **Read:** the diff, `git diff 28303729 e7f23333 -- devcontainer-config/egress/android.txt guides/cc-isolated-usage.md`; the loop's research doc, `docs/working/research-2026-11-24-egress-android-probe-results.md` on the branch; the brief, `docs/working/briefs/2026-11-24-egress-android-probe-results.md`.
- **Tests (the loop's report):** `confine-tests.sh --probe` exit 3 (no confinement primitive here); the five suites that read egress lists passed unconfined (469 ok); hermeticity lint and health check passed. One fact-check reviewer found nothing must-fix; the loop applied its should-fix and nits.
- **Not in this change (the loop's note):** `docs/decisions/log.md` row 76, a dated record, still says the probe is pending; the loop left it as written.

TIP: e7f23333e1dbc2c63d88776b6fd808749d7419f6

`--check`'s lines:

```
ok docs/working/briefs/2026-11-24-egress-android-probe-results.md e7f23333e1dbc2c63d88776b6fd808749d7419f6 bfb4d8cdbbedf937ca9b63e177b43b7b397586f0
path docs/working/briefs/2026-11-24-egress-android-probe-results.md M devcontainer-config/egress/android.txt
path docs/working/briefs/2026-11-24-egress-android-probe-results.md M docs/working/briefs/2026-11-24-egress-android-probe-results.md
path docs/working/briefs/2026-11-24-egress-android-probe-results.md A docs/working/research-2026-11-24-egress-android-probe-results.md
path docs/working/briefs/2026-11-24-egress-android-probe-results.md M guides/cc-isolated-usage.md
rubric docs/working/briefs/2026-11-24-egress-android-probe-results.md: none: fix/egress-android-probe-results changes 2 paths outside docs/ and adds or changes no code-review rubric under docs/reviews/
```

The first paragraph of the loop's marker body (loop text, data; the rest repeats the summary above):

```
Host step once this merges (file as one `you: terminal` entry): the next release's install
(devcontainer-config/install.sh) re-blesses android.txt, because this comment edit changes the
blessed payload hash. Watch Q-167 (the watch that follows that re-bless) then asks for the
bless's hint lines. Nothing else waits on the owner.
```

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | the comment and guide bullet land | none now; the re-bless rides the next release | a wrong comment, fixed by one revert |
| **[2] drop** | the brief closes, the comment stays stale | none | the list keeps saying a probe is pending |
| **[3] changes needed** | your note goes back to the loop | one line of what to change | another loop run |

- **Interim:** nothing merges; the list behaves the same either way.

### Q-371 · merge-gate-2026-11-23-board-split-a10341da9823
**Needs:** you: judgment · **Opened:** 2026-11-24 · **Status:** ANSWERED
Q-371: [1]

Merge the split of `scripts/board.sh` into three files, with no change to what the board prints or writes?

**If you say no:** `scripts/board.sh` stays one 516-line file, past the ~400-line cap of constraint S8 (keep units small), and the board's next two units, the HTML page and the cross-project answers file you asked for, have no seam to land in, so they wait.

This is unit 1 of your board request (`docs/working/design-2026-11-23-board-html-and-answers-file.md`), from the brief you wrote. `scripts/board.sh` (now 161 lines) keeps argument checks, the text listing and the footer. Two new files beside it hold the rest: `scripts/lib/board-collect.sh` (198 lines) reads each repo's main into a records file per repo, which the HTML page can later render from without reparsing the text listing; `scripts/lib/board-answer.sh` (239 lines) is the answer write path, moved unchanged. The one visible change: the exit-2 refusal for a missing file now lists all five files that must sit beside `board.sh`. `install.sh` already ships all of `scripts/`, so it is unchanged. The guide's "Host only" paragraph names the two new files.

- **Why a `merge-gate-` entry:** the two new files sit under `scripts/lib/`, which the gate treats as its own code by path (GATE_CODE, the paths the self-merge floor never lands). They are the board's helpers, not the gate's: nothing in `build-loop.sh`, `dev-cycle.sh` or `d6.sh` sources them. Once merged they reach sessions with the next release, and the image-lag entry Q-367 will list them.
- **What an attacker would want here:** text from another repo's questions files or answers reaching a shell as code, through the records file the collector now writes (tab-separated fields ending in a NUL). A repo's text is outside data to the board; the loop's tests check the records byte for byte against the old output.
- **Read:** the diff, `git diff 1ac9d071 a10341da -- scripts/ test/ guides/`; the loop's research doc (why this seam), `docs/working/research-2026-11-23-board-split.md` on the branch; the review rubric, `docs/reviews/code-review-rubric-2026-11-23-board-split.md` on the branch; the brief, `docs/working/briefs/2026-11-23-board-split.md`.
- **Tests (the loop's report):** `test/scripts/board.bats` 45 of 45; two existing tests changed only to name where moved code lives; four added (a missing library refuses with exit 2 and moves no ref; the listing byte for byte; a read that stops part way; a full block byte for byte). Both byte-for-byte tests also pass against the old `board.sh`, and a reviewer replayed 113 logged board calls on old and new with matching output apart from the refusal wording and commit hashes. Hermeticity lint and health check passed; `confine-tests.sh --probe` exit 3 (no confinement primitive here).
- **Review:** two fresh passes, no red; two amber test gaps from pass 1, both fixed and tested.
- **Not in this change (the loop's note):** the brief's Status line went to done in 6fbae30d, one commit before the last (a docs-only research-doc update), not in the final change as the brief asked. The gate read it as done.

TIP: a10341da9823b1cb7f539d3cf0c1523393995109

`--check`'s lines:

```
ok docs/working/briefs/2026-11-23-board-split.md a10341da9823b1cb7f539d3cf0c1523393995109 5d50d364e8d59363cef055db7d6dce261b790205
path docs/working/briefs/2026-11-23-board-split.md A docs/reviews/code-review-rubric-2026-11-23-board-split.md
path docs/working/briefs/2026-11-23-board-split.md M docs/working/briefs/2026-11-23-board-split.md
path docs/working/briefs/2026-11-23-board-split.md A docs/working/research-2026-11-23-board-split.md
path docs/working/briefs/2026-11-23-board-split.md M guides/cross-project-board.md
path docs/working/briefs/2026-11-23-board-split.md M scripts/board.sh
path docs/working/briefs/2026-11-23-board-split.md A scripts/lib/board-answer.sh
path docs/working/briefs/2026-11-23-board-split.md A scripts/lib/board-collect.sh
path docs/working/briefs/2026-11-23-board-split.md M test/scripts/board.bats
rubric docs/working/briefs/2026-11-23-board-split.md: clean docs/reviews/code-review-rubric-2026-11-23-board-split.md: 0 red and 2 amber rows, none open
```

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | the split lands; units 2 and 3 get briefed next | none now; it reaches the host with the next release | a board regression, undone by one revert |
| **[2] drop** | the brief closes; `board.sh` stays one file | none | the HTML page and answers file have no seam |
| **[3] changes needed** | your note goes back to the loop | one line of what to change | another loop run |

- **Blocks:** Now "Owner request: the board's HTML page and cross-project answers file" (units 2 and 3) and Now "re-check decision 040", which rides with their briefs.
- **Interim:** nothing merges; the installed board is unchanged.
