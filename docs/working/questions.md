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
| [Q-398](#q-398--merge-2026-12-01-decision-records-match-what-runs-c751b8901a0b) | you: judgment | Q-398: [1] | 2026-12-01 |
| [Q-350](#q-350--threat-model-walkthrough-2026-q4) | you: walkthrough | Walk through the risks you accepted in the build-loop design (about 20 minutes) and say for each: keep, tig... | 2026-11-20 |
| [Q-392](#q-392--image-lag) | you: terminal | Install the release that carries the nine changes you approved: build loops review with the code-review ski... | 2026-12-01 |
<!-- index:end -->

## Open

### Q-398 · merge-2026-12-01-decision-records-match-what-runs-c751b8901a0b
**Needs:** you: judgment · **Opened:** 2026-12-01 · **Status:** ANSWERED
Q-398: [1]

Merge the decision-record edits you asked for in Q-397 ("amend to what runs"), plus the corrected state of the Android probe in log row 76 and decision 039? The four changed lines are quoted below, as they would land.

**If you say no:** decision 031 keeps saying k=1 is safe because of two clean passes, which nothing runs, and row 76 and decision 039 keep calling the Android probe's result pending, though it ran on 2026-11-07 and herald confirmed the pin on 2026-11-20.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges it; records only, nothing that runs changes | reading the four lines below | one `git revert` undoes it |
| **[2] drop** | The brief closes; the records stay as they are | none | the records keep describing what no longer runs |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | one line naming the change | another loop run and a new entry |

- **Why it's yours:** `docs/decisions/` holds your records; the self-merge floor would have refused these paths, so a merge needs your word.
- **What it leaves open:** row 91 records that decision 031's fourth revisit trigger fired (the fix-drift check, which reads only each fix's own diff, misses what the next full review pass finds: ten of ten runs) but picks neither of the trigger's own remedies, "widen it or accept the full-pass cost": Q-397 asked only to record it. The cycle files that as roadmap work, not here.
- **How it was reviewed:** docs only: no rubric expected. The loop ran three `/code-review` passes with the security critic (fact-check runs 1, 3, 3); the last found no incorrect or stale claim in the four lines. Its review files stayed in its scratch directory, since the brief allowed changes only under `docs/decisions/` and its research doc.
- **Read:** `git diff main...c751b8901a0ba4e754ecb0696d885e0cd4d36c6d -- docs/decisions/`; the research doc `git show c751b8901a0b:docs/working/research-2026-12-01-decision-records-match-what-runs.md`; the brief `docs/working/briefs/2026-12-01-decision-records-match-what-runs.md`.

The four lines:

decision 031 (`docs/decisions/031-review-loop-tier-and-factcheck-policy.md`), one new bullet:

```
- **Amended in part (noted 2026-12-01)**: k=1 on loop passes is now paired with the final pass's three fact-check runs, not with 2-clean, which no instruction requires; T4 fired again (decision log #91, Q-397 [1]).
```

decision 039 (`docs/decisions/039-pin-resolver-to-phase-a.md`), its state line, with the dated note at its end:

```
- **Project state**: merged at 9fa8bbd0 · released (Q-214, recorded 2026-10-28) · live result not on record, tracked in Q-255 (`herald-egress-fix-unconfirmed`). **Amended 2026-12-01 (Q-255, answered passed):** herald's check of 2026-11-20 found the pin in effect: 0 rejected addresses, 0 `FAIL sni=dl.google.com`, 40 `host-record` lines, and `:app:assembleDebug --refresh-dependencies` finished BUILD SUCCESSFUL (`docs/human-author/answers-11-20-26.txt`, committed 7df4654d). The probe resolved through the pinned resolver, so it shows connects going to admitted addresses; it cannot show whether the upstream pool rotated in that window (pin in effect; rotation not observed).
```

decision-log row 76, the whole row as it would read, with the dated amendment at the end of its third column:

```
| 76 | 2026-10-20 | **The `android` profile lists `plugins-artifacts.gradle.org`, and its wrapper comment says the zip comes from GitHub releases.** The plugin portal 303-redirects artifact downloads to `plugins-artifacts.gradle.org`, and exact-name SNI kills that hop. `services.gradle.org` now redirects the wrapper zip to GitHub releases (admitted by `base`), so `downloads.gradle.org` is not added. | Verified by herald on 2026-10-17 (kotlin-gradle-plugin 2.0.21 POM; gradle-8.9-bin.zip). Herald builds only because `mavenCentral()` precedes the portal. The fronting probe for the new name is queued with the release (`egress-pin-resolver-release`). Rotation is fixed separately (decision 039). **Amended 2026-12-01 (Q-255):** the fronting probe ran on the host on 2026-11-07: SNI `plugins-artifacts.gradle.org` with Host `www.google.com`, `www.python.org`, `www.cloudflare.com` and `github.com` got 403 Forbidden each time. That is a refusal for those four Hosts, not for every tenant of the name's front end: the test had no direct comparison and tried no Host shown to be served by that front end (the limits are in `devcontainer-config/egress/android.txt`, reworded by the review-fix loop merged at b0570f92; the probe command and a one-line record of the result are in `docs/working/history-terminal-entries-2026-11-18.md`). A probe with a direct comparison is the open watch Q-393 (`docs/working/watching.md`). In herald's check of 2026-11-20 the name answered 200 to all 79 HEAD probes of its root path (`docs/human-author/answers-11-20-26.txt`). |
```

decision-log row 91, new:

```
| 91 | 2026-12-01 | **Decision 031's k=1 (one fact-check run on each `--loop-pass` pass) stays, paired with the three fact-check runs of a loop's final confirming pass (row 63), not with two consecutive clean passes ("2-clean"), which no instruction requires.** This amends 031's rationale "2-clean is what makes k=1 safe" to what runs: the review-fix loop's exit conditions (`workflows/review-fix-loop.md`) never adopted 2-clean, and the fix-discipline change (merged 9a268937, Q-395) removed the code-review skill's last clean-pass count. Decision 031's fourth revisit trigger (the fix-drift lite check misses a fix-introduced defect that a full pass then catches) fired again: in all ten fix-drift runs that a review pass followed, that pass found fix-introduced rows the check had not reported (finding 5 of `docs/working/research-2026-12-01-review-loop-cap-research.md`). | Owner, answering Q-397 with [1], "amend to what runs"; its options [2] (restore 2-clean) and [3] (revisit 031 in full) were not chosen. Risk accepted with that option, in its own words: "a defect one fact-check run misses on a middle pass is caught only if the final pass's three runs see it". Nothing that runs changes. This row records that trigger 4 fired; it picks neither of the trigger's remedies ("widen it or accept the full-pass cost"), and the research found no evidence that widening would catch these rows. 031's rationale is left as written, a record of what was decided then. | [031](031-review-loop-tier-and-factcheck-policy.md), log 63, log 90; Q-397 in `docs/working/questions-archive.md` |
```

TIP: c751b8901a0ba4e754ecb0696d885e0cd4d36c6d

`--check`'s lines:

```
ok docs/working/briefs/2026-12-01-decision-records-match-what-runs.md c751b8901a0ba4e754ecb0696d885e0cd4d36c6d 829d1943c05b4db7fce57e44c6222c6b72e85776
path docs/working/briefs/2026-12-01-decision-records-match-what-runs.md M docs/decisions/031-review-loop-tier-and-factcheck-policy.md
path docs/working/briefs/2026-12-01-decision-records-match-what-runs.md M docs/decisions/039-pin-resolver-to-phase-a.md
path docs/working/briefs/2026-12-01-decision-records-match-what-runs.md M docs/decisions/log.md
path docs/working/briefs/2026-12-01-decision-records-match-what-runs.md M docs/working/briefs/2026-12-01-decision-records-match-what-runs.md
path docs/working/briefs/2026-12-01-decision-records-match-what-runs.md A docs/working/research-2026-12-01-decision-records-match-what-runs.md
rubric docs/working/briefs/2026-12-01-decision-records-match-what-runs.md: none: docs/decision-records-match-what-runs changes only docs/, so no rubric is needed
```

The loop's marker body holds only its commit trailers: no tentative pick.

- **Blocks:** nothing.
- **Interim:** the branch waits at c751b890; the records stay as they are.
- **If the answer differs:** nothing is redone.

### Q-392 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-01 · **Status:** OPEN

Install the release that carries the nine changes you approved: build loops review with the code-review skill on every pass (Q-390), the Android egress profile's wording fixes (Q-388), the questions-script, feedback-script and write-guard fixes (Q-394), the review-fix discipline (Q-395), the land that carries or restores safe stray edits (Q-396), the gate's union merge of the override log (Q-402), pr-prep's size cap leaving generated output out (Q-403), the live-verify hook's comments (Q-401) and one decision per owner entry in the dev-cycle skill (Q-399).

**If you say no:** sessions keep running the image built from main 26824ebe (the release you installed for Q-374). Loops keep being told to use the code-review skill on every pass only by a line in each brief, the gate does not print a rubric's `Fact-check runs` line, any tracked edit left in the main checkout keeps stopping every land and merge until someone clears it at a terminal, and an approved branch that conflicts with main only in `docs/reviews/override-log.md` keeps going back to its loop. Nothing else waits on it.

- **Why it's yours:** the release runs on your host machine, not in a sandbox session.
- **C (the image's commit):** 26824ebefe9a97d955463af51f3679e9bf19b188 · **M (main):** e4977f8555f32c826eb11df664ca03259425930e
- **Merged without your review:**
  - 6453f6e3 "Merge branch 'docs/review-loop-cap-research' (build-loop self-merge)": one research doc under `docs/` (why every review-fix loop ended at its cap) and its brief's status line. The image carries none of `docs/`.
  - 1205b9fa "Merge branch 'docs/main-checkout-leftover-recovery' (build-loop self-merge)": one research doc under `docs/` (how the cycle can recover when the main checkout holds stray tracked edits) and its brief's status line.
  - 1212ceed "Merge branch 'docs/gate-merge-union-review-logs' (build-loop self-merge)": one research doc under `docs/` (what the gate's merge would need to union-merge the append-only review logs) and its brief's status line.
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
- **Routine merges:** 29 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' 26824ebefe9a97d955463af51f3679e9bf19b188..e4977f8555f32c826eb11df664ca03259425930e`
- **Paths changed outside `docs/`:** `devcontainer-config/egress/android.txt`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/completion-signals.md`, `guides/devcontainer-setup.md`, `guides/harness-feedback.md`, `guides/pr-prep-quick-ref.md`, `guides/validation-gates.md`, `hooks/guard-trusted-writes.py`, `hooks/live-verify-gate.sh`, `scripts/build-loop.sh`, `scripts/d6.sh`, `scripts/harness-feedback.py`, `scripts/lib/landings.sh`, `scripts/lib/rubric-check.sh`, `scripts/lite-review.py`, `scripts/questions.sh`, `skills/code-review/SKILL.md`, `skills/code-review/references/chat-synthesis.md`, `skills/code-review/references/rubric.md`, `skills/dev-cycle/SKILL.md`, `workflows/pr-prep.md`, `workflows/review-fix-loop.md`, and 16 test files (and 122 under `docs/`, which the image does not carry).

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: right after the install and before any probe, send back three lines: the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'`. This release changes files under `devcontainer-config/` and `hooks/`, so the install re-blesses and the ask applies. (for watch Q-167, which waits for proof that a bless reads as a review, not a test)
- Ask: on the host, outside any container, run `b=$(mktemp); probe() { r=$(curl -sS -m 10 -o "$b" -w '%{http_code}' "$@" 2>&1); t=$(grep -o -i -m1 '<title>[^<]*' "$b" | head -c 50); echo "$r $t"; }; for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"; done; rm -f "$b"` and send back its five lines. (for watch Q-393, which waits to learn whether the Gradle plugin host's front end serves other sites by Host header, something the sandbox cannot test)

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "e4977f8555f32c826eb11df664ca03259425930e:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Blocks:** nothing.
- **Interim:** the image's gate (main 26824ebe) runs; what it lacks is the code-review-every-pass prompt line, the rubric line's report, the land's carry-and-restore of safe stray edits, the override-log union merge and the dev-cycle skill's one-decision entries.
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

