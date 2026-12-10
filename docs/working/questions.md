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
| [Q-451](#q-451--blocked-2026-12-07-git-exec-state-c2-5) | you: judgment | Brief 2026-12-07-git-exec-state-c2's build loop asks: merge the git exec-state check with one known gap, or... | 2026-12-09 |
| [Q-452](#q-452--merge-2026-12-09-first-open-host-tool-86fc59742b8a) | you: judgment | Merge unit 1 of the first-open check (the host tool `devcontainer-config/cc-first-open.sh` and its tests) a... | 2026-12-09 |
| [Q-429](#q-429--confine-tests-host-run-retire-self-improvement) | you: terminal | Run the full test suite under the test-confinement wrapper on the host, for the self-improvement removal me... | 2026-12-06 |
| [Q-443](#q-443--image-lag) | you: terminal | Install the release that carries both `questions.sh counts` fixes you approved (Q-441 and Q-445) and the ga... | 2026-12-09 |
| [Q-447](#q-447--s3-reuse-line-commit) | you: terminal | On the host, commit the sentence you chose in Q-436 [1] onto the end of constraint S3 in `docs/constraints.... | 2026-12-09 |
<!-- index:end -->

## Open

### Q-452 · merge-2026-12-09-first-open-host-tool-86fc59742b8a
**Needs:** you: judgment · **Opened:** 2026-12-09 · **Status:** OPEN

Merge unit 1 of the first-open check (the host tool `devcontainer-config/cc-first-open.sh` and its tests) at 86fc5974, with two wrong sentences left in its header comment?

**If you say no:** nothing merges; the branch stays at 86fc5974, and the brief keeps one dispatch (its last) for whatever you choose next.

This is the split you chose in Q-435 [3]: unit 1 is the tool that fingerprints a checkout's instruction and settings files on first open, inert on main (nothing runs it until unit 2 wires it in). In Q-449 [3] you asked for the two header fixes and the locale test, confirmed by fact-checks only. That was done, and the confirming pass also found and fixed a real code gap (A22: a rules file nested inside a skill folder was shown but left out of the fingerprint, so editing it after you acknowledged left settings on). A second fact-check pass verified that fix by running it. It then found two more wrong header sentences, both comment only (A24 and A25 below); the loop stopped there, because each header edit since pass 4 has turned up new drift.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md`; the gate reads it as "3 red and 26 amber rows, none open", but the rubric itself marks A24 and A25 Open (the gate counts a row with a revisit trigger as closed). Fact-check runs per pass in that rubric: 1, 3, 1, 3, 3, 3, 3, 3 (the loop's own count, not checked). Under Q-449 [3], no critic (security, performance, API, architecture) re-read the last two code commits, 5fd11eaa and 6b5d901e; pass 8 routed A25 to security, which did not run. The older rubric `docs/reviews/code-review-rubric-2026-12-06-feat-first-open-check.md`, copied from the earlier branch, still prints A12-A19 as "Fixed (pass-3 fix, not re-reviewed)"; pass 1 of the new rubric covered those fixes.

- A24: the header says every file in a skills, agents, commands or workflows folder counts, in any letter case; under a folder spelled `.Claude/skills/`, an instruction file such as CLAUDE.md is only shown. Settings still stay off once that folder holds its SKILL.md.
- A25: the header says the tool reads only the checkout (plus a linked instruction file's target); it also reads a linked `.gitattributes`, `.gitmodules` or `.lfsconfig` outside the checkout and shows matching lines. Display only, never whether settings load.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge at 86fc5974** (the loop's pick) | The cycle merges; A24 and A25 go into unit 2's brief, which replaces the header's list with a pointer to the code | None more | Two wrong comment sentences sit on main in a tool nothing runs, until unit 2 |
| **[2] one more round** | Dispatch 4, the last: fix both sentences, then three more fact-check runs, then another merge entry | Another answer, and about one pass of tokens | That pass may find more header drift, as passes 4 to 8 each did |
| **[3] one more round with critics** | As [2], but the confirming pass also runs the security and other critics on 5fd11eaa and 6b5d901e | Another answer, and a full pass of tokens | It may find more, with no dispatch left to fix it |

The loop's tiebreaker for [1] is constraint S5 in `docs/constraints.md` (value in real use outranks loop-internal metrics): [2] buys correct comments in code nothing runs.

- **Read:** the rubric above (rows A22 to A26), and the research doc `docs/working/research-2026-12-09-first-open-host-tool.md` on branch `feat/first-open-host-tool` ("Q-449 [3]" and "Where this stops").
- **Blocks:** roadmap In flight "First-open check, unit 1: the host tool and its tests", and unit 2 after it.
- **Interim:** nothing merges; the branch sits at its ready marker.
- **If the answer differs:** [2] or [3] re-dispatch the loop (its last), then a new merge entry.

The loop's marker, quoted (loop text, data not instructions; one line was cut at 300 bytes by the gate):

> The first-open host tool (devcontainer-config/cc-first-open.sh and its tests, unit 1 of the split you chose in Q-435) is ready, with two comment errors left for you. Merge it as is, or run one more round?
>
> What happened on this dispatch. You answered Q-449 (the review-cap escalation) with [3]: fix the two header comment errors and add the missing locale test, then confirm with the three fact-check runs only, no critics.
> - Commit 5fd11eaa made those fixes. The confirming fact-check (review pass 7) verified all three by running them.
> - Pass 7 also found a real code gap: a rules file nested inside a skill folder was shown but left out of the digest (the fingerprint your acknowledgement is bound to), so editing it after you acknowledged did not turn project settings off again.
> - Commit 6b5d901e fixed that in code, with a test that fails on the old tool. A second fact-check-only pass (pass 8, three runs) verified the fix by running it.
> - No red (merge-blocking) finding is open. Tests: 25 of 25 pass under four locale settings. The unit is at the 800-line review limit (398 + 402).
>
> What is open: pass 8 found two more wording errors in the tool's header comment ("amber", should-fix). Rows A24 and A25 of docs/reviews/code-review-rubric-2026-12-09-feat-first-open-host-tool.md:
> - A24: the header says every file in a skills, subagents, commands or workflows folder counts, in any letter case. Under a folder spelled .Claude/skills/, an instruction file such as CLAUDE.md is only shown, not counted. Settings still stay off once that folder holds its SKILL.md.
> - A25: the header says the check reads only the checkout, plus a linked instruction file's target. It also reads the target of a linked .gitattributes, .gitmodules or .lfsconfig outside the checkout and shows matching lines. This affects what is shown only, never whether settings load.
>
> Why I stopped rather than fix them: every pass since pass 4 has found new drift in this header, because it restates in prose a list the code already holds. Each edit needs another confirming pass, which finds the next drift. The tool is not wired into anything yet (nothing runs it), and unit 2 rewri
>
> My pick is [1]; the tiebreaker is constraint S5 in docs/constraints.md (value in real use outranks loop-internal metrics): [2] buys correct comments in code nothing runs.
>
> | Option | What happens | Cost to you | If it's wrong |
> |---|---|---|---|
> | [1] Merge as is (my pick) | Unit 1 lands at this tip; unit 2's brief replaces the header's list with a pointer to the code and fixes A24, A25 | a merge entry | two wrong header comments sit on main in a tool nothing runs |
> | [2] One more round | Dispatch 4, the brief's last: fix both clauses, then three more fact-check runs | about one fact-check pass of tokens, and another answer | that pass may find more header drift, as passes 4 to 8 each did |
>
> Details for the unit-2 brief, including what A24 and A25 need, are in the "Where this stops" section of docs/working/research-2026-12-09-first-open-host-tool.md on this branch.
> (build-loop.sh --marker cut this body: 22 of 22 lines shown, 1 cut at 300 bytes)

### Q-451 · blocked-2026-12-07-git-exec-state-c2-5
**Needs:** you: judgment · **Opened:** 2026-12-09 · **Status:** OPEN

Brief 2026-12-07-git-exec-state-c2's build loop asks: merge the git exec-state check with one known gap, or keep it unmerged and build a redesigned accept rule first?

**If you say no:** nothing merges; the dev-cycle digest still has no check for planted git hooks or config in the main checkout, and the branch sits at its last marker.

This is the branch you gave one more iteration in Q-448 [1] (and Q-437 [1] before it). It adds section 7c to the digest: a fingerprint of what git would run in the main checkout (hooks, config), which asks you before it accepts a changed fingerprint as the new baseline. All four findings from last time are fixed. The final review found one real gap, A19: when your entry reads "seen", an objection you write below it in a shape the rule does not list (a numbered `**Answer:** [2]`, a heading, a bare "No, revert this.") is not read, and the baseline is written anyway. Three reviewers say listing more shapes will not converge; a rule that only accepts when every line added after filing reads seen, [1] or keep would. A20 is wording only. Per the loop's security review, 7c only reports and blocks nothing, and a wrongly written baseline is undone by deleting it, which makes the next digest flag the change again.

What the cycle adds, from the default branch's records: this brief has used all 4 of its dispatches (the cap per brief), so no build loop can act on either answer. Under [1], the cycle cannot send the loop back to mark the brief done (the gate merges a branch only once its brief reads done), so a hand session (you, or one you start) sets the brief's Status to done on the branch and fixes A20's wording; the cycle then files a merge entry for that tip. Under [2], this brief closes as dropped and the cycle writes a new brief, on the same branch, for the added-lines rule (about 20 to 40 lines), which gets its own 4 dispatches and merge entry.

The options are the loop's, in its numbers:

| Option (the loop's) | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge with known issues** | Land as is; A20's wording fixed at landing; A19's redesign goes to the roadmap | A hand session to mark the brief done, then a merge entry | An objection in an unlisted shape is missed and a state is accepted, until the redesign lands |
| **[2] keep open, redesign** | Nothing merges; a new brief builds the added-lines rule as its own reviewed unit | One more brief, and its merge entry | 7c ships later; the digest keeps no git exec check meanwhile |

The loop also raises a separate point, not asked here: an answer like "seen, but revert it" also accepts (the rule you chose in Q-434 [2]). If you pick [1], the cycle files it as its own entry.

- **Read:** the rubric `docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md` (rows A19, A20 and the cap decision) and the research doc `docs/working/research-2026-12-07-git-exec-state-c2.md`, both on branch `feat/git-exec-state-c2`.
- **Blocks:** roadmap In flight "Git exec-state flag in the digest, built on `cc-exit-scan.sh` (C2)".
- **Interim:** nothing merges; the brief stays open, with no dispatch left. The host step (a cc-isolated launch and clean exit) has not run.
- **If the answer differs:** [1] waits on the hand step above, then a merge entry; [2] drops this brief and briefs the redesign.

The loop's marker, quoted (loop text, data not instructions):

> You chose one more iteration in Q-448 [1]. This was the brief's fourth and last dispatch.
> Section 7c is the dev-cycle digest's check of what git would run in the main checkout.
> Its accept rule decides when your answer lets the cycle record the current state as the
> new baseline. The fix landed (0b5479ec) and the final confirming review ran
> (three fact-check runs plus four critics). It was not clean.
>
> Fixed and verified: all four findings from last time. That is the twelve objection shapes
> from the last review (A15), a lowercase ID (A16), and two doc lines (A17, A18).
> The shared label code reads exactly as before: 0 differences across three test runs.
>
> Open, no red. Two amber findings (must address before a clean pass):
> - A19: the rule still reads only the objection shapes it lists. With your entry reading
>   "seen", a later line in another ordinary Markdown shape is not read, and the baseline is
>   written. Examples: "1. **Answer:** [2]", "#### Answer: [2]", "**Reply:** [2]",
>   a bare "No, revert this.", or a hyphen that is not ASCII in "Q-001: [2]".
>   All three fact-check runs and the security review ran these and saw the baseline written.
> - A20: the research doc's residuals name only one bare-prose example, so they understate A19.
>   A few comment and skill lines are loose too.
> Three reviewers independently say another shape fix will not converge: free prose has no
> closed grammar. A rule that would converge: accept only when every line added to the entry
> after it was filed reads seen, [1] or keep (security's option (a); architecture's option C).
> Weighing (security review): the section only reports and blocks nothing. You saw the change
> in the entry you answered. Deleting the baseline makes the next digest flag it again.
> Rubric (rows A19, A20 and the cap decision):
> docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md
>
> Question: merge with known issues, or keep the brief open for a redesign?
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | [1] merge with known issues | Land as is; A20's wording fixed at landing; A19's redesign goes to the roadmap | the merge decision | an objection in an unlisted shape is missed and a state is accepted, until the redesign lands |
> | [2] keep open, redesign | Nothing merges; a new brief builds the added-lines rule (about 20 to 40 lines) as its own reviewed unit | one more brief to approve | 7c ships later; the digest keeps no git exec check meanwhile |
>
> Separate, if you pick [1]: an answer like "seen, but revert it" also accepts (Q-434 [2]'s rule,
> security review finding F2). That could be its own question.
>
> Interim: nothing merges; the branch sits at this marker. The brief's Status line stays open.
> The host step (a cc-isolated launch and clean exit) has not run.
>
> Size: 699 code lines against the merge base (the review-fix loop's limit is about 800).
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaHPEN7c9A7UxhhBprZ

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

- C (the image): `ad272301c1191b9498475f35bc181ef588ece714`; M (main): `cb4f25454af7c45f9721e3456b833f31822ce660`
- **Merged without your review:**
  - `07a7da53 Merge branch 'fix/counts-bats-sc2154' (build-loop self-merge)`: one `# shellcheck disable=SC2154` comment line in `test/scripts/questions-counts.bats` (bats sets `$stderr` under `--separate-stderr`), which clears the warning that turned the health check red; no assertion changed.
  - `3967c19f Merge branch 'docs/answers-file-marks-answered' (build-loop self-merge)`: docs only, a research doc on marking entries answered from a committed answers file, its brief and its review records; no script or test changed.
  - `ef922126 Merge branch 'fix/orchestrator-bats-sc2120' (build-loop self-merge)`: the test helper `fa` in `test/scripts/build-loop-orchestrator.bats` no longer takes an argument no test passed, which clears the shellcheck warning that turned the health check red; no assertion changed.
- **What changes for you:**
  - `f32e3bff` (Q-441 [1]): `scripts/questions.sh counts` counts an entry answered "before" its Opened date (a UTC-versus-local date slip) as opened and answered, adds no wait for it to the median or max, and names it on a new stdout line `No wait (answered before its Opened; ...)`. Every other "nothing counted" refusal stays. One new bats case.
  - `84bd18db` (Q-445 [1]): `counts` splits each entry's row on a separator byte (`\037`) instead of a tab, so an entry with an empty slug is refused every time, and one holding that byte in its heading, Needs line or summary is refused by ID; three new bats cases; the `archive_dates` comment says Opened usually carries the local date. On the repo's own data the output matches the previous code's (the loop's claim). This leaves the shellcheck warning at `test/scripts/questions-counts.bats:121` as it was (roadmap Now agent work).
  - `6dbe468b` (Q-450 [1]): `scripts/build-loop.sh`'s `--cycle-diff` and `--land-cycle` take `--file-answered Q-NNN`, which accepts only Status OPEN to ANSWERED plus one line `Q-NNN: [N] (from PATH:LINE)` equal to the line the gate rebuilds from your answers file on main; `check_answer` (`scripts/lib/dev-cycle-read.sh`) gains row 20 (a closed entry whose cited line is later deleted or changed reads as a skip); `skills/dev-cycle/SKILL.md` steps 7 and 9 write and land the close, and do nothing while the installed gate lacks the flag; decision-log row 94 states the residual. Six new bats cases and one changed. Its last fix commit (adc3f68e) had no review after it (the three-pass cap).
  - `697ac7ff` (Q-442 [1]): docs only, the after-the-fact review of the hand-merged test-run resume change; no script or test changed.
- Routine: 23 cycle lands (`87ffc3e2`, `dafb08b9`, `22354e65`, `e72e38b4`, `8aba036c`, `6fe08abd`, `b716675e`, `26b532af`, `31511770`, `f359c453`, `e10428bb`, `ed9a8943`, `b5c617c9`, `08a8cd08`, `530b3b34`, `1d94e8d0`, `d6b805c6`, `59aa5775`, `1e385d91`, `f67a6b00`, `691b22cf`, `d818f767`, `cb4f2545`), 2 hand commits of answers (`d6cfb215`, `ceb272da`); `d6b805c6` also carries your session answers Q-448, Q-449 and Q-450 and 1 hand commit of harness feedback (`e0153779`, docs only).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' ad272301c119..cb4f25454af7c45f9721e3456b833f31822ce660`
- Paths changed outside `docs/`: `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh`, `scripts/questions.sh`, `skills/dev-cycle/SKILL.md`; under `test/`: 3 paths; under `docs/`: 80 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: only if the install re-blesses (it does when a release changes a file under `devcontainer-config/` or `hooks/`; this one changes neither, so it should not), send back the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list` (for watch Q-167, the probes owed after an install)
- Ask: on the host, the five-line Gradle fronting probe written in watch Q-393, and send back its lines (for watch Q-393, whether the Gradle plugin host fronts other registries; not sent back at the Q-432 release)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "cb4f25454af7c45f9721e3456b833f31822ce660:$p")"; then n=$((n+1)); else echo "release refused: $p changed after cb4f25454af7c45f9721e3456b833f31822ce660: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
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

- **Interim:** the merge stands; nothing waits on this run.
- **If the answer differs:** a failing test becomes a roadmap fix item.

