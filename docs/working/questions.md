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
| [Q-455](#q-455--cc-version-pin) | you: judgment | Should the cc-isolated image keep installing the newest Claude Code release, or pin to npm's `stable` tag o... | 2026-12-14 |
| [Q-456](#q-456--scaffolding-cuts-evidence) | you: judgment | Should the instruction cuts that two Duet audits propose be made on judgment now, or only after a baseline ... | 2026-12-14 |
<!-- index:end -->

## Open

### Q-456 · scaffolding-cuts-evidence
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Should the instruction cuts that two Duet audits propose be made on judgment now, or only after a baseline measurement shows the current model does as well without the instructions?

**If you say no:** nothing in the instructions changes. Every session keeps loading the current global CLAUDE.md (about 10k tokens) and the nudges written for older models, and the cuts wait.

- **Why it's yours:** most of the cuts edit your instruction files (the global CLAUDE.md decision tree, routing tables and session-hygiene rules) or change how every skill behaves. A measurement would also spend compute, and your note on the A8 token measurement (the post-restructure token count) says no big compute until code and prompts settle.
- **Read:** `docs/working/triage-2026-12-14-duet-audits.md`, the table at "What the [S] clusters contain" (seven clusters, about 45 items) · the scaffolding audit's own caveat: "no eval runs a no-workflow Opus 5.5 baseline, so most 'loosen' verdicts below are judgments, not results" (`docs/working/feedback/claude-workflows audit scaffolding for weaker models.md`, Summary).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Measure first** | Add a no-workflow Opus 5.5 arm to the existing divergent-design and RPI fixtures, then cut only what the arm shows the model does unaided | Compute for one fixture run; one later entry with the results | Cuts arrive weeks later; the nudges keep over-triggering until then |
| **[2] Cut the non-owner clusters now, measure before touching your files** | Loops cut the ritual-output, format-policing and one-owner-per-rule clusters in skills and workflows; the global CLAUDE.md and routing layer wait for [1]'s arm | One merge entry per cut unit | A skill regresses on a rule that was still earning its place; caught by the review loop or a later run, reverted by commit |
| **[3] Cut on judgment, all clusters** | Loops propose global CLAUDE.md edits too, each as its own merge entry for you | Reading several instruction-file diffs | Same as [2], plus a routing regression in every session until reverted |

- **Blocks:** the scaffolding-cuts half of the triage doc. The security and functional items (roadmap Agent items A1–A7 in the triage doc) do not wait on this.
- **Interim:** nothing is cut. The triage doc keeps the cluster list.
- **If the answer differs:** nothing to redo.

### Q-455 · cc-version-pin
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Should the cc-isolated image keep installing the newest Claude Code release, or pin to npm's `stable` tag or an exact version?

**If you say no:** the image keeps `CLAUDE_CODE_VERSION=latest` (`devcontainer-config/Dockerfile:19`, `devcontainer.json:29`) and auto-updates inside the container. The version running stays unknown from outside, so each finding the Duet drift-check routine posts stays "may or may not apply yet".

- **Why it's yours:** it decides how fast upstream security fixes reach your host container, against how fast upstream changes can break it. Only you rebuild the image.
- **Read:** `docs/working/feedback/claude-workflows upstream-drift audit.md`, Summary paragraph 3 and "Not run as a separate item" · triage `docs/working/triage-2026-12-14-duet-audits.md`. On 2026-12-14, per the audit (not verified here: no egress), `stable` was 2.1.332 and `latest` 2.1.346. Four of the audit's twelve findings are security fixes that shipped after 2.1.332.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Pin `stable`, keep auto-update off** | Dockerfile installs `@stable`; the version moves only on rebuild | Nothing beyond rebuilds you already do | You run up to ~2 weeks behind on security fixes (2.1.323–2.1.346 above) |
| **[2] Pin an exact version, bumped by a reviewed commit** | The version is in the repo; the drift check can say "applies now" exactly | One bump commit to approve every few weeks, plus a rebuild | Bumps lag when you are busy; same security lag as [1] but under your control |
| **[3] Keep `latest`** | No change | None | Upstream regressions land unreviewed; findings stay unanswerable |

- **Blocks:** roadmap Agent item A2 in the triage doc (re-testing the permission premises) needs to know the version. Interim: the loop reads `claude --version` inside the container and records it.
- **Interim:** `latest` stays.
- **If the answer differs:** nothing to redo; the change is one Dockerfile line and a rebuild.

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

