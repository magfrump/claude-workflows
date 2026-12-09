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
| [Q-422](#q-422--s1-names-other-authors) | you: judgment | When should `docs/constraints.md` S1 say how the gates treat a teammate and a stranger? | 2026-12-03 |
| [Q-424](#q-424--blocked-2026-12-03-git-exec-state-digest-1) | you: judgment | Brief 2026-12-03-git-exec-state-digest's build loop asks: grant its review loop a fourth pass? | 2026-12-03 |
| [Q-430](#q-430--merge-gate-2026-12-03-gate-pin-filter-drivers-896e4fab5ecd) | you: judgment | Merge the filter-driver branch again, now that it has main merged in and one more review pass? | 2026-12-06 |
| [Q-431](#q-431--merge-2026-12-06-removal-followup-corrections-595f91fab7ef) | you: judgment | Merge the branch that corrects five stale comments and records left after the self-improvement removal? | 2026-12-06 |
| [Q-435](#q-435--blocked-2026-12-04-first-open-check-build-2) | you: judgment | Brief 2026-12-04-first-open-check-build's build loop asks: how should the first-open check land? | 2026-12-07 |
| [Q-436](#q-436--s3-reuse-over-s8-small-units) | you: judgment | How should constraint S3 (reuse the existing reviewed mechanism) rank against S8 (keep units small; one `gi... | 2026-12-07 |
| [Q-437](#q-437--blocked-2026-12-07-git-exec-state-c2-3) | you: judgment | Brief 2026-12-07-git-exec-state-c2's build loop asks: allow one more review iteration, or merge with three ... | 2026-12-08 |
| [Q-444](#q-444--gate-only-changes-approved-by-release-2) | you: judgment | Merge entries have now passed 11 a week in 3 of the last 4 weekly digests, the bar you set in Q-323 [2] for... | 2026-12-09 |
| [Q-445](#q-445--merge-gate-2026-12-09-counts-refusal-tests-and-comment-2d7e65db45f1) | you: judgment | Merge the follow-up to Q-441: `questions.sh counts` refuses an entry with an empty slug every time (not onl... | 2026-12-09 |
| [Q-429](#q-429--confine-tests-host-run-retire-self-improvement) | you: terminal | Run the full test suite under the test-confinement wrapper on the host, for the self-improvement removal me... | 2026-12-06 |
| [Q-440](#q-440--q429-host-shfmt-and-recheck) | you: terminal | On the host, install the pinned shfmt, then re-run the two suites whose host failures were fixed or explain... | 2026-12-08 |
| [Q-443](#q-443--image-lag) | you: terminal | Install the release that carries the `questions.sh counts` fix you approved in Q-441: `counts` keeps counti... | 2026-12-09 |
<!-- index:end -->

## Open

### Q-445 · merge-gate-2026-12-09-counts-refusal-tests-and-comment-2d7e65db45f1
**Needs:** you: judgment · **Opened:** 2026-12-09 · **Status:** OPEN

Merge the follow-up to Q-441: `questions.sh counts` refuses an entry with an empty slug every time (not only when its summary is empty too), with a test for each refusal and the `archive_dates` comment corrected?

**If you say no:** nothing merges; an entry whose heading has no slug but has a summary is still miscounted by `counts` instead of refused, and the comment still misdescribes where an entry's Opened date comes from.

The loop's change (`scripts/questions.sh` +39 / -11 lines): `counts` now splits each entry's row on a separator byte (`\037`) instead of a tab, since a tab split let an empty slug slide into the summary field. Three new bats cases cover the missing slug (with and without a summary), the separator byte, and an answer line `counts` cannot read. The loop reports 76 of 76 tests passing in the two counts suites. On real data the output matches main's byte for byte (the loop's claim).

- **Beyond the brief (the loop's):** review added one more refusal: a `\037` byte already in an entry's heading, Needs line or summary stops the count, named by the entry's ID (a summary holding one was counted before). The brief's criterion 3 asked the comment to say Opened is a UTC date; the loop found 180 of 186 entries opened across UTC midnight carry the local date, so the comment says that instead.
- **Not fixed here:** the shellcheck warning (SC2154) at `test/scripts/questions-counts.bats:121` that turned today's health check red (roadmap Now agent work). This branch leaves that line as main has it and adds no new warning, so the health check stays red after this merge.
- **Left for the cycle (filed as a roadmap Idea):** `check`, `index`, `open`, `migrate` and `archive` still split the same rows on tabs, so an empty slug or a tab inside a Status line misreads there too.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-09-fix-counts-refusal-tests-and-comment.md`, 0 red and 7 amber rows, none open; fact-check runs per pass in that rubric: 1, 1, 3 (the loop's own count, not checked).

**What an attacker would want here:** nothing new: `counts` is a read-only report over the questions files, and the change only adds refusals; no input reaches a shell.

Paths self-merge's floor would refuse: `scripts/questions.sh` is gate code (GATE_CODE), which takes effect at the next image release, and `docs/failure-patterns.md` (the failure-pattern library; the loop added FP-209). No instruction file or dot path.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges branch tip 2d7e65db | Reading this entry; the next release paste (Q-443, rewritten) installs it | A valid entry is refused by the new `\037` rule; one `git revert` undoes it |
| **[2] drop** | The brief closes; `counts` keeps the tab split | None now | An entry with no slug keeps being miscounted |
| **[3] changes needed** | Your note goes back to the loop, which rebuilds | A note | One more loop run and merge entry |

- **Read:** the loop's research doc `docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md` and the rubric above, both on branch `fix/counts-refusal-tests-and-comment`.
- **Blocks:** roadmap In flight "`questions.sh counts` refusal and comment the counts review found".
- **Interim:** nothing merges.

Tip: 2d7e65db45f1a7580ddb535da3437aa198cf2a09

`--check`'s lines:

> ok docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md 2d7e65db45f1a7580ddb535da3437aa198cf2a09 4c762116fbfd11391accfba1a8cabc72f556e7a5
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md M docs/failure-patterns.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/api-consistency-review-2026-12-09-counts-refusal-final.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/api-consistency-review-2026-12-09-counts-refusal-p1.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/api-consistency-review-2026-12-09-counts-refusal-p2.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/code-fact-check-report-2026-12-09-counts-refusal-final-r1.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/code-fact-check-report-2026-12-09-counts-refusal-final-r2.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/code-fact-check-report-2026-12-09-counts-refusal-final-r3.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/code-fact-check-report-2026-12-09-counts-refusal-final.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/code-fact-check-report-2026-12-09-counts-refusal-p1.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/code-fact-check-report-2026-12-09-counts-refusal-p2.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/code-fact-check-submitted-claims-2026-12-09-counts-refusal.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/code-review-rubric-2026-12-09-fix-counts-refusal-tests-and-comment.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/performance-review-2026-12-09-counts-refusal-final.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/performance-review-2026-12-09-counts-refusal-p1.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/performance-review-2026-12-09-counts-refusal-p2.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/security-review-2026-12-09-counts-refusal-final.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/security-review-2026-12-09-counts-refusal-p1.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/reviews/security-review-2026-12-09-counts-refusal-p2.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md M docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md A docs/working/research-2026-12-09-counts-refusal-tests-and-comment.md
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md M scripts/questions.sh
> path docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md M test/scripts/questions-counts.bats
> rubric docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md: clean docs/reviews/code-review-rubric-2026-12-09-fix-counts-refusal-tests-and-comment.md: 0 red and 7 amber rows, none open
> rubric docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-09-fix-counts-refusal-tests-and-comment.md: 1, 1, 3 (the loop's own count, not checked)

`--marker`'s lines (the loop's own words):

> ok docs/working/briefs/2026-12-09-counts-refusal-tests-and-comment.md 2d7e65db45f1a7580ddb535da3437aa198cf2a09
> No question for the owner. Two departures from the brief, for the record:
> - Brief criterion 3 asked the comment to say Opened comes from the cycle's UTC stamp. History says otherwise: of 186 entries opened across UTC midnight, 180 carry the local date and only 6 the UTC date (Q-227, Q-228, Q-416 to Q-419). The comment says that instead.
> - Review added one refusal beyond the brief's list: a \037 byte (the new field separator) already in an entry's heading, Needs line or summary stops the count, named by the entry's ID.
> Follow-up for the cycle: check, index, open, migrate and archive still split the same rows on tabs, so an empty slug or a tab typed inside Status still misreads there (and in counts, a tab in Status counts a choice as a merge). Fix it once, in parse_entries' row format.
> Review record: docs/reviews/code-review-rubric-2026-12-09-fix-counts-refusal-tests-and-comment.md (0 red, 7 amber, all fixed or acknowledged; fact-check runs 1, 1, 3).

### Q-444 · gate-only-changes-approved-by-release-2
**Needs:** you: judgment · **Opened:** 2026-12-09 · **Status:** OPEN

Merge entries have now passed 11 a week in 3 of the last 4 weekly digests, the bar you set in Q-323 [2] for asking again: should a build loop's change that touches only the gate's own code land on main without its own merge entry, with the release paste that installs it serving as your approval?

**If you say no:** nothing changes: every gate change keeps its own `merge-gate-` entry and then waits for a release paste, as with Q-441 and Q-443 today. The cycle opens a new watch with the same bar over the next four digests.

- **Why it's yours:** it moves where you review the code that gates every other merge. In Q-323 (archived, 2026-11-19) you kept one entry per gate merge, and watch Q-262 (closed today) was what would reopen it.
- **Read:** `docs/working/research-2026-11-19-area-a-merge-friction.md`, sections 4 to 6 (the options and why the other bundlings fail) and section 8 (the drafted brief); watch Q-262's closing line in `docs/working/watching.md`.

The numbers since the last ask: merge entries opened 20 (2026-11-13 to 19), 36 (11-20 to 30, eleven days) and 27 (12-01 to 08). Of those 83, 49 were `merge-gate-` entries (9, 24, 16), which name gate code (`scripts/build-loop.sh`, `d6.sh`, `dev-cycle.sh`, `questions.sh`, `scripts/lib/`, `skills/dev-cycle/`). The change only covers branches that touch gate code and nothing else besides their own tests and records, so it would remove fewer than 49; the research counted 6 of 25 (24%) in its window. A self-landed gate change would not run in your sessions until your paste. But the cycle's health check runs the merged tree's own `scripts/` and `test/` (the existing exception to constraint H1, Q-149 [2], `docs/constraints.md`), so it would run code no one had reviewed before you read the release list.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] The release approves gate-only changes** (the research's pick) | The cycle briefs the drafted change (one merge entry for that change itself); after it merges, gate-only branches self-land and the release entry lists each one first, under "this paste approves these" | Fewer merge entries (about a quarter of them, by the research's count); read the release list before each paste | A gate change slips past in a skimmed list, and the health check has run it before you read it; a hold costs a revert and a second paste |
| **[2] Keep one entry per gate merge** | No change; a new watch reopens this if entries pass 11 a week in 3 of the next 4 digests | Today's rate, about 24 merge entries a week lately | You keep answering what a paste would cover |

- **Interim:** [2]; nothing is briefed.
- **If the answer differs:** [1] has the cycle brief section 8's drafted change as a review unit.

### Q-443 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-09 · **Status:** OPEN

Install the release that carries the `questions.sh counts` fix you approved in Q-441: `counts` keeps counting when an entry's answer date reads earlier than its Opened date. (If you also approve Q-445, the follow-up `counts` fix, the cycle rewrites this paste to carry it; the paste refuses once main's gate code moves past it.)

**If you say no:** the image's gate (built from ad272301c119, the release you installed for Q-432) keeps running: `questions.sh counts` still refuses any window holding Q-416, Q-417 or Q-418 with "nothing counted", so the weekly digest's ask counter and watch Q-381 (how many asks reach you) read nothing.

- C (the image): `ad272301c1191b9498475f35bc181ef588ece714`; M (main): `8aba036c4666e91fff26b6728488afae23430ff2`
- **Merged without your review:** none (no subject ends `(build-loop self-merge)`).
- **What changes for you:**
  - `f32e3bff` (Q-441 [1]): `scripts/questions.sh counts` counts an entry answered "before" its Opened date (a UTC-versus-local date slip) as opened and answered, adds no wait for it to the median or max, and names it on a new stdout line `No wait (answered before its Opened; ...)`. Every other "nothing counted" refusal stays. One new bats case.
  - `697ac7ff` (Q-442 [1]): docs only, the after-the-fact review of the hand-merged test-run resume change; no script or test changed.
- Routine: 5 cycle lands (`87ffc3e2`, `dafb08b9`, `22354e65`, `e72e38b4`, `8aba036c`).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' ad272301c119..8aba036c4666e91fff26b6728488afae23430ff2`
- Paths changed outside `docs/`: `scripts/questions.sh`; under `test/`: 1 path; under `docs/`: 24 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: only if the install re-blesses (it does when a release changes a file under `devcontainer-config/` or `hooks/`; this one changes neither, so it should not), send back the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list` (for watch Q-167, the probes owed after an install)
- Ask: on the host, the five-line Gradle fronting probe written in watch Q-393, and send back its lines (for watch Q-393, whether the Gradle plugin host fronts other registries; not sent back at the Q-432 release)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "8aba036c4666e91fff26b6728488afae23430ff2:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 8aba036c4666e91fff26b6728488afae23430ff2: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

### Q-440 · q429-host-shfmt-and-recheck
**Needs:** you: terminal · **Opened:** 2026-12-08 · **Status:** OPEN

On the host, install the pinned shfmt, then re-run the two suites whose host failures were fixed or explained after Q-439 (the host-follow-ups entry, archived).

- **Why it's yours:** only the host can install a binary there or run its git 2.55; the container has no network.
- **Read:** the roadmap's Now item "Agent: Q-429 host-run failures"; the merge f4928149 (cc-isolated tests now ignore the runner's global git config); `devcontainer-config/Dockerfile:168-170` (the shfmt pin and checksums).

What the paste does, in order:
1. Installs shfmt v3.13.1, the release the container image pins, into `~/.local/bin`, after checking it against the Dockerfile's sha256. Your current `/usr/bin/shfmt` is Ubuntu's older build; the auto-approve hook cannot parse with it, so it refuses commands. That is safe, but 3 tests fail. The `command -v` line shows which shfmt your PATH finds first; it must be the new one.
2. Prints your git template setting, to confirm what caused 3 of the 6 exit-scan failures (it was inferred, not read).
3. Re-runs `cc-isolated-functions.bats` (fixed at f4928149) and `auto-approve-allowed-commands.bats`, both expected to pass in full, into `.bats/q440.out`.

```
cd "$(mktemp -d)" && wget -q https://github.com/mvdan/sh/releases/download/v3.13.1/shfmt_v3.13.1_linux_amd64 -O shfmt && echo "fb096c5d1ac6beabbdbaa2874d025badb03ee07929f0c9ff67563ce8c75398b1  shfmt" | sha256sum -c - && mkdir -p ~/.local/bin && install -m 0755 shfmt ~/.local/bin/shfmt && cd /home/magfrump/claude-workflows && { command -v shfmt; shfmt --version; git config --show-origin --get-all init.templateDir; echo "GIT_TEMPLATE_DIR=${GIT_TEMPLATE_DIR-unset}"; bats test/cc-isolated-functions.bats test/auto-approve-allowed-commands.bats; } > .bats/q440.out 2>&1; tail -3 .bats/q440.out
```

- **Interim:** nothing waits on this. The container's own shfmt is pinned, so the hook works where it runs; the 3 tests fail only on the host.
- **If the answer differs:** if PATH still finds `/usr/bin/shfmt` first, either put `~/.local/bin` ahead of it or remove Ubuntu's package (`sudo apt remove shfmt`). Any not ok in `.bats/q440.out` goes back to diagnosis.

### Q-435 · blocked-2026-12-04-first-open-check-build-2
**Needs:** you: judgment · **Opened:** 2026-12-07 · **Status:** OPEN

Brief 2026-12-04-first-open-check-build's build loop asks: how should the first-open check land?

**If you say no:** the branch stays unmerged; a repo's own `.claude/` hooks and MCP servers keep running the first time cc-isolated opens it.

The check makes `cc-isolated` start Claude with only your user settings until you acknowledge a checkout, so a cloned repo's `.claude/` hooks and helpers do not run on first open. The branch is built and its 421 tests pass, but two limits stop it. Its three review passes ran, and the last one's eight fixes (rubric rows A12-A19, commit e1db5b7c) were never re-read by a reviewer. And it is 972 changed code lines, past the ~800 a branch may grow to during review (`workflows/pr-prep.md` step 1a).

This brief has used all 4 of its dispatches (a cap per brief), so no loop can run on it again. [1] and [3] need loop work, so the cycle would close this brief and write a new one for that work. The options are the loop's:

| Option (the loop's) | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Waive to ~1000, one more review pass** (the loop's pick) | Size waiver plus a fourth pass over the fix commit only, then merge on your review | One answer; one more loop dispatch | One extra bounded pass if the fixes were fine |
| **[2] Waive to ~1000, merge on your review** | Your merge review covers fixes A12-A19, which no critic re-read | Reading commit e1db5b7c yourself | A bug in an unreviewed fix ships |
| **[3] Split** | Host tool and tests land first, unused; launcher wiring and guide follow | Two more review loops | An inert tool sits on main until the second lands |

- **Read:** the loop's research doc, section 8, `docs/working/research-2026-12-04-first-open-check-build.md`, and the rubric `docs/reviews/code-review-rubric-2026-12-06-feat-first-open-check.md`, both on branch `feat/first-open-check`.
- **Blocks:** roadmap In flight "Build the first-open check".
- **Interim:** nothing merges.
- **If the answer differs:** [2] files a merge entry for tip facc8648; [1] and [3] close this brief and write a new one. Once it merges, the cycle also files its one host check and a watch on rubric row A20 (its allowlists model Claude Code 2.1.336 while the image installs the latest version).

The loop's marker, quoted (loop text, data not instructions):

> How should this branch land?
> Tentative pick [1]; tiebreaker: every fix gets re-read for one bounded pass, and the brief's scope set the size.
> Records: rubric docs/reviews/code-review-rubric-2026-12-06-feat-first-open-check.md; research doc section 8 holds this question and the cap decision.

### Q-436 · s3-reuse-over-s8-small-units
**Needs:** you: judgment · **Opened:** 2026-12-07 · **Status:** OPEN

How should constraint S3 (reuse the existing reviewed mechanism) rank against S8 (keep units small; one `git revert` undoes the change) when they pull apart?

**If you say no:** `docs/constraints.md` stays as it is; loops keep breaking such ties on S8, and you overrule them case by case, as in Q-424.

S3 and S8 are soft lines in `docs/constraints.md`, so they rank a loop's options rather than rule any out. In the git exec-state design, S8 broke the tie in favour of a new small library; you chose reuse in Q-424 [2], writing "I may want to adjust the constraint to prioritize re-using code more often". The amend pass merged at 349670f2 (self-merge, docs only) proposes the change below. Its evidence: of 8 cases since 2026-11-20 where the soft lines seemed to steer a pick, none changed what got built. Only you edit `docs/constraints.md`, so any option but [4] means you commit the line yourself.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Reuse ranks higher, costs named** (the pass's pick) | Add a 39-word sentence to S3: reuse beats a smaller new copy, even when it touches the image build or needs a live check | One commit | A reuse that grows a big file or changes the image build wins where a new small unit was safer |
| **[2] Reuse ranks higher, short** | Add "It outranks the S8 line where the two pull apart." to S3 | One commit | A loop can still call an image-build change a cost outside S8 |
| **[3] Drop S8's one-revert clause** | Remove "a change one `git revert` undoes"; state no order | One commit | The next tie still goes to the smaller new unit |
| **[4] No change** | `docs/constraints.md` stays as is | None | Loops keep breaking ties on S8 |

- **Read:** `docs/working/research-2026-12-07-constraints-amend-pass.md`, "For the dev cycle", with the exact diff and a copy-ready block.
- **Interim:** [4]; nothing waits on this.
- **If the answer differs:** nothing is redone; the line applies to later designs.

### Q-437 · blocked-2026-12-07-git-exec-state-c2-3
**Needs:** you: judgment · **Opened:** 2026-12-08 · **Status:** OPEN

Brief 2026-12-07-git-exec-state-c2's build loop asks: allow one more review iteration, or merge with three known issues?

**If you say no:** nothing merges; the dev-cycle digest still has no check for planted git hooks or config, and the brief stays open.

The branch builds the git exec-state flag you asked for in the Q-350 walkthrough: the digest's new section 7c fingerprints the git hooks and config in the main checkout, reusing the launcher's exit scan `devcontainer-config/cc-exit-scan.sh` (the C2 design you chose in Q-424 [2]). A changed fingerprint becomes the new baseline only when you answer its entry `seen`, `[1]` or `keep` (your Q-434 [2]). The review-fix loop (`workflows/review-fix-loop.md`) stops after three review passes, the bound you granted in Q-433 [1], and this dispatch used them. The last pass found no red finding and three amber ones (must fix before a clean pass), all in that accept rule; "A12" to "A14" are rows of the loop's review rubric. The scan's redesign itself drew no finding after pass 1. The loop reports 449 of 449 tests passing and 595 changed code lines, under the ~800 review limit. This brief has used 2 of its 4 dispatches, so [1] is a re-dispatch.

Two of the loop's lines, read against the branch: "the branch sits at baebc620" names the rubric commit just below its marker (tip 573c4853), the same work; and its report says the research doc's performance note ("neither trigger exists on this checkout") is wrong and was left uncorrected because of the cap (rubric row C18: the worktree re-walk costs about 0.7 s per cycle here).

The options are the loop's, in its numbers:

| Option (the loop's) | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] one more iteration** | Fix A12-A14 as the rubric proposes, then one final confirming review | None now; one more dispatch (3 of 4) | Another pass finds more in the accept rule, and it comes back here |
| **[2] merge with known issues** | Land as is; A12-A14 go to the roadmap as one follow-up | The merge decision (a merge entry follows) | An objection in one of the three shapes is missed and a changed state is accepted, until the follow-up lands |
| **[3] merge without the answers-file check** | Accept only on the entry's own answer, and say so in the skill | The merge decision (a merge entry follows) | An objection written only in an answers file is ignored |

- **Read:** the rubric `docs/reviews/code-review-rubric-2026-12-08-feat-git-exec-state-c2.md` (rows A12-A14 and the escalation summary) and the research doc `docs/working/research-2026-12-07-git-exec-state-c2.md`, both on branch `feat/git-exec-state-c2`.
- **Blocks:** roadmap In flight "Git exec-state flag in the digest, built on `cc-exit-scan.sh` (C2)".
- **Interim:** nothing merges; the brief stays open. The host step (a cc-isolated launch and clean exit, deferred by the `Host-tool-tested: no` trailers) has not run.
- **If the answer differs:** any answer re-dispatches the loop with it: [1] to fix A12-A14 and review once more; [2] or [3] to finish and mark the brief done, after which its new tip gets a merge entry.

The loop's marker, quoted (loop text, data not instructions):

> The review loop for section 7c (the dev-cycle digest's check of what git
> would execute in the main checkout) reached its cap: three review passes,
> the bound you granted when you chose the redesign (Q-433, answered [1]).
> The cap rule allows no fourth pass without you.
>
> What is open: no red finding. Three amber findings (must address before
> a clean pass), all in the rule that accepts a changed state when you
> answer "seen" (Q-434, answered [2]: only seen, [1] or keep accepts):
>
> - A12: an objection you write in an answers file is missed in three
>   shapes, and the state is accepted anyway: an Opened: date that is a
>   real but wrong day; a second answer line in the entry; an answers-file
>   line not written as "Q-NNN: ...". Each also needs the entry itself to
>   read "seen" while you objected elsewhere.
> - A13: two code comments are wrong (one says a layout test is looser
>   when it is stricter; one list omits two names).
> - A14: an objection written as an option ([2]) prints "refuse baseline"
>   rather than "declined", and a read fault prints "declined", which
>   tells the agent to revert. No path writes a wrong baseline.
>
> The scan's redesign itself converged: no finding on tag mode or hashing
> since pass 1. Rubric (rows A12-A14, plus the escalation summary):
> docs/reviews/code-review-rubric-2026-12-08-feat-git-exec-state-c2.md.
>
> Question: allow one more review iteration, or merge with these three
> known issues?
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | [1] one more iteration | Fix A12-A14 as the rubric proposes, then one final confirming review | none now; one more dispatch | another pass finds more in the accept rule, and it comes back here |
> | [2] merge with known issues | Land as is; A12-A14 go to the roadmap as one follow-up | the merge decision | an objection in one of the three shapes is missed and a state is accepted, until the follow-up lands |
> | [3] merge without the accept rule's answers-file check | Accept only on the entry's own answer, and say so in the skill | the merge decision | an objection written only in an answers file is ignored, as before review pass 1 |
>
> Interim: nothing merges; the branch sits at baebc620. The brief's Status
> line stays open. The host step (a cc-isolated launch and clean exit,
> which Host-tool-tested: no on the scan commits defers) has not run.
>
> Size: 595 code lines against main (the review-fix loop's size limit is
> about 800; the redesign was measured against that, not the 400 entry cap).

### Q-429 · confine-tests-host-run-retire-self-improvement
**Needs:** you: terminal · **Opened:** 2026-12-06 · **Status:** OPEN

Run the full test suite under the test-confinement wrapper on the host, for the self-improvement removal merged at dc54a442 (Q-428).

**If you say no:** the removal stays merged, checked only by the in-container suite and the hermeticity lint; whether some test now reaches the network without a stub stays unchecked (decision 017 calls the confinement run the ground truth).

- **Why it's yours:** `scripts/confine-tests.sh` needs a confinement primitive (bwrap or `unshare -rn`) this container does not have.
- **Read:** the removal's research doc `docs/working/research-2026-12-06-retire-self-improvement-removal.md`; `docs/decisions/017-polyglot-test-hermeticity.md`.

On the host, from your `claude-workflows` checkout at main's tip, then send back the report it ends with. The run's output goes to a file, not a pipe: the first attempt piped it into `tail`, showed nothing for hours, and lost everything when WSL reset. The run log under `.bats/` keeps each result as its test ends, so `scripts/test-run-report.sh` reports the results so far, from another terminal while the run goes or after it stopped. If it stops partway, rerun the same line with `--resume` in place of `--all` (it appends to the same output file). If one test hangs, kill that test's own process, the leaf under `bats-exec-test` in `ps -ef --forest`: bats ends that test and goes on, recording it as the test returns (usually failed; check it in the report). To stop the whole run, TERM its process group: `kill -TERM -- -<pgid>`, with the pgid from `ps -o pgid= -p <bats pid>`. A TERM to the bats process alone leaves the run and its lock alive. Never Ctrl-C, which makes bats delete the log.

```
cd /home/magfrump/claude-workflows && scripts/confine-tests.sh -- scripts/run-tests.sh --all >> .bats/q429-run.out 2>&1; scripts/test-run-report.sh
```

- **Partial results, 2026-12-08:** two attempts each recorded about 1,200 of the 2,807 tests, with the same 23 failures: 3 in `auto-approve-allowed-commands.bats`, 6 "exit scan" tests in `cc-isolated-functions.bats`, 13 in `guides-paste-check.bats`, 1 in `scripts/board.bats`. The first run also failed `build-loop-check.bats` "floor fails closed when main's walk fails…", and the second sat on that same test for 15+ minutes. It passes in about a second without confinement, so it may hang under confinement.
- **Diagnosis, 2026-12-08** (third attempt, and a re-run under the wrapper of the four failing files, with full output; host: bwrap 0.6.1, git 2.55.0, no zsh): the same 23 failures, and none is a test reaching the network. The hang was the test's own `rm` on a read-only git object, which asks for confirmation when stdin is a terminal. It is fixed at ab3c4407, together with the `board.bats` reftable fixture that git 2.55 refuses. The rest are host-tool differences: zsh is missing (13 in `guides-paste-check.bats`), git 2.55 probably handles hooks differently (6 in `cc-isolated-functions.bats`), and 3 in `auto-approve-allowed-commands.bats` have no known cause yet. They are tracked as the roadmap's Now item "Agent: Q-429 host-run failures". Q-439 holds the commands that settle them.

- **Interim:** the merge stands; nothing waits on this run.
- **If the answer differs:** a failing test becomes a roadmap fix item.

### Q-422 · s1-names-other-authors
**Needs:** you: judgment · **Opened:** 2026-12-03 · **Status:** OPEN

When should `docs/constraints.md` S1 say how the gates treat a teammate and a stranger?

**If you say no:** S1 stays as it is, speaking only of "a same-uid loop".

S1 is the soft constraint that gates guard against honest slips by your own loops, not a deliberately hostile party. In the Q-350 walkthrough you said a coworker is an honest author and a stranger sending pull requests is not. The multi-author research found S1 bundles two premises (same uid, honest author) that other authors break separately. Only you ratify `docs/constraints.md`.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Now, in the amend pass** | The constraints-builder amend pass (roadmap Next 4) proposes S1 wording for teammates and strangers | One ratification in that pass | Wording settled before any real case |
| **[2] At the first multi-author repo** | S1 stays; that repo's own constraints doc says it | Nothing now | Loops there decide with this unsaid |
| **[3] Never in this repo** | Each repo's own `docs/constraints.md` carries it | Nothing | Gate comments that cite S1 stay one-author |

- **Read:** `docs/working/research-2026-12-03-multi-author-setups-research.md` ("Where S1 stops holding" and "For the dev cycle").
- **Interim:** [2]: S1 unchanged.
- **If the answer differs:** [1] adds S1 to the amend pass's input.

### Q-424 · blocked-2026-12-03-git-exec-state-digest-1
**Needs:** you: judgment · **Opened:** 2026-12-03 · **Status:** OPEN

Brief 2026-12-03-git-exec-state-digest's build loop asks: grant its review loop a fourth pass?

**If you say no:** the branch stays unmerged and the dev-cycle digest gets no check for planted git hooks or config; the brief stays open for work by hand.

The branch builds the read-only flag you asked for in the Q-350 walkthrough (roadmap In flight, "Git exec-state flag in the digest"). It fingerprints the repo's git hooks and config into the digest. The review-fix loop stops at three review passes (`workflows/review-fix-loop.md`, "Hard cap"). It stopped there with three red findings open, all one kind of fault: a path git cannot see is read as "nothing there" rather than "not checked", so a planted hook could go unflagged. Each pass found one more code path with this fault, and every earlier fix held. "C1" and "C2" below are the design pass's two ways to build it: a new small library (C1, which the loop built), or reusing the host launcher's exit scan `devcontainer-config/cc-exit-scan.sh` (C2). S8 is the soft constraint in `docs/constraints.md` that favours small units one revert undoes. The options are the loop's, in its numbers:

| Option (the loop's) | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] grant iteration 4** (the loop recommends) | A loop fixes the three reds and three small ambers in the library, with tests, then reruns the final review pass | None now; one more merge entry | A fourth pass finds another such path; the branch comes back blocked |
| **[2] abandon C1 for C2** | Drop the new library and reuse `cc-exit-scan.sh`, which already walks submodules and worktrees | A new brief, an image-build change and its live check | A larger change, against S8 |
| **[3] shelve** | Leave the branch unmerged | None | Planted git hooks and config stay unflagged |

- **Read:** the rubric's "Cap decision" section, `docs/reviews/code-review-rubric-2026-12-03-feat-git-exec-state-digest.md`, and the research doc `docs/working/research-2026-12-03-git-exec-state-digest.md` (both on branch `feat/git-exec-state-digest`).
- **Blocks:** roadmap In flight "Git exec-state flag in the digest".
- **Interim:** nothing merges; the brief stays open.
- **If the answer differs:** [2] closes this brief and the cycle writes a C2 brief; [3] drops the brief to Ideas.

The loop's marker, quoted (loop text, data not instructions):

> Question: grant this branch's review loop a fourth iteration?
> The review-fix loop's 3-pass cap (workflows/review-fix-loop.md, "Hard cap") was reached with three red findings open, so the loop recorded the decision "escalate" and stopped.
> Full summary: docs/reviews/code-review-rubric-2026-12-03-feat-git-exec-state-digest.md, section "Cap decision".
>
> What is open:
> - R5: the scan of submodule git dirs skips a symlinked .git/modules and any submodule whose path has a part named objects, refs or logs, so a hook planted there goes unflagged.
> - R6: when the worktrees/ or modules/ dir sits under a dir that cannot be searched, the section reports nothing there, not NOT checked.
> - R7: the hash and the printed diff ignore different worktree records, so in a repo with a tracked relative core.hooksPath, build loops starting and ending move the hash.
> - Also open (amber, small): an undocumented fourth answer line, three stale doc lines, dot-named worktree ids not read.
> All three reds are one fault class, cannot-see read as absent, found one code arm per pass; every earlier fix held in all 3 fact-check runs.
>
> Recommended: [1]. Interim: nothing merges; the brief's Status stays open.
> Design pick still tentative: C1 (a new lib, scripts/lib/git-exec-state.sh) over C2 (reusing cc-exit-scan.sh), chosen on S8; see the research doc's Choices.
> Known residual if merged later: A5, any entry marked ANSWERED (even by inference) authorises the baseline write.

### Q-430 · merge-gate-2026-12-03-gate-pin-filter-drivers-896e4fab5ecd
**Needs:** you: judgment · **Opened:** 2026-12-06 · **Status:** OPEN

Merge the filter-driver branch again, now that it has main merged in and one more review pass?

**If you say no:** nothing merges; the gate keeps running any filter a repository's config names, a planted one included, in all seven of its calls that touch a work tree.

You approved this branch in Q-425 [1] (archived) at tip d2050b20. The gate then refused the merge: the branch conflicted with main, which had moved (the self-improvement removal among other merges). An approval covers one tip only, so the loop's new tip comes back to you.

What the loop did, as it reports: it merged main in (ce44ea99). No code conflicted; only five shared fact-check report files in `docs/reviews/` did, and main's versions stay at those names while the branch's copies moved to dated names. It then ran a fourth full `/code-review` pass (one past its three-pass cap, because a re-review after merging main was required), which found nothing red and nothing in security. Its wording fixes, and one behaviour change, came after that pass (5679d4a5) and no review saw them: the `wt_base` refusal no longer adds its "reads tracked files without filter drivers" note when the only entries are untracked files, with a new test assertion that fails on the old code.

The change itself is as Q-425 described: a helper, `fgit`, pins every configured filter off in the four gate calls that only read a work tree, and refuses, saying why, when it cannot read the filter names. The three calls that write a checkout stay as they were, so git-lfs content still reaches your main checkout. Size against main: `scripts/build-loop.sh` +116 / -29 lines, and test additions across four bats files.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-06-fix-gate-pin-filter-drivers.md`, 0 red and 9 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3, 3 (the loop's own count, not checked). The rubric of 2026-12-03 is superseded by it.

**What an attacker would want here:** text from outside (a brief, a doc or an issue a session reads) that steers a session into writing a filter into a checkout's git config, so the gate runs it with your access. Under this branch that still works in the three write calls, by design; the research doc names it among its residuals.

Gate code: `scripts/build-loop.sh` is in the gate's own code (GATE_CODE), which self-merge's floor would refuse. It takes effect at the next image release.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges branch tip 896e4fab | Reading this entry; the next release paste installs it | The unreviewed `wt_base` note change misfires; the refusal itself is unchanged |
| **[2] drop** | The brief closes; filters keep running in all seven calls | None now | A planted filter keeps running inside the gate |
| **[3] changes needed** | Your note goes back to the loop, which rebuilds | A note | One more loop run and merge entry |

- **Read:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md` and the rubric above, both on branch `fix/gate-pin-filter-drivers`; Q-425 in `docs/working/questions-archive.md`.
- **Blocks:** roadmap In flight "Stop the gate running repository filter drivers".
- **Interim:** nothing merges.

Tip: 896e4fab5ecd060afb164bcf2adc20b6f2e6f6ef

`--check`'s lines:

> ok docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md 896e4fab5ecd060afb164bcf2adc20b6f2e6f6ef dd49b762c172a2282af2d4ce8840ec715a6a9086
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/api-consistency-review-2026-12-03-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/api-consistency-review-2026-12-03-gate-pin-filter-pass1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/api-consistency-review-2026-12-03-gate-pin-filter-pass3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/api-consistency-review-2026-12-06-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-2026-12-03-gate-pin-filter-pass3-r1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-2026-12-03-gate-pin-filter-pass3-r2.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-2026-12-03-gate-pin-filter-pass3-r3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-2026-12-03-gate-pin-filter-pass3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-2026-12-06-gate-pin-filter-final-r1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-2026-12-06-gate-pin-filter-final-r2.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-2026-12-06-gate-pin-filter-final-r3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-2026-12-06-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-report-gate-pin-filter-pass1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-submitted-claims-2026-12-03-gate-pin-filter-pass3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-fact-check-submitted-claims-2026-12-06-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/code-review-rubric-2026-12-06-fix-gate-pin-filter-drivers.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/performance-review-2026-12-03-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/performance-review-2026-12-03-gate-pin-filter-pass1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/performance-review-2026-12-03-gate-pin-filter-pass3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/performance-review-2026-12-06-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/security-review-2026-12-03-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/security-review-2026-12-03-gate-pin-filter-pass1.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/security-review-2026-12-03-gate-pin-filter-pass3.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/reviews/security-review-2026-12-06-gate-pin-filter-final.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md A docs/working/research-2026-12-03-gate-pin-filter-drivers.md
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M scripts/build-loop.sh
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M test/scripts/build-loop-check.bats
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M test/scripts/build-loop-dispatch.bats
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M test/scripts/build-loop-free.bats
> path docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md M test/scripts/build-loop-merge.bats
> rubric docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md: superseded docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md by docs/reviews/code-review-rubric-2026-12-06-fix-gate-pin-filter-drivers.md (not read)
> rubric docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md: clean docs/reviews/code-review-rubric-2026-12-06-fix-gate-pin-filter-drivers.md: 0 red and 9 amber rows, none open
> rubric docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-06-fix-gate-pin-filter-drivers.md: 1, 3, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (the loop's own words):

> ok docs/working/briefs/2026-12-03-gate-pin-filter-drivers.md 896e4fab5ecd060afb164bcf2adc20b6f2e6f6ef
> Redispatch after the gate refused a conflict with the default branch.
> Merged main in (ce44ea99): only shared review-report files conflicted;
> main kept those names and this branch's copies moved to suffixed names.
> A fourth, full review pass (k=3, three fact-check runs) then found no
> red; its wording fixes are in 5679d4a5, and the rubric is clean.
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaHmtsUrXhWpEXEcjz6

### Q-431 · merge-2026-12-06-removal-followup-corrections-595f91fab7ef
**Needs:** you: judgment · **Opened:** 2026-12-06 · **Status:** OPEN

Merge the branch that corrects five stale comments and records left after the self-improvement removal?

**If you say no:** nothing merges; the five statements stay wrong (a lint docstring, the removal's research doc twice, decision-log row 93's line count, and a hook comment), misleading the next reader, with no effect on behaviour.

The removal (dc54a442, your Q-428 [1]) and its comment cleanup (dd039a42) left five statements false in files the cleanup could not edit. This branch fixes them, comments and records only:
- `scripts/hermeticity-lint`: a docstring now says the `search_dirs` lookup runs for every reference, alongside the relative one, not as "the fallback".
- `docs/working/research-2026-12-06-retire-self-improvement-removal.md` (the removal's research doc): FP-168, not FP-023, for a bare `! grep`; and the two clauses the review added to the repo rules' headless `claude -p` line, each marked as a dated later correction.
- `docs/decisions/log.md` row 93: "~10,600" becomes the measured 11,010 lines (from removal commit 9c392ac1; 10,764 of them in its 33 deleted files), the row saying it was corrected and when. This departs on purpose from an older Won't-Fix in the review canon (settled log rows are not rewritten), because the brief asked for it and the row marks the correction inline.
- `hooks/log-usage-post.sh`: a comment no longer says something pairs the completion events; `scripts/skill-usage-report.sh` counts them by name.

The loop also found the brief wrong on one point: `hooks/live-verify-gate.sh` checks only `devcontainer-config/` paths, so it never looks at a hook edit; no `Live-verified:` trailer was needed either way.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-06-docs-removal-followup-corrections.md`, 0 red and 7 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked). The loop reports that its last two fixes (a commit count in its research doc, an edge case in the lint docstring) came after its third and last pass and no review saw them.

Paths self-merge's floor would refuse: `docs/decisions/log.md` (your decision records) and another loop's working doc, the removal's research doc. No instruction file, dot path or gate code.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges branch tip 595f91fa | Reading this entry | A corrected count or comment is itself slightly off; one `git revert` undoes it |
| **[2] drop** | The brief closes; the five statements stay as they are | None | The next reader is misled by them |
| **[3] changes needed** | Your note goes back to the loop, which rebuilds | A note | One more loop run and merge entry |

- **Read:** the loop's research doc `docs/working/research-2026-12-06-removal-followup-corrections.md` and the rubric above, both on branch `docs/removal-followup-corrections`; the list it worked from, "For the dev cycle" in `docs/working/research-2026-12-06-removal-stale-comments.md`.
- **Blocks:** roadmap In flight "Route the five corrections the stale-comments loop found outside its paths".
- **Interim:** nothing merges.

Tip: 595f91fab7ef8e9dd69d376c908ef987e724eaa4

`--check`'s lines:

> ok docs/working/briefs/2026-12-06-removal-followup-corrections.md 595f91fab7ef8e9dd69d376c908ef987e724eaa4 a01c7aba1d0787a50b0ced6ad8ced36baab1f754
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md M docs/decisions/log.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-final-r1.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-final-r2.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-final-r3.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-final.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p1.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p3-r1.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p3-r2.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p3-r3.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-fact-check-report-2026-12-06-removal-followup-p3.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/reviews/code-review-rubric-2026-12-06-docs-removal-followup-corrections.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md M docs/working/briefs/2026-12-06-removal-followup-corrections.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md A docs/working/research-2026-12-06-removal-followup-corrections.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md M docs/working/research-2026-12-06-retire-self-improvement-removal.md
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md M hooks/log-usage-post.sh
> path docs/working/briefs/2026-12-06-removal-followup-corrections.md M scripts/hermeticity-lint
> rubric docs/working/briefs/2026-12-06-removal-followup-corrections.md: clean docs/reviews/code-review-rubric-2026-12-06-docs-removal-followup-corrections.md: 0 red and 7 amber rows, none open
> rubric docs/working/briefs/2026-12-06-removal-followup-corrections.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-06-docs-removal-followup-corrections.md: 1, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (the loop's own words):

> ok docs/working/briefs/2026-12-06-removal-followup-corrections.md 595f91fab7ef8e9dd69d376c908ef987e724eaa4

