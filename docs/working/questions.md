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
| [Q-453](#q-453--merge-2026-12-09-first-open-wiring-02428ccb06c7) | you: judgment | Merge unit 2 of the first-open check (the wiring that makes the tool run at every launch) at 02428ccb, when... | 2026-12-10 |
| [Q-454](#q-454--blocked-2026-12-09-git-exec-state-accept-rule-1) | you: judgment | Brief 2026-12-09-git-exec-state-accept-rule's build loop asks: grant one more review-fix iteration for the ... | 2026-12-10 |
| [Q-429](#q-429--confine-tests-host-run-retire-self-improvement) | you: terminal | Run the full test suite under the test-confinement wrapper on the host, for the self-improvement removal me... | 2026-12-06 |
| [Q-443](#q-443--image-lag) | you: terminal | Install the release that carries both `questions.sh counts` fixes you approved (Q-441 and Q-445) and the ga... | 2026-12-09 |
| [Q-447](#q-447--s3-reuse-line-commit) | you: terminal | On the host, commit the sentence you chose in Q-436 [1] onto the end of constraint S3 in `docs/constraints.... | 2026-12-09 |
<!-- index:end -->

## Open

### Q-454 · blocked-2026-12-09-git-exec-state-accept-rule-1
**Needs:** you: judgment · **Opened:** 2026-12-10 · **Status:** OPEN

Brief 2026-12-09-git-exec-state-accept-rule's build loop asks: grant one more review-fix iteration for the redesigned accept rule, merge with one known red, or pause for a larger redesign?

**If you say no:** nothing merges. The dev-cycle digest still has no check for planted git hooks or config in the main checkout, and the branch sits at its blocked marker. The brief has 2 of its 4 build-loop dispatches left.

This is the redesign you chose in Q-451 ("redesign"). It is section 7c of the digest: a fingerprint of what git would run in the main checkout, which you accept as the new baseline by answering its entry. The new accept rule is built and tested. It accepts only when every line added to the entry after filing, and every answers-file line naming the entry's ID, reads `seen`, `[1]` or `keep`; anything else declines. All 12 objection shapes that the old rule missed now decline, and so does "seen, but revert it". The loop's three review passes (the cap in `workflows/review-fix-loop.md`) each found something, and one red is still open:

- **R2:** before accepting, the rule checks that the entry reads ANSWERED. It reads that from every Needs-shaped line in the entry, not only the entry's own header. So an entry still OPEN can get a baseline written, but only when both of these hold: another line in it (a fenced example, say) ends "Status: ANSWERED", and two answers files disagree about the entry. No objection gets through, because every line read must still say seen, [1] or keep. The loop and two critics call the fix a few lines (read the Status from the first unfenced Needs line only).
- Four ambers (should-fix) are open too, A16 to A19. The main one: the cycle's route that closes an entry answered in an answers file accepts "Q-NNN: 1", which this rule then declines, so such an answer is recorded but writes no baseline.

One correction to the loop's text below: its interim says "main still has the old rule". Main has no 7c section at all; neither the earlier C2 branch nor this one has merged.

The options are the loop's, in its numbers:

| Option (the loop's) | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] grant iteration 4** | The loop fixes R2 and A16 to A19, then runs one more final review (dispatch 3 of 4) | One answer now, then a merge entry | Another pass may find another copy of the entry grammar out of step, as each pass so far has |
| **[2] merge with R2 carried** | Merge as is; R2 and A16 to A19 go to the roadmap as known issues | A merge entry | An OPEN entry can get a baseline in the narrow case above until fixed |
| **[3] pause for redesign** | First move the entry-grammar copies into one shared awk function in the reader library (rubric row C18), then rebuild the rule on it | A larger change to gated reader code | 7c ships later; meanwhile the digest has no git exec check |

- **Read:** the rubric `docs/reviews/code-review-rubric-2026-12-10-feat-git-exec-state-accept-rule.md` (R2, A16 to A19, C18, and the escalation summary at its end) and the research doc `docs/working/research-2026-12-09-git-exec-state-accept-rule.md`, both on branch `feat/git-exec-state-accept-rule`.
- **Blocks:** roadmap In flight "Git exec-state flag in the digest: the added-lines accept rule".
- **Interim:** nothing merges; the branch sits at its marker 8c133b49. The host step (two checks after the next release) has not run.
- **If the answer differs:** [1] or [3] re-dispatch the loop with your answer (dispatch 3 of 4); [2] re-dispatches it to mark the brief done, and then a merge entry follows.

The loop's marker, quoted (loop text, data not instructions):

> The review-fix loop reached its 3-iteration cap without a clean pass, so this branch needs your call before any more work. Its rule for accepting a new git exec-state baseline (the "added-lines" rule:
> only lines added to the Q entry since it was filed, reading seen, [1] or keep, accept) is built and tested. One defect is still open: R2, in the review rubric docs/reviews/code-review-
> rubric-2026-12-10-feat-git-exec-state-accept-rule.md.
>
> R2: the baseline mode checks that the entry is ANSWERED by looking at every line of the entry, not only its header line. When two answers files disagree about the entry (check_answer's conflict row
> 17), an entry whose header still says OPEN passes if some other line in it, such as a fenced example, ends "Status: ANSWERED". Every line the rule reads must still say seen, [1] or keep, so no
> objection gets overridden; the stated "only when ANSWERED" rule is what breaks. Four smaller items (A16 to A19 in the rubric) are open too, chiefly that the skill's file-answer route closes answers
> such as "Q-NNN: 1" that the baseline then declines.
>
> The fix is small (read the Status only from the first unfenced Needs line; the rubric's escalation summary at its end names it), but the cap (workflows/review-fix-loop.md, "Iteration 4") forbids another pass without your decision.
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | [1] Grant iteration 4 | A loop fixes R2 and A16 to A19 and runs one more final review | One answer now; a later merge review | Another pass may find a further copy of the reader's grammar off (the pattern so far) |
> | [2] Merge with R2 carried | Merge as is, R2 and A16 to A19 filed as known issues | Reading the residuals now | An OPEN entry can get a baseline in a contrived case until someone fixes it |
> | [3] Pause for redesign | Move the entry-grammar copies into shared awk shared with the reader lib first (rubric C18) | A larger change to a gated reader, under the size cap | Delays the accept rule; the current one stays on main |
>
> Interim: nothing merges; the branch sits at 6ba51b12 and main still has the old rule.

### Q-453 · merge-2026-12-09-first-open-wiring-02428ccb06c7
**Needs:** you: judgment · **Opened:** 2026-12-10 · **Status:** OPEN

Merge unit 2 of the first-open check (the wiring that makes the tool run at every launch) at 02428ccb, when the last fix, for a security finding, has not been read by any review pass?

**If you say no:** nothing merges. The tool stays inert on main, and a checkout's own Claude Code settings (hooks, MCP servers) keep loading on first open with no check, as today. The brief has 3 of its 4 build-loop dispatches left.

This is the second half of the split you chose in Q-435 [3]; unit 1, the tool alone, merged on Q-452 [1]. This unit makes `cc-isolated` run the tool before every launch. Until you acknowledge a checkout's configuration with the new `cc-isolated --trust-config DIGEST [REPO]`, the session starts with project settings off. The unit also ships the tool in the installer, adds it to the live-verify hook's host-tool list (the hook that asks for a `Live-verified:` or `Host-tool-tested:` trailer), and adds the guide section in `guides/cc-isolated-usage.md`. It fixes unit 1's two wrong header sentences (A24, A25) by pointing the header at the code.

The review loop ran its three passes. Pass 1 found a red (R1: instruction-named files in the settings folder left settings on); it was fixed, and later passes read that fix. Pass 3, the last, found a new red, P3-R1. Pass 2's own fix had turned off errexit (bash's stop-on-error setting) around the check, so a walk list that could not be opened counted nothing, and "nothing counted" turned settings on for a checkout that has configuration. Commit 0e48fbcd fixes it: 40 lines changed outside `docs/`, with a test that fails without the fix. No review pass has read that commit. Unlike unit 1, this tool now runs, so the unreviewed code would guard real launches after the next release.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at 02428ccb; the host check below goes to you as a `you: terminal` entry, and the code goes live with the next release | None more | A flaw in the unreviewed 0e48fbcd turns project settings on when they should stay off, until found |
| **[2] drop** | The brief closes; the tool stays inert on main | None | The first-open check never runs |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4); for example "run one confirming /code-review pass on 0e48fbcd" | Another merge entry, and about one review pass of tokens | That pass may find more, as each pass so far has |

The cycle's lean is [3] with that note, because this is a fail-closed security check that will now run and its last fix is unreviewed. [1] is reasonable too: the fix is small and pinned by a test, and nothing goes live before you run the release paste.

- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-wiring.md`. The gate reads row R1 (red) as open, at status "Fixed (pass-1 fix)": the gate counts that wording as open, but later passes read the fix. Fact-check runs per pass in that rubric: 1, 3, 1, 3 (the loop's own count, not checked). The P3-R1 fix, 0e48fbcd, followed the last pass.
- **Host step after the merge:** one paste in the research doc's "For the dev cycle" section. It installs, launches a fixture checkout with settings off, acknowledges it, and relaunches with settings on. It pays the commits' `Live-verified: no` and `Host-tool-tested: no` trailers.
- **Size:** 424 changed code lines, over the ~400 unit cap only through review fixes, under the ~800 re-check limit.
- **Read:** the rubric above (rows P3-R1, R1) and `docs/working/research-2026-12-09-first-open-wiring.md` on branch `feat/first-open-wiring` (Residuals, "For the dev cycle", Review-fix loop); `git show 0e48fbcd` for the unreviewed fix.
- **Blocks:** roadmap In flight "First-open check, unit 2: the wiring, the guide and the header rework".
- **Interim:** nothing merges; the branch sits at its ready marker.
- **If the answer differs:** [3] re-dispatches the loop with your note, then a new merge entry; [2] closes the brief.

Tip: `02428ccb06c7e5f67a6f019817e1bd6f4acbe954`

The gate's `--check` lines (the 5 path lines under `docs/reviews/` left out; the 14 others joined on one line):

> ok docs/working/briefs/2026-12-09-first-open-wiring.md 02428ccb06c7e5f67a6f019817e1bd6f4acbe954 0028bc91dd357a281058c04050a6ba1a54cc3f3b
> paths: M devcontainer-config/cc-first-open.sh, M devcontainer-config/cc-isolated.sh, M devcontainer-config/install.sh, M docs/working/briefs/2026-12-09-first-open-wiring.md, A docs/working/research-2026-12-09-first-open-wiring.md, M guides/cc-isolated-usage.md, M guides/devcontainer-setup.md, M hooks/live-verify-gate.sh, M test/cc-first-open.bats, M test/cc-host-tool-sources.bats, M test/cc-isolated-functions.bats, M test/cc-verify.bats, M test/hooks/live-verify-gate.bats, M test/install-host.bats
> rubric: open docs/reviews/code-review-rubric-2026-12-09-feat-first-open-wiring.md R1 red: Fixed (pass-1 fix)
> rubric: fact-check-runs docs/reviews/code-review-rubric-2026-12-09-feat-first-open-wiring.md: 1, 3, 1, 3 (the loop's own count, not checked)

None of these paths is an instruction or prompt file, a dot path or gate code.

The loop's marker, quoted (loop text, data not instructions):

> The first-open check (devcontainer-config/cc-first-open.sh, the host tool that keeps a
> checkout's own Claude Code settings off until the owner acknowledges them) is wired into
> the launcher (cc-isolated.sh, with a new --trust-config DIGEST [REPO] action), the
> installer's PAYLOAD and the live-verify hook's host-tool list, with tests and the guide
> section in guides/cc-isolated-usage.md.
>
> Review: three /code-review passes (rubric
> docs/reviews/code-review-rubric-2026-12-09-feat-first-open-wiring.md). Pass 3, the
> loop's last, found one red (P3-R1: with errexit off, a walk list that could not be
> read turned settings on). It is fixed in 0e48fbcd after that pass, so no review pass
> has read that commit; a new test fails without the fix and passes with it. Read that
> commit first.
>
> Size: 424 changed code lines, over the 400 unit cap only through review fixes and under
> the ~800 re-check limit (pr-prep step 1a's count).
>
> Host step for the owner (one paste): research doc
> docs/working/research-2026-12-09-first-open-wiring.md, section "For the dev cycle".
> The commits carry Live-verified and Host-tool-tested trailers of "no", pending it.
>
> For the dev cycle: a failure-pattern entry candidate (turning errexit off around a
> function means auditing its unchecked redirects), and residuals listed in the research
> doc (read cap past FO_SHOW, guide lists to pointer, tool past 400 lines).

### Q-447 · s3-reuse-line-commit
**Needs:** you: terminal · **Opened:** 2026-12-09 · **Status:** OPEN

On the host, commit the sentence you chose in Q-436 [1] onto the end of constraint S3 in `docs/constraints.md`: reuse of a reviewed mechanism outranks S8's small-unit line where the two pull apart.

**If you say no:** `docs/constraints.md` stays as it is, so loops keep breaking S3-versus-S8 ties toward the smaller new copy, and you overrule them case by case, as in Q-424.

- **Why it's yours:** only you edit `docs/constraints.md` (the design constraints every build loop is seeded with); the dev cycle's land refuses it.
- **Read:** `docs/working/research-2026-12-07-constraints-amend-pass.md`, "For the dev cycle" (the sentence and its named cost); Q-436 in `docs/working/questions-archive.md`.

The paste checks that you are on `main` with no edit in `docs/constraints.md` and exactly one S3 line, appends the 39-word sentence to that line, shows the diff and commits that one file. Any failed check stops it with nothing changed.

```
cd /home/magfrump/claude-workflows && test "$(git branch --show-current)" = main && git diff --quiet HEAD -- docs/constraints.md && test "$(grep -c '^S3: Reuse the existing reviewed mechanism' docs/constraints.md)" = 1 && sed -i '/^S3: Reuse the existing reviewed mechanism/s/$/ Where reuse and the S8 line pull apart, reuse ranks higher: changing a reviewed mechanism, even when that touches the image build or needs a live check, beats a new second copy that is smaller or easier to revert./' docs/constraints.md && git diff -- docs/constraints.md && git commit -q -m 'docs(constraints): S3 reuse outranks S8 where they pull apart (Q-436 [1])' -- docs/constraints.md && git -c log.showSignature=false log -1 --oneline
```

- **Interim:** the S3 line stays as it is. The git exec-state build (Q-437) already follows your Q-424 reuse answer, so nothing waits on this.
- **If the answer differs:** if a check fails, the paste prints nothing after it and changes nothing; tell the cycle which check failed.

### Q-443 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-09 · **Status:** OPEN

Install the release that carries both `questions.sh counts` fixes you approved (Q-441 and Q-445) and the gate change that closes an entry you answered in a committed answers file (Q-450).

**If you say no:** the image's gate (built from ad272301c119, the release you installed for Q-432) keeps running: `questions.sh counts` still refuses any window holding Q-416, Q-417 or Q-418 with "nothing counted", so the weekly digest's ask counter and watch Q-381 (how many asks reach you) read nothing; and entries you answer in a `docs/human-author/answers-*` file stay OPEN after the cycle acts on them.

- C (the image): `ad272301c1191b9498475f35bc181ef588ece714`; M (main): `4d7dacc079a0aadc9e311f2e0cf07ffa65506652`
- **Merged without your review:**
  - `07a7da53 Merge branch 'fix/counts-bats-sc2154' (build-loop self-merge)`: one `# shellcheck disable=SC2154` comment line in `test/scripts/questions-counts.bats` (bats sets `$stderr` under `--separate-stderr`), which clears the warning that turned the health check red; no assertion changed.
  - `3967c19f Merge branch 'docs/answers-file-marks-answered' (build-loop self-merge)`: docs only, a research doc on marking entries answered from a committed answers file, its brief and its review records; no script or test changed.
  - `ef922126 Merge branch 'fix/orchestrator-bats-sc2120' (build-loop self-merge)`: the test helper `fa` in `test/scripts/build-loop-orchestrator.bats` no longer takes an argument no test passed, which clears the shellcheck warning that turned the health check red; no assertion changed.
- **What changes for you:**
  - `f32e3bff` (Q-441 [1]): `scripts/questions.sh counts` counts an entry answered "before" its Opened date (a UTC-versus-local date slip) as opened and answered, adds no wait for it to the median or max, and names it on a new stdout line `No wait (answered before its Opened; ...)`. Every other "nothing counted" refusal stays. One new bats case.
  - `84bd18db` (Q-445 [1]): `counts` splits each entry's row on a separator byte (`\037`) instead of a tab, so an entry with an empty slug is refused every time, and one holding that byte in its heading, Needs line or summary is refused by ID; three new bats cases; the `archive_dates` comment says Opened usually carries the local date. On the repo's own data the output matches the previous code's (the loop's claim). This leaves the shellcheck warning at `test/scripts/questions-counts.bats:121` as it was (roadmap Now agent work).
  - `6dbe468b` (Q-450 [1]): `scripts/build-loop.sh`'s `--cycle-diff` and `--land-cycle` take `--file-answered Q-NNN`, which accepts only Status OPEN to ANSWERED plus one line `Q-NNN: [N] (from PATH:LINE)` equal to the line the gate rebuilds from your answers file on main; `check_answer` (`scripts/lib/dev-cycle-read.sh`) gains row 20 (a closed entry whose cited line is later deleted or changed reads as a skip); `skills/dev-cycle/SKILL.md` steps 7 and 9 write and land the close, and do nothing while the installed gate lacks the flag; decision-log row 94 states the residual. Six new bats cases and one changed. Its last fix commit (adc3f68e) had no review after it (the three-pass cap).
  - `7c60c192` (Q-452 [1], approved merge): adds the first-open host tool `devcontainer-config/cc-first-open.sh` and `test/cc-first-open.bats`, inert: nothing sources or runs it and the installer does not ship it until unit 2. Two header-comment sentences (A24, A25) are known wrong and go to unit 2.
  - `697ac7ff` (Q-442 [1]): docs only, the after-the-fact review of the hand-merged test-run resume change; no script or test changed.
- Routine: 29 cycle lands (`87ffc3e2`, `dafb08b9`, `22354e65`, `e72e38b4`, `8aba036c`, `6fe08abd`, `b716675e`, `26b532af`, `31511770`, `f359c453`, `e10428bb`, `ed9a8943`, `b5c617c9`, `08a8cd08`, `530b3b34`, `1d94e8d0`, `d6b805c6`, `59aa5775`, `1e385d91`, `f67a6b00`, `691b22cf`, `d818f767`, `cb4f2545`, `51a644d9`, `d48bc46e`, `0eff7593`, `86b61f6e`, `6d3519e7`, `4d7dacc0`), 2 hand commits of answers (`d6cfb215`, `ceb272da`); `d6b805c6` also carries your session answers Q-448, Q-449 and Q-450 and 1 hand commit of harness feedback (`e0153779`, docs only).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' ad272301c119..4d7dacc079a0aadc9e311f2e0cf07ffa65506652`
- Paths changed outside `docs/`: `devcontainer-config/cc-first-open.sh`, `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`, `scripts/questions.sh`, `skills/dev-cycle/SKILL.md`; under `test/`: 4 paths; under `docs/`: 152 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: only if the install re-blesses (it does when a release changes a file under `devcontainer-config/` or `hooks/`; this one changes neither, so it should not), send back the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list` (for watch Q-167, the probes owed after an install)
- Ask: on the host, the five-line Gradle fronting probe written in watch Q-393, and send back its lines (for watch Q-393, whether the Gradle plugin host fronts other registries; not sent back at the Q-432 release)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "4d7dacc079a0aadc9e311f2e0cf07ffa65506652:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 4d7dacc079a0aadc9e311f2e0cf07ffa65506652: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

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
- **Hang, 2026-12-10:** the 12-09 run and its `--resume` both stopped on test 1363, `build-loop-orchestrator.bats` "SKILL.md step 0.1's release paste installs…". Its `typed()` piped lines into `timeout 30 bash -i`. Run from a terminal, that interactive bash stops itself waiting for the terminal and ignores the timeout, so the test never returns. Fixed at 9fe72edd (`setsid -w`), which was reproduced under `script(1)`. Kill the stuck run (killing the test alone does not help: the next `typed` call hangs the same way) and rerun with `--resume`.

- **Interim:** the merge stands; nothing waits on this run.
- **If the answer differs:** a failing test becomes a roadmap fix item.

