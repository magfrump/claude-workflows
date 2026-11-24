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
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-367](#q-367--image-lag) | you: terminal | Install the release that carries the five changes you approved since the last one (Q-361, Q-366, Q-369, Q-3... | 2026-11-23 |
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

Install the release that carries the five changes you approved since the last one (Q-361, Q-366, Q-369, Q-370, Q-371); it also re-blesses the android egress list, whose comment changed (Q-370).

**If you say no:** sessions keep running the image built from main cbc30acf (the release you installed for Q-336). Its digest can still end early when the roadmap names an entry and the open-questions list passes 64 KiB, and the self-improvement loop can still stop on a code-fact-check report with many `Replication:` lines. Nothing else waits on it.

- **C (the image's commit):** cbc30acf1cd233ba86dbe25e302133967c4fd769 · **M (main's commit):** 7df8055c534d9f05f1188928aa05c6581f32736c
- **Merged without your review:** none (no commit from C to M was a build-loop self-merge).
- **What changes for you:**
  - b62a25c2 (you approved it, Q-366 [1]): `scripts/dev-cycle.sh` reads the open-questions list for each roadmap item through a here-string instead of `printf | awk`, and `scripts/self-improvement.sh` reads the first `Replication:` and `Commit:` lines with `sed`'s own quit instead of `| head -1`. Both pipes killed the writer with SIGPIPE on long input, which under `pipefail` and `set -e` ended the whole run (failure pattern FP-175). Tests in `test/scripts/dev-cycle.bats` and `test/code-review-gate.bats`.
  - 58efb632 (you approved it, Q-361 [1]): the report-findings fix (F8 to F12) lets five skills' committed eval reports land (business-plan-critique-moat, test-strategy, yglesias-critique, tech-debt-triage, fact-check): fixtures, expected verdicts and eval helpers under `test/skills/`, the reports themselves under each skill's `output/`, a graceful-decline test, and one new failure-pattern entry. Tests and test data only; it changes no gate code.
  - 7df8055c (you approved it, Q-371 [1]): `scripts/board.sh` split into three files, `scripts/lib/board-collect.sh` and `scripts/lib/board-answer.sh` beside it; the board prints and writes the same, except that its missing-file refusal names all five files. The two new files sit under `scripts/lib/`, which counts as gate code by path, though no gate script uses them.
  - 65c65bc5 (you approved it, Q-370 [1]): `devcontainer-config/egress/android.txt` records the plugin-portal probe results in its comment, and `guides/cc-isolated-usage.md` the same; no host line changed. The comment changes the list's blessed hash, so this install re-blesses it, and watch Q-167 (the post-install host checks) then asks for that bless's hint lines.
  - f96bdadd (you approved it, Q-369 [1]): two sentences in `guides/validation-gates.md`; docs only for the image's purposes (`guides/` ships, but it is prose).
  - effb8587 (your own commit, 2026-11-23): plans the board's HTML page and cross-project answers file (a design note, a brief and a roadmap item); docs only, nothing the image carries.
  - The routine rest: 2 commits recording your answers files (cde633de, 7095f4c6) and 8 cycle lands (0d90357e, 8c8d81ce, 5cefb83c, a49ab14f, 28303729, 1ac9d071, 471d3b16, ecb6a3e7).
- **The full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' cbc30acf..7df8055c`
- **Paths changed outside `docs/`:** `devcontainer-config/egress/android.txt`, `guides/cc-isolated-usage.md`, `guides/cross-project-board.md`, `guides/validation-gates.md`, `scripts/board.sh`, `scripts/dev-cycle.sh`, `scripts/lib/board-answer.sh`, `scripts/lib/board-collect.sh`, `scripts/self-improvement.sh`, `test/code-review-gate.bats`, `test/scripts/board.bats`, `test/scripts/dev-cycle.bats`, `test/skills/business-plan-critique-moat/expected-verdicts.bash`, `test/skills/business-plan-critique-moat/output/tc-moat1-veterinary-booking.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat1-veterinary-booking.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat2-meal-planning-app.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat2-meal-planning-app.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat3-field-inspection-forms.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat3-field-inspection-forms.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat4-household-budgeting.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat4-household-budgeting.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat5-sales-call-notes.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat5-sales-call-notes.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat6-cold-chain-sensors.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat6-cold-chain-sensors.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat7-lab-compliance-software.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat7-lab-compliance-software.md.stamp`, `test/skills/code-fact-check-edge-cases.bats`, `test/skills/code-review-factcheck-replication.bats`, `test/skills/critic-dimensions.bash`, `test/skills/eval-helpers-graceful-decline.bats`, `test/skills/eval-helpers.bash`, `test/skills/fact-check-edge-cases.bats`, `test/skills/fact-check/eval-criteria.md`, `test/skills/fact-check/expected-verdicts.bash`, `test/skills/fact-check/fixtures/tc-7.2-no-claims.md`, `test/skills/fact-check/output/tc-1.1-specific-numbers.md.report.md`, `test/skills/fact-check/output/tc-1.1-specific-numbers.md.stamp`, `test/skills/fact-check/output/tc-1.2-named-policies.md.report.md`, `test/skills/fact-check/output/tc-1.2-named-policies.md.stamp`, `test/skills/fact-check/output/tc-1.3-attributed-facts.md.report.md`, `test/skills/fact-check/output/tc-1.3-attributed-facts.md.stamp`, `test/skills/fact-check/output/tc-1.4-causal-claims.md.report.md`, `test/skills/fact-check/output/tc-1.4-causal-claims.md.stamp`, `test/skills/fact-check/output/tc-1.5-comparisons.md.report.md`, `test/skills/fact-check/output/tc-1.5-comparisons.md.stamp`, `test/skills/fact-check/output/tc-1.6-anecdotes.md.report.md`, `test/skills/fact-check/output/tc-1.6-anecdotes.md.stamp`, `test/skills/fact-check/output/tc-2.1-accurate.md.report.md`, `test/skills/fact-check/output/tc-2.1-accurate.md.stamp`, `test/skills/fact-check/output/tc-2.2-mostly-accurate.md.report.md`, `test/skills/fact-check/output/tc-2.2-mostly-accurate.md.stamp`, `test/skills/fact-check/output/tc-2.3-disputed.md.report.md`, `test/skills/fact-check/output/tc-2.3-disputed.md.stamp`, `test/skills/fact-check/output/tc-2.4-inaccurate.md.report.md`, `test/skills/fact-check/output/tc-2.4-inaccurate.md.stamp`, `test/skills/fact-check/output/tc-2.5-unverified.md.report.md`, `test/skills/fact-check/output/tc-2.5-unverified.md.stamp`, `test/skills/fact-check/output/tc-3.1-opinions.md.report.md`, `test/skills/fact-check/output/tc-3.1-opinions.md.stamp`, `test/skills/fact-check/output/tc-3.2-predictions.md.report.md`, `test/skills/fact-check/output/tc-3.2-predictions.md.stamp`, `test/skills/fact-check/output/tc-3.3-mixed.md.report.md`, `test/skills/fact-check/output/tc-3.3-mixed.md.stamp`, `test/skills/fact-check/output/tc-4.1-misleading.md.report.md`, `test/skills/fact-check/output/tc-4.1-misleading.md.stamp`, `test/skills/fact-check/output/tc-4.2-conflated-stats.md.report.md`, `test/skills/fact-check/output/tc-4.2-conflated-stats.md.stamp`, `test/skills/fact-check/output/tc-5.1-multi-claim.md.report.md`, `test/skills/fact-check/output/tc-5.1-multi-claim.md.stamp`, `test/skills/fact-check/output/tc-6.1-accurate-weak-argument.md.report.md`, `test/skills/fact-check/output/tc-6.1-accurate-weak-argument.md.stamp`, `test/skills/fact-check/output/tc-6.3-obvious-but-wrong.md.report.md`, `test/skills/fact-check/output/tc-6.3-obvious-but-wrong.md.stamp`, `test/skills/fact-check/output/tc-7.1-empty.md.report.md`, `test/skills/fact-check/output/tc-7.1-empty.md.stamp`, `test/skills/fact-check/output/tc-7.2-no-claims.md.report.md`, `test/skills/fact-check/output/tc-7.2-no-claims.md.stamp`, `test/skills/fact-check/output/tc-7.3-binary-content.md.report.md`, `test/skills/fact-check/output/tc-7.3-binary-content.md.stamp`, `test/skills/fact-check/output/tc-7.4-extremely-short.md.report.md`, `test/skills/fact-check/output/tc-7.4-extremely-short.md.stamp`, `test/skills/tech-debt-triage/eval-criteria.md`, `test/skills/tech-debt-triage/expected-verdicts.bash`, `test/skills/tech-debt-triage/fixtures/tc-td2-statement-renderer.md`, `test/skills/tech-debt-triage/output/tc-td1-discount-rules.md.report.md`, `test/skills/tech-debt-triage/output/tc-td1-discount-rules.md.stamp`, `test/skills/tech-debt-triage/output/tc-td2-statement-renderer.md.report.md`, `test/skills/tech-debt-triage/output/tc-td2-statement-renderer.md.stamp`, `test/skills/tech-debt-triage/output/tc-td3-nightly-reconciliation.md.report.md`, `test/skills/tech-debt-triage/output/tc-td3-nightly-reconciliation.md.stamp`, `test/skills/tech-debt-triage/output/tc-td4-postcode-validation.md.report.md`, `test/skills/tech-debt-triage/output/tc-td4-postcode-validation.md.stamp`, `test/skills/tech-debt-triage/output/tc-td5-vat-rate-tables.md.report.md`, `test/skills/tech-debt-triage/output/tc-td5-vat-rate-tables.md.stamp`, `test/skills/tech-debt-triage/output/tc-td6-job-queue.md.report.md`, `test/skills/tech-debt-triage/output/tc-td6-job-queue.md.stamp`, `test/skills/test-strategy/eval-criteria.md`, `test/skills/test-strategy/expected-verdicts.bash`, `test/skills/test-strategy/fixtures/tc-ts6-duration-parser.py`, `test/skills/test-strategy/output/tc-ts1-installment-split.py.report.md`, `test/skills/test-strategy/output/tc-ts1-installment-split.py.stamp`, `test/skills/test-strategy/output/tc-ts2-webhook-client.go.report.md`, `test/skills/test-strategy/output/tc-ts2-webhook-client.go.stamp`, `test/skills/test-strategy/output/tc-ts3-nightly-export-schedule.py.report.md`, `test/skills/test-strategy/output/tc-ts3-nightly-export-schedule.py.stamp`, `test/skills/test-strategy/output/tc-ts4-token-cache.ts.report.md`, `test/skills/test-strategy/output/tc-ts4-token-cache.ts.stamp`, `test/skills/test-strategy/output/tc-ts5-order-sync.py.report.md`, `test/skills/test-strategy/output/tc-ts5-order-sync.py.stamp`, `test/skills/test-strategy/output/tc-ts6-duration-parser.py.report.md`, `test/skills/test-strategy/output/tc-ts6-duration-parser.py.stamp`, `test/skills/yglesias-critique/dimensions.bats`, `test/skills/yglesias-critique/output/tc-ygl1-class-size-cap.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl1-class-size-cap.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl2-down-payment-grants.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl2-down-payment-grants.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl3-rail-extension.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl3-rail-extension.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl4-apprenticeship-guarantee.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl4-apprenticeship-guarantee.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl5-regional-housing-portal.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl5-regional-housing-portal.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl6-parking-minimums.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl6-parking-minimums.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl7-library-fines.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl7-library-fines.md.stamp` (plus 23 paths under `docs/`, which the image does not carry).

**Where:** on the host, in your claude-workflows checkout at main's tip, then start a new sandbox session. The paste refuses, saying why, if the checkout is not at main's tip or the gate code changed after M:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "7df8055c534d9f05f1188928aa05c6581f32736c:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Send back:** `Q-367: done`.
- **Interim:** the image's gate (cbc30acf) runs; the change only fixes an early exit on large input, which has not happened here.

