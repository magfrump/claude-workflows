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
| [Q-372](#q-372--merge-gate-2026-11-24-board-html-caeebb892cf4) | you: judgment | Merge `board.sh html [OUT]`, the board's static read-only HTML page? | 2026-11-24 |
| [Q-373](#q-373--merge-gate-2026-11-24-board-answer-file-fcc19d63ad21) | you: judgment | Merge `board.sh answer-file FILE [--dry-run]`, which answers questions across all projects from one saved b... | 2026-11-24 |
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

- **C (the image's commit):** cbc30acf1cd233ba86dbe25e302133967c4fd769 · **M (main's commit):** b00c03af4302b8a979e526da143735cc6c0cf583
- **Merged without your review:** none (no commit from C to M was a build-loop self-merge).
- **What changes for you:**
  - b62a25c2 (you approved it, Q-366 [1]): `scripts/dev-cycle.sh` reads the open-questions list for each roadmap item through a here-string instead of `printf | awk`, and `scripts/self-improvement.sh` reads the first `Replication:` and `Commit:` lines with `sed`'s own quit instead of `| head -1`. Both pipes killed the writer with SIGPIPE on long input, which under `pipefail` and `set -e` ended the whole run (failure pattern FP-175). Tests in `test/scripts/dev-cycle.bats` and `test/code-review-gate.bats`.
  - 58efb632 (you approved it, Q-361 [1]): the report-findings fix (F8 to F12) lets five skills' committed eval reports land (business-plan-critique-moat, test-strategy, yglesias-critique, tech-debt-triage, fact-check): fixtures, expected verdicts and eval helpers under `test/skills/`, the reports themselves under each skill's `output/`, a graceful-decline test, and one new failure-pattern entry. Tests and test data only; it changes no gate code.
  - 7df8055c (you approved it, Q-371 [1]): `scripts/board.sh` split into three files, `scripts/lib/board-collect.sh` and `scripts/lib/board-answer.sh` beside it; the board prints and writes the same, except that its missing-file refusal names all five files. The two new files sit under `scripts/lib/`, which counts as gate code by path, though no gate script uses them.
  - 65c65bc5 (you approved it, Q-370 [1]): `devcontainer-config/egress/android.txt` records the plugin-portal probe results in its comment, and `guides/cc-isolated-usage.md` the same; no host line changed. The comment changes the list's blessed hash, so this install re-blesses it, and watch Q-167 (the post-install host checks) then asks for that bless's hint lines.
  - f96bdadd (you approved it, Q-369 [1]): two sentences in `guides/validation-gates.md`; docs only for the image's purposes (`guides/` ships, but it is prose).
  - effb8587 (your own commit, 2026-11-23): plans the board's HTML page and cross-project answers file (a design note, a brief and a roadmap item); docs only, nothing the image carries.
  - The routine rest: 2 commits recording your answers files (cde633de, 7095f4c6) and 11 cycle lands (0d90357e, 8c8d81ce, 5cefb83c, a49ab14f, 28303729, 1ac9d071, 471d3b16, ecb6a3e7, ad2dcd30, 9ab7ae14, b00c03af).
- **The full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' cbc30acf..b00c03af`
- **Paths changed outside `docs/`:** `devcontainer-config/egress/android.txt`, `guides/cc-isolated-usage.md`, `guides/cross-project-board.md`, `guides/validation-gates.md`, `scripts/board.sh`, `scripts/dev-cycle.sh`, `scripts/lib/board-answer.sh`, `scripts/lib/board-collect.sh`, `scripts/self-improvement.sh`, `test/code-review-gate.bats`, `test/scripts/board.bats`, `test/scripts/dev-cycle.bats`, `test/skills/business-plan-critique-moat/expected-verdicts.bash`, `test/skills/business-plan-critique-moat/output/tc-moat1-veterinary-booking.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat1-veterinary-booking.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat2-meal-planning-app.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat2-meal-planning-app.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat3-field-inspection-forms.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat3-field-inspection-forms.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat4-household-budgeting.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat4-household-budgeting.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat5-sales-call-notes.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat5-sales-call-notes.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat6-cold-chain-sensors.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat6-cold-chain-sensors.md.stamp`, `test/skills/business-plan-critique-moat/output/tc-moat7-lab-compliance-software.md.report.md`, `test/skills/business-plan-critique-moat/output/tc-moat7-lab-compliance-software.md.stamp`, `test/skills/code-fact-check-edge-cases.bats`, `test/skills/code-review-factcheck-replication.bats`, `test/skills/critic-dimensions.bash`, `test/skills/eval-helpers-graceful-decline.bats`, `test/skills/eval-helpers.bash`, `test/skills/fact-check-edge-cases.bats`, `test/skills/fact-check/eval-criteria.md`, `test/skills/fact-check/expected-verdicts.bash`, `test/skills/fact-check/fixtures/tc-7.2-no-claims.md`, `test/skills/fact-check/output/tc-1.1-specific-numbers.md.report.md`, `test/skills/fact-check/output/tc-1.1-specific-numbers.md.stamp`, `test/skills/fact-check/output/tc-1.2-named-policies.md.report.md`, `test/skills/fact-check/output/tc-1.2-named-policies.md.stamp`, `test/skills/fact-check/output/tc-1.3-attributed-facts.md.report.md`, `test/skills/fact-check/output/tc-1.3-attributed-facts.md.stamp`, `test/skills/fact-check/output/tc-1.4-causal-claims.md.report.md`, `test/skills/fact-check/output/tc-1.4-causal-claims.md.stamp`, `test/skills/fact-check/output/tc-1.5-comparisons.md.report.md`, `test/skills/fact-check/output/tc-1.5-comparisons.md.stamp`, `test/skills/fact-check/output/tc-1.6-anecdotes.md.report.md`, `test/skills/fact-check/output/tc-1.6-anecdotes.md.stamp`, `test/skills/fact-check/output/tc-2.1-accurate.md.report.md`, `test/skills/fact-check/output/tc-2.1-accurate.md.stamp`, `test/skills/fact-check/output/tc-2.2-mostly-accurate.md.report.md`, `test/skills/fact-check/output/tc-2.2-mostly-accurate.md.stamp`, `test/skills/fact-check/output/tc-2.3-disputed.md.report.md`, `test/skills/fact-check/output/tc-2.3-disputed.md.stamp`, `test/skills/fact-check/output/tc-2.4-inaccurate.md.report.md`, `test/skills/fact-check/output/tc-2.4-inaccurate.md.stamp`, `test/skills/fact-check/output/tc-2.5-unverified.md.report.md`, `test/skills/fact-check/output/tc-2.5-unverified.md.stamp`, `test/skills/fact-check/output/tc-3.1-opinions.md.report.md`, `test/skills/fact-check/output/tc-3.1-opinions.md.stamp`, `test/skills/fact-check/output/tc-3.2-predictions.md.report.md`, `test/skills/fact-check/output/tc-3.2-predictions.md.stamp`, `test/skills/fact-check/output/tc-3.3-mixed.md.report.md`, `test/skills/fact-check/output/tc-3.3-mixed.md.stamp`, `test/skills/fact-check/output/tc-4.1-misleading.md.report.md`, `test/skills/fact-check/output/tc-4.1-misleading.md.stamp`, `test/skills/fact-check/output/tc-4.2-conflated-stats.md.report.md`, `test/skills/fact-check/output/tc-4.2-conflated-stats.md.stamp`, `test/skills/fact-check/output/tc-5.1-multi-claim.md.report.md`, `test/skills/fact-check/output/tc-5.1-multi-claim.md.stamp`, `test/skills/fact-check/output/tc-6.1-accurate-weak-argument.md.report.md`, `test/skills/fact-check/output/tc-6.1-accurate-weak-argument.md.stamp`, `test/skills/fact-check/output/tc-6.3-obvious-but-wrong.md.report.md`, `test/skills/fact-check/output/tc-6.3-obvious-but-wrong.md.stamp`, `test/skills/fact-check/output/tc-7.1-empty.md.report.md`, `test/skills/fact-check/output/tc-7.1-empty.md.stamp`, `test/skills/fact-check/output/tc-7.2-no-claims.md.report.md`, `test/skills/fact-check/output/tc-7.2-no-claims.md.stamp`, `test/skills/fact-check/output/tc-7.3-binary-content.md.report.md`, `test/skills/fact-check/output/tc-7.3-binary-content.md.stamp`, `test/skills/fact-check/output/tc-7.4-extremely-short.md.report.md`, `test/skills/fact-check/output/tc-7.4-extremely-short.md.stamp`, `test/skills/tech-debt-triage/eval-criteria.md`, `test/skills/tech-debt-triage/expected-verdicts.bash`, `test/skills/tech-debt-triage/fixtures/tc-td2-statement-renderer.md`, `test/skills/tech-debt-triage/output/tc-td1-discount-rules.md.report.md`, `test/skills/tech-debt-triage/output/tc-td1-discount-rules.md.stamp`, `test/skills/tech-debt-triage/output/tc-td2-statement-renderer.md.report.md`, `test/skills/tech-debt-triage/output/tc-td2-statement-renderer.md.stamp`, `test/skills/tech-debt-triage/output/tc-td3-nightly-reconciliation.md.report.md`, `test/skills/tech-debt-triage/output/tc-td3-nightly-reconciliation.md.stamp`, `test/skills/tech-debt-triage/output/tc-td4-postcode-validation.md.report.md`, `test/skills/tech-debt-triage/output/tc-td4-postcode-validation.md.stamp`, `test/skills/tech-debt-triage/output/tc-td5-vat-rate-tables.md.report.md`, `test/skills/tech-debt-triage/output/tc-td5-vat-rate-tables.md.stamp`, `test/skills/tech-debt-triage/output/tc-td6-job-queue.md.report.md`, `test/skills/tech-debt-triage/output/tc-td6-job-queue.md.stamp`, `test/skills/test-strategy/eval-criteria.md`, `test/skills/test-strategy/expected-verdicts.bash`, `test/skills/test-strategy/fixtures/tc-ts6-duration-parser.py`, `test/skills/test-strategy/output/tc-ts1-installment-split.py.report.md`, `test/skills/test-strategy/output/tc-ts1-installment-split.py.stamp`, `test/skills/test-strategy/output/tc-ts2-webhook-client.go.report.md`, `test/skills/test-strategy/output/tc-ts2-webhook-client.go.stamp`, `test/skills/test-strategy/output/tc-ts3-nightly-export-schedule.py.report.md`, `test/skills/test-strategy/output/tc-ts3-nightly-export-schedule.py.stamp`, `test/skills/test-strategy/output/tc-ts4-token-cache.ts.report.md`, `test/skills/test-strategy/output/tc-ts4-token-cache.ts.stamp`, `test/skills/test-strategy/output/tc-ts5-order-sync.py.report.md`, `test/skills/test-strategy/output/tc-ts5-order-sync.py.stamp`, `test/skills/test-strategy/output/tc-ts6-duration-parser.py.report.md`, `test/skills/test-strategy/output/tc-ts6-duration-parser.py.stamp`, `test/skills/yglesias-critique/dimensions.bats`, `test/skills/yglesias-critique/output/tc-ygl1-class-size-cap.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl1-class-size-cap.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl2-down-payment-grants.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl2-down-payment-grants.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl3-rail-extension.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl3-rail-extension.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl4-apprenticeship-guarantee.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl4-apprenticeship-guarantee.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl5-regional-housing-portal.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl5-regional-housing-portal.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl6-parking-minimums.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl6-parking-minimums.md.stamp`, `test/skills/yglesias-critique/output/tc-ygl7-library-fines.md.report.md`, `test/skills/yglesias-critique/output/tc-ygl7-library-fines.md.stamp` (plus 25 paths under `docs/`, which the image does not carry).

**Where:** on the host, in your claude-workflows checkout at main's tip, then start a new sandbox session. The paste refuses, saying why, if the checkout is not at main's tip or the gate code changed after M:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "b00c03af4302b8a979e526da143735cc6c0cf583:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Send back:** `Q-367: done`.
- **Interim:** the image's gate (cbc30acf) runs; the change only fixes an early exit on large input, which has not happened here.


### Q-372 · merge-gate-2026-11-24-board-html-caeebb892cf4
**Needs:** you: judgment · **Opened:** 2026-11-24 · **Status:** OPEN

Merge `board.sh html [OUT]`, the board's static read-only HTML page?

**If you say no:** the board stays text-only; nothing else changes, and the answers-file branch (unit 2) does not depend on this one.

This is unit 3 of your board request (design note `docs/working/design-2026-11-23-board-html-and-answers-file.md`). `board.sh html [OUT]` prints the usual listing and also writes one self-contained page to OUT (else `BOARD_HTML`, else `~/board.html`): a card per project in four columns, Waiting on you, Playable, Active (main's last commit 7 days old or less) and Parked, first match wins, with the rule in the footer; below them, the answers-file template, the same lines as the listing. No JavaScript, no external resource; the only links are `file://` links to each repo's weekly digest. The page is written to a temp file and renamed, mode 0600. The new renderer is `scripts/lib/board-html.py` (265 lines, python3 stdlib, run with `-I`).

- **Why a `merge-gate-` entry:** the renderer and the changed collector sit under `scripts/lib/`, which the gate treats as its own code by path. No gate script uses them.
- **What an attacker would want here:** text from another repo (a slug, a commit message, a weekly line) turning into markup or a link in the page you open in a browser. Every repo string is passed through `html.escape` after the listing's own control and bidi scrub; the tests check `<`, `&` and quotes, and that the page holds no `<script` and no external URL.
- **One record change:** an entry record now carries the entry's Opened date before the slug (read with the dev cycle's existing entry parser), so the page can show each entry's age; the text listing is unchanged byte for byte. The answers-file loop, still running, was told so.
- **Merge order (the loop's note):** the page tells you to run `board.sh answer-file`, which arrives with unit 2. Merged first, the page names a command that does not exist yet until unit 2 lands. Both branches edit the same usage line, so the second to merge takes main in first.
- **Decision 040 re-check (the trigger that fired this morning):** the loop read decision 040 (the questions doc keeps owner routes only, and a hosted page was deferred to the cross-project phase) against this page and the answers file, and found its choices still hold: the page is a static file that serves nothing, so the hosted-page option stays deferred. Nothing to file.
- **Read:** the diff, `git diff 9ab7ae14 caeebb89 -- scripts/ test/ guides/`; the loop's research doc, `docs/working/research-2026-11-24-board-html.md` on the branch; the review rubric, `docs/reviews/code-review-rubric-2026-11-24-feat-board-html.md` on the branch; the brief, `docs/working/briefs/2026-11-24-board-html.md`.
- **Tests (the loop's report):** `test/scripts/board.bats` 50 of 50; health check and hermeticity lint pass; `confine-tests.sh --probe` exit 3 (no confinement primitive here). Review: two passes; round 1's two ambers fixed (a helper inside `$(...)` hid an awk failure, now failure pattern FP-190 in `docs/failure-patterns.md`; literal bidi characters in the Python source, now escapes).

TIP: caeebb892cf4c922b20786bbcbcaed5eeaa777e1

`--check`'s lines:

```
ok docs/working/briefs/2026-11-24-board-html.md caeebb892cf4c922b20786bbcbcaed5eeaa777e1 cc9f29af3d91624ff1fcb90ee7bbe3a827fd5832
path docs/working/briefs/2026-11-24-board-html.md M docs/failure-patterns.md
path docs/working/briefs/2026-11-24-board-html.md A docs/reviews/code-review-rubric-2026-11-24-feat-board-html.md
path docs/working/briefs/2026-11-24-board-html.md M docs/working/briefs/2026-11-24-board-html.md
path docs/working/briefs/2026-11-24-board-html.md A docs/working/research-2026-11-24-board-html.md
path docs/working/briefs/2026-11-24-board-html.md M guides/cross-project-board.md
path docs/working/briefs/2026-11-24-board-html.md M scripts/board.sh
path docs/working/briefs/2026-11-24-board-html.md M scripts/lib/board-collect.sh
path docs/working/briefs/2026-11-24-board-html.md A scripts/lib/board-html.py
path docs/working/briefs/2026-11-24-board-html.md M test/scripts/board.bats
rubric docs/working/briefs/2026-11-24-board-html.md: clean docs/reviews/code-review-rubric-2026-11-24-feat-board-html.md: 0 red and 2 amber rows, none open
```

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | the page lands; it reaches the host with the next release | none now | a page bug, undone by one revert |
| **[2] drop** | the brief closes; the board stays text-only | none | no page |
| **[3] changes needed** | your note goes back to the loop | one line of what to change | another loop run |

- **Interim:** nothing merges; the installed board is unchanged.

### Q-373 · merge-gate-2026-11-24-board-answer-file-fcc19d63ad21
**Needs:** you: judgment · **Opened:** 2026-11-24 · **Status:** OPEN

Merge `board.sh answer-file FILE [--dry-run]`, which answers questions across all projects from one saved board listing?

**If you say no:** you keep answering one question per `board.sh answer` run; the HTML page (Q-372), if merged, names a command that does not exist.

This is unit 2 of your board request (design note `docs/working/design-2026-11-23-board-html-and-answers-file.md`). You save the listing (`board.sh > ~/answers.txt`), add `: TEXT` after the slug on each entry you want to answer, and one run sends every such line through the existing `answer` code with all its checks, across all projects. A `== PATH` header sets the project; other board lines are skipped; anything else prints `IGNORED LINE N: …`. A slug that differs from the entry's slug on main is refused, so an old saved listing cannot answer the wrong question; the same question answered twice refuses both lines; `--dry-run` writes nothing. Exit codes: 3 over 1 over 0. The parser is a new file, `scripts/lib/board-answer-file.sh` (96 lines); `scripts/lib/board-answer.sh` (278 lines) keeps the one write path, which the single `answer` command and the file mode now share.

- **Why a `merge-gate-` entry:** the parser and the changed answer path sit under `scripts/lib/`, which the gate treats as its own code by path. No gate script uses them.
- **What an attacker would want here:** an answer written into the wrong repo or the wrong entry, or text in another repo's questions file steering what gets written. The parser reads only your saved file; each line still passes `answer`'s own checks, and the stale-slug check compares against main.
- **The two board branches conflict.** A trial merge of this branch with the HTML branch (Q-372) conflicts in `scripts/board.sh`, `test/scripts/board.bats` and `guides/cross-project-board.md` (both edit the usage line, the missing-file list and the guide). If you approve both, the first merges; the gate then refuses the other for conflicting with main, sends it back to its loop on its own (no entry for you) to merge main in, and its new tip comes back as one more merge entry.
- **No rubric (the check's `rubric none` line):** the loop ran two review rounds (round 1's one major bug, a mid-file stop that lost later lines and the exit code, fixed in 693117be with tests), but committed no code-review rubric under `docs/reviews/`. The review is described in its research doc instead. The roadmap Idea "`--check` flags a code-touching review brief with no committed rubric" covers this case.
- **Read:** the diff, `git diff b00c03af fcc19d63 -- scripts/ test/ guides/`; the loop's research doc, `docs/working/research-2026-11-24-board-answer-file.md` on the branch; the brief, `docs/working/briefs/2026-11-24-board-answer-file.md`.
- **Tests (the loop's report):** `test/scripts/board.bats` 53 of 53 (8 new answer-file cases); hermeticity lint passes; health check passed after merging main; `confine-tests.sh --probe` exit 3 (no confinement primitive here).
- **Not in this change (the loop's note):** when `answer` stops on an unexpected error with status 1 (a failed `cd`, say), the line counts as not written but prints no `NOT WRITTEN` line with the paste text; older than this branch, filed as an Idea.

TIP: fcc19d63ad21a008fc91e1431eb0ce77ab9da621

`--check`'s lines:

```
ok docs/working/briefs/2026-11-24-board-answer-file.md fcc19d63ad21a008fc91e1431eb0ce77ab9da621 7ed5807a15f1aa0bcd83322e0e5d0657bb82453e
path docs/working/briefs/2026-11-24-board-answer-file.md M docs/working/briefs/2026-11-24-board-answer-file.md
path docs/working/briefs/2026-11-24-board-answer-file.md A docs/working/research-2026-11-24-board-answer-file.md
path docs/working/briefs/2026-11-24-board-answer-file.md M guides/cross-project-board.md
path docs/working/briefs/2026-11-24-board-answer-file.md M scripts/board.sh
path docs/working/briefs/2026-11-24-board-answer-file.md A scripts/lib/board-answer-file.sh
path docs/working/briefs/2026-11-24-board-answer-file.md M scripts/lib/board-answer.sh
path docs/working/briefs/2026-11-24-board-answer-file.md M test/scripts/board.bats
rubric docs/working/briefs/2026-11-24-board-answer-file.md: none: feat/board-answer-file changes 5 paths outside docs/ and adds or changes no code-review rubric under docs/reviews/
```

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | the answers file lands; it reaches the host with the next release | none now | a wrong answer refused or misfiled, undone by one revert |
| **[2] drop** | the brief closes | none | one answer per run, as now |
| **[3] changes needed** | your note goes back to the loop | one line of what to change | another loop run |

- **Interim:** nothing merges; the installed board is unchanged.
