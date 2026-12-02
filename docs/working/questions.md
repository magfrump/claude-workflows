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
| [Q-392](#q-392--image-lag) | you: terminal | Install the release that carries the five changes you approved tonight: build loops review with the code-re... | 2026-12-01 |
<!-- index:end -->

## Open

### Q-392 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-01 · **Status:** OPEN

Install the release that carries the five changes you approved tonight: build loops review with the code-review skill on every pass (Q-390), the Android egress profile's wording fixes (Q-388), the questions-script, feedback-script and write-guard fixes (Q-394), the review-fix discipline (Q-395), and the land that carries or restores safe stray edits (Q-396).

**If you say no:** sessions keep running the image built from main 26824ebe (the release you installed for Q-374). Loops keep being told to use the code-review skill on every pass only by a line in each brief, the gate does not print a rubric's `Fact-check runs` line, and any tracked edit left in the main checkout keeps stopping every land and merge until someone clears it at a terminal. Nothing else waits on it.

- **Why it's yours:** the release runs on your host machine, not in a sandbox session.
- **C (the image's commit):** 26824ebefe9a97d955463af51f3679e9bf19b188 · **M (main):** eb75f60e194ad84ba8b9e4470cf54b038649c327
- **Merged without your review:**
  - 6453f6e3 "Merge branch 'docs/review-loop-cap-research' (build-loop self-merge)": one research doc under `docs/` (why every review-fix loop ended at its cap) and its brief's status line. The image carries none of `docs/`.
  - 1205b9fa "Merge branch 'docs/main-checkout-leftover-recovery' (build-loop self-merge)": one research doc under `docs/` (how the cycle can recover when the main checkout holds stray tracked edits) and its brief's status line.
- **What changes for you:**
  - 023cc81e "Merge branch 'feat/code-review-every-pass' (build-loop approved merge)": every build loop's prompt says each review pass is a run of the code-review skill (`--loop-pass` on every pass but the last, which makes three fact-check runs); the rubric format gains a `Fact-check runs: 1, 1, 3` line, which the gate prints, advisory, in merge entries; pr-prep step 3a says the same of the first pass. This changes the gate's own code (`scripts/build-loop.sh`, `scripts/lib/`), so it is what makes the image count as behind.
  - b0570f92 "Merge branch 'fix/egress-android-review-fix-loop' (build-loop approved merge)": comment lines only in `devcontainer-config/egress/android.txt` (no allowed host changes) and wording in two guides. Because the profile's file changes, the install re-blesses it: see the first ask below.
  - 77aafe9a "Merge branch 'fix/questions-feedback-guard-review-fix-loop' (build-loop approved merge)": `questions.sh migrate` no longer splits an entry at a heading inside a code fence, and `check` warns where it refused; the write guard gives the right reason for `..` paths; the feedback script's `rename` hint works outside the checkout's top directory. This changes `scripts/questions.sh`, gate code.
  - 9a268937 "Merge branch 'feat/review-fix-discipline' (build-loop approved merge)": review loops fix only what a finding names; a finding about a loop's own records no longer blocks; one exit rule, with the pass count carried across dispatches. Skill and workflow text only (`skills/code-review/`, `workflows/`).
  - eb75f60e "Merge branch 'feat/land-carries-safe-edits' (build-loop approved merge)": the land (`build-loop.sh --merge` and `--land-cycle`) carries tracked edits in the main checkout at paths the merge leaves alone, restores one at a changed path only when git already holds those exact bytes (printing `restored PATH`), and refuses anything else, naming each path; `d6.sh` refuses to run `questions.sh` and `dev-cycle.sh` from the main checkout. Gate code (`scripts/build-loop.sh`, `scripts/d6.sh`).
- **Routine merges:** 17 (cycle lands, records only).
- **Full list:** `git -c log.showSignature=false log --first-parent --format='%h %s' 26824ebefe9a97d955463af51f3679e9bf19b188..eb75f60e194ad84ba8b9e4470cf54b038649c327`
- **Paths changed outside `docs/`:** `devcontainer-config/egress/android.txt`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/harness-feedback.md`, `guides/validation-gates.md`, `hooks/guard-trusted-writes.py`, `scripts/build-loop.sh`, `scripts/d6.sh`, `scripts/harness-feedback.py`, `scripts/lib/landings.sh`, `scripts/lib/rubric-check.sh`, `scripts/lite-review.py`, `scripts/questions.sh`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `workflows/pr-prep.md`, `workflows/review-fix-loop.md`, and 15 test files (and 46 under `docs/`, which the image does not carry).

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: right after the install and before any probe, send back three lines: the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'`. This release changes a file under `devcontainer-config/`, so the install re-blesses and the ask applies. (for watch Q-167, which waits for proof that a bless reads as a review, not a test)
- Ask: on the host, outside any container, run `b=$(mktemp); probe() { r=$(curl -sS -m 10 -o "$b" -w '%{http_code}' "$@" 2>&1); t=$(grep -o -i -m1 '<title>[^<]*' "$b" | head -c 50); echo "$r $t"; }; for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"; done; rm -f "$b"` and send back its five lines. (for watch Q-393, which waits to learn whether the Gradle plugin host's front end serves other sites by Host header, something the sandbox cannot test)

Run on the host, from a checkout at main's tip, then start a new sandbox session:

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "eb75f60e194ad84ba8b9e4470cf54b038649c327:$p")"; then n=$((n+1)); else echo "release refused: $p changed after M: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

- **Blocks:** nothing.
- **Interim:** the image's gate (main 26824ebe) runs; what it lacks is the code-review-every-pass prompt line, the rubric line's report and the land's carry-and-restore of safe stray edits.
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

