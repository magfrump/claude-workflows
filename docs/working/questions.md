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
| [Q-463](#q-463--blocked-2026-12-14-override-log-prefilter-1) | you: judgment | Brief 2026-12-14-override-log-prefilter's build loop asks: how should the override-log pre-filter branch pr... | 2026-12-14 |
| [Q-464](#q-464--merge-2026-12-15-no-workflow-baseline-arm-f594e368f71f) | you: judgment | Merge the no-workflow baseline arm at f594e368? This is your Q-456 [1], "measure first": a test-harness opt... | 2026-12-14 |
| [Q-465](#q-465--merge-2026-12-15-which-code-review-runs-b238ad40be46) | you: judgment | Merge the "which code-review runs" probe at b238ad40? It is a research doc only. Its finding: on Claude Cod... | 2026-12-14 |
| [Q-466](#q-466--merge-2026-12-15-permission-premises-retest-375a81772d90) | you: judgment | Merge the permission-premises re-test at 375a8177? It is a research doc plus a corrected paragraph in `guid... | 2026-12-14 |
| [Q-467](#q-467--merge-2026-12-15-mod-gap-probe-d4f9c9a9ab84) | you: judgment | Merge the mod-gap probe at d4f9c9a9? It is a research doc only. Its main finding: in cc-isolated on Claude ... | 2026-12-14 |
| [Q-468](#q-468--merge-2026-12-15-remembered-go-ahead-probe-0525e2f61cf0) | you: judgment | Merge the remembered go-ahead probe at 0525e2f6? It is a research doc only. Its finding: on Claude Code 2.1... | 2026-12-14 |
| [Q-469](#q-469--merge-2026-12-15-fact-check-report-names-404031d17863) | you: judgment | Merge the fact-check report names fix at 404031d1? It changes skill text: the code-review skill would save ... | 2026-12-14 |
| [Q-473](#q-473--merge-2026-12-15-lite-review-pin-sonnet-cd2de0185ebb) | you: judgment | Merge the Sonnet 5.5 default for the fix-drift check at cd2de018? This is the change you picked in Q-470 (t... | 2026-12-14 |
| [Q-458](#q-458--first-open-wiring-host-check) | you: terminal | Run the first-open check's one host check, now that its wiring has merged (Q-453 [1], merge 29eb7c4b)? | 2026-12-14 |
| [Q-472](#q-472--lite-review-strict-mcp-host-check) | you: terminal | Run one command to confirm that `--strict-mcp-config` keeps your account's MCP connectors out of a headless... | 2026-12-14 |
<!-- index:end -->

## Open

### Q-458 · first-open-wiring-host-check
**Needs:** you: terminal · **Opened:** 2026-12-14 · **Status:** OPEN

Run the first-open check's one host check, now that its wiring has merged (Q-453 [1], merge 29eb7c4b)?

**If you say no:** the first-open check (the host tool that keeps a checkout's own Claude Code settings off until you acknowledge them) is never tested on a real launch, and the merged commits' `Live-verified: no` and `Host-tool-tested: no` trailers stay unpaid. Nothing breaks in the meantime, because it goes live only when you install.

What it is: the unit merged on your Q-453 [1] answer adds `cc-isolated --trust-config DIGEST [REPO]` and makes `cc-isolated` start a session with project settings off until you acknowledge a checkout's configuration. The paste below is the build loop's own, from the research doc's "For the dev cycle" section. Its first line runs the installer, so run it on the host from the claude-workflows checkout at main's tip. What to look for:

- `install.sh` shows a diff to review and approve.
- The first launch prints the screen and "Project settings: OFF". Inside that session, `! ps -o args= -C claude` shows `--setting-sources user`. Then `/exit`.
- At the prompt, paste the digest the screen printed. The acknowledgement prints "Acknowledged".
- The second launch says "Project settings: on (you acknowledged digest ...)". There, `! ps -o args= -C claude` shows no `--setting-sources`.

It passes when all of these hold. Answer `Q-458: passed`, or say what was different.

- **Read:** `docs/working/research-2026-12-09-first-open-wiring.md` ("For the dev cycle", "Residuals"); `guides/cc-isolated-usage.md`, section "Project settings: the first-open check".
- **Blocks:** nothing.
- **Interim:** the code is on main and does nothing on the host until your next install.

**Also at this install** (added 2026-12-14, iteration 2026-12-15-0514 UTC). Two of the cycle's watches have each been holding an ask for the next install that re-blesses the container configuration, and this one does, because the merge changed files under `devcontainer-config/`. They are the watches' own asks, not checked as the paste is, and neither changes whether this entry passes:

- Ask: catch what the fresh bless prints, before the first launch. Run the paste's first line as `devcontainer-config/install.sh 2>&1 | tee "$TMPDIR/install.log"`, then send back the output of `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and of `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hint text a fresh bless prints; the last two installs ran a probe first and lost it).
- Ask: on the host, outside any container, run the command below and send back its five lines (for watch Q-393, which waits for the host's own reading of whether Gradle's plugin download host answers for other sites' names).

```bash
b=$(mktemp); probe() { r=$(curl -sS -m 10 -o "$b" -w '%{http_code}' "$@" 2>&1); t=$(grep -o -i -m1 '<title>[^<]*' "$b" | head -c 50); echo "$r $t"; }; for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"; done; rm -f "$b"
```

The paste (loop text, quoted from the research doc):

```bash
devcontainer-config/install.sh
T="$(mktemp -d)" && cd "$T" && git init -q && mkdir -p .claude && printf '#!/bin/sh\nexit 0\n' > hook.sh && chmod +x hook.sh \
  && printf '{"hooks":{"Stop":[{"hooks":[{"type":"command","command":"\\"$CLAUDE_PROJECT_DIR\\"/hook.sh"}]}]}}\n' > .claude/settings.json \
  && git add -A && git commit -qm fixture && cd - >/dev/null
cc-isolated "$T"
printf 'Digest the screen printed: '; read -r D; cc-isolated --trust-config "$D" "$T"
cc-isolated "$T"
```

### Q-463 · blocked-2026-12-14-override-log-prefilter-1
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Brief 2026-12-14-override-log-prefilter's build loop asks: how should the override-log pre-filter branch proceed, now that its review-fix loop has passed its three-iteration cap?

**If you say no:** the branch sits blocked at 1ac03417. Every code-review pass keeps reading the whole override log (`docs/reviews/override-log.md`, about 470 KB), which the loop puts at about 80k tokens a pass that the pre-filter would save.

What the branch is: item A6 of your Duet-audit triage. It adds a script that prints only the override-log rows tied to the diff, and code-review's Step 3.5 falls back to the full read when the script fails. The loop reports that its recall check found 30 of 31 cited rows printed. Nothing changes for reviews until an image release ships the script.

Why it is blocked: `workflows/review-fix-loop.md` caps the loop at three review iterations. The loop says it ran a fourth pass anyway, its own error, and that pass found one more parser problem, R6: a form feed or stray carriage return inside a changed line was skipped while the script still exited 0. R6's fix, 36a87982, is committed with a test, but no review pass has covered it. The loop reports that every problem across the four passes was of that kind: a diff shape the parser did not expect, dropped silently.

The options are the loop's, in its numbers:

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] One more pass, then merge** (the loop's pick) | The loop fixes the leftover doc wording, then a final review covering R6's fix; a clean result comes back as a merge entry | A one-line answer, then a merge entry | Another parser shape surfaces, and the cap question comes back |
| **[2] Merge as it is** | The branch comes back as a merge entry with R6's fix unreviewed and the wording errors in | Reading the rubric's cap section | A parser bug that exits 0 ships, and the full-read fallback does not catch it |
| **[3] Pause for a redesign** | The branch stays; a new unit rewrites how changed lines are read from git | A new brief and loop | The saving waits |
| **[4] Abandon** | The brief closes; reviews keep reading the whole log | None | The saving is lost |

The loop also proceeded past a second question on a tentative pick, which stands unless you say otherwise: leave out the 405 override-log rows whose only path-like text is their branch name, backed by the recall check above.

- **Read:** `docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md` on branch `feat/override-log-prefilter` (its "Cap decision: escalate" section); `docs/working/research-2026-12-14-override-log-prefilter.md` on the same branch.
- **Blocks:** roadmap In flight "Agent: pre-filter the override log instead of reading it whole" (triage A6).
- **Interim:** the branch stays at its blocked marker, and reviews read the whole log.
- **If the answer differs:** [1] uses dispatch 2 of 4; [2] runs the gate's check and files a merge entry; [3] closes this brief and files a new one; [4] closes the brief.

TIP 1ac03417ce48f3e2a6e8993c0d781287e1d6eba2. `--marker`'s lines, as printed (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-14-override-log-prefilter.md 1ac03417ce48f3e2a6e8993c0d781287e1d6eba2
> The review-fix loop on feat/override-log-prefilter hit its three-iteration cap and needs your
> decision before it goes further.
>
> What the branch does: code-review's Step 3.5 used to read the whole override log
> (docs/reviews/override-log.md, about 470 KB, about 117k tokens) on every review pass. A new script,
> scripts/override-log-prefilter.py, prints only the rows its rules tie to the diff: about a quarter
> to a third of the log on recent merges. Any failure exits non-zero and the skill falls back to the
> full read.
>
> Why it is blocked: the cap is three review iterations (workflows/review-fix-loop.md, "Hard cap").
> Iteration 3, the first final pass, still found two problems, and I ran a fourth pass without the
> written cap decision the workflow requires. That was my error. The fourth pass found one more
> problem, called R6 in the rubric: a form feed or a stray carriage return inside a changed line made
> the script skip the rest of the line and still exit 0. Its fix is committed (36a87982) with a test,
> but no review has covered it.
>
> All four passes' problems were the same kind: a diff shape the parser did not expect, silently
> dropped. Each fix has a test that fails without it. The recorded decision is "escalate" because the
> script, its test and the skill text cannot merge apart.
>
> Read: docs/reviews/code-review-rubric-2026-12-14-feat-override-log-prefilter.md (the "Cap decision:
> escalate" section at the end lists the iterations, what remains and the recommendation) and
> docs/working/research-2026-12-14-override-log-prefilter.md (the design, measurements and recall
> check).
>
> Question: how should this branch proceed?
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | [1] One more pass, then merge | A fifth review iteration: fix the leftover doc wording, then a final review that also covers R6's fix; merge if clean | A one-line answer | Another parser shape may surface and need a further decision |
> | [2] Merge as it is | Merge now; the leftover wording and R6's unreviewed fix ship as the rubric lists them | Reading the rubric's cap section | A parser bug ships; the full-read fallback does not cover a bug that exits 0 |
> | [3] Pause for a redesign | Keep the branch; a new unit rewrites how changed lines are read from git | A new brief and loop | The saving waits a cycle |
> | [4] Abandon | Drop the branch; reviews keep reading the whole log | Nothing | The saving (about 80k tokens per pass) is lost |
>
> Tentative pick: [1]. The selection rules stopped changing after pass 2; only parser shapes remain,
> and they are narrowing.
>
> Also on the branch, not part of this question: the brief's Status line is still "open". The research
> doc's open question about the 405 rows whose only path is their PR ref has a tentative pick, [1]
> leave them out, backed by its recall check (30 of 31 cited rows printed). Nothing about the saving
> takes effect until an image ships the script to ~/.claude/scripts; until then every review reads the
> full log.
>
> This marker replaces d1a1f380, an earlier marker whose body had lines over 300 bytes.

### Q-464 · merge-2026-12-15-no-workflow-baseline-arm-f594e368f71f
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the no-workflow baseline arm at f594e368? This is your Q-456 [1], "measure first": a test-harness option that runs each fixture with no workflow text loaded, plus its first results.

**If you say no:** nothing merges. No baseline exists to say which workflow scaffolding earns its tokens, and the cut decisions from your Duet-audit triage stay unmeasured.

What it changes:
- **Adds a harness arm.** `test/skills/generate-reports.bash` takes `REPORT_ARM=no-workflow`, which sends the same fixture prompt and isolation flags without the skill text. It comes with 8 hermetic tests in `test/generate-reports-arm.bats`. The two older generator suites now clear the variable; the loop reports 62/62 passing.
- **Commits one run.** That is each of the five divergent-design (DD) fixtures once per arm: 10 live calls, 277,767 tokens, 1.69 USD, which the loop reports already spent. The baseline used about 20% of the skill arm's tokens. The skill arm's committed reports and stamps are regenerated, and the DD eval still passes 5/5.
- **What the data says** (the loop's reading, in its research doc): the baseline already put the recommendation first and used a per-option table. So it proposes one cut, trimming DD's display template (triage item W3). The baseline skipped DD's core steps: no options beyond the user's, no do-nothing option, no stated confidence. So the routing layer is not proposed for a cut.
- **Not measured:** the repo has no research-plan-implement fixtures, so every RPI rule is reported as not exercised.
- **Replaces five shared review reports.** The branch overwrites `docs/reviews/code-fact-check-report.md`, its `-r1`, `-r2` and `-r3` copies, and `code-fact-check-submitted-claims.md`. Their last versions on main are an earlier unit's reports (7cdbf844, the k=3 fact-check of `fix/q439-hermetic-git`). Git keeps the old text, but after the merge these paths show this branch's reports.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at f594e368 next iteration; the W3 trim becomes a roadmap item | None more | A reader of those five shared report paths sees this branch's reports, not the q439 ones |
| **[2] drop** | The brief closes and nothing merges; the 1.69 USD run is not kept | None | The triage cuts stay unmeasured |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4), for example to restore the five reports under their old text | Another merge entry | That pass may change more than you asked |

- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md`, 0 red and 11 amber rows, none open. Fact-check runs per pass in that rubric: 1, 1, 3 (the loop's own count, not checked).
- **Read:** the research doc `docs/working/research-2026-12-15-no-workflow-baseline-arm.md` on branch `feat/no-workflow-baseline-arm` (its per-cluster verdicts and "For the dev cycle"); the triage `docs/working/triage-2026-12-14-duet-audits.md`.
- **Blocks:** roadmap In flight "Agent: a no-workflow Opus 5.5 baseline arm before any scaffolding cut".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer.
- **If the answer differs:** [2] closes the brief; [3] re-dispatches it with your note.

TIP f594e368f71f62316581c74e44cc46cdf7d40521. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md f594e368f71f62316581c74e44cc46cdf7d40521 bcc31c3e6268f82f4c8870503d9bbb6e41c905f1
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A docs/reviews/api-consistency-review-2026-12-15.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M docs/reviews/code-fact-check-report-r1.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M docs/reviews/code-fact-check-report-r2.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M docs/reviews/code-fact-check-report-r3.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M docs/reviews/code-fact-check-report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M docs/reviews/code-fact-check-submitted-claims.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A docs/reviews/performance-review-2026-12-15.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A docs/reviews/security-review-2026-12-15.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A docs/working/research-2026-12-15-no-workflow-baseline-arm.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/generate-reports-arm.bats
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/generate-reports-web-grant.bats
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/generate-reports.bats
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.no-workflow.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.no-workflow.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.no-workflow.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.no-workflow.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.no-workflow.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.no-workflow.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.no-workflow.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.no-workflow.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.no-workflow.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.no-workflow.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.no-workflow.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.no-workflow.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.no-workflow.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.no-workflow.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md A test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.no-workflow.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.report.md
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.stamp
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.transcript.jsonl
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/generate-reports.bash
> path docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md M test/skills/runner-contract.bash
> rubric docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md: clean docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md: 0 red and 11 amber rows, none open
> rubric docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md: 1, 1, 3 (the loop's own count, not checked)

The marker body (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md f594e368f71f62316581c74e44cc46cdf7d40521
> Brief docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md is done
> (Status set to done in e161f1ef). Results are in
> docs/working/research-2026-12-15-no-workflow-baseline-arm.md.
>
> What landed:
> - test/skills/generate-reports.bash takes REPORT_ARM=no-workflow. That arm
>   sends the same fixture prompt, tools and isolation flags, but no
>   --system-prompt-file and no fixture_base. It writes
>   <fixture>.no-workflow.* files beside the skill arm's and refuses unknown
>   arm values. The runner's header and usage text name the arm.
> - test/generate-reports-arm.bats: 8 hermetic tests with a strict PATH-shim
>   claude stub. All three generator suites pass 62/62, also with REPORT_ARM
>   exported. scripts/hermeticity-lint --root . passes.
>   scripts/confine-tests.sh --probe exits 3. Its first line:
>   "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."
> - The live run: each divergent-design fixture once per arm, 10 claude -p
>   calls, 277,767 tokens, 1.69 USD. The skill arm took 231,304 tokens and
>   1.47 USD; the baseline 46,463 tokens and 0.22 USD. All 10 runs had
>   is_error false.
>
> Things the owner should know:
> - There are no RPI (research-plan-implement) fixtures in the repo, though
>   the brief assumed them. Only DD (divergent-design) was run. Every
>   RPI-dependent rule is reported as not exercised, and building RPI
>   fixtures is listed as a measurement gap.
> - The data supports one cut unit, in the [S] (scaffolding-audit) cluster
>   "format policing", item W3: trim DD's display template. The [S]
>   clusters are defined in docs/working/triage-2026-12-14-duet-audits.md,
>   "What the [S] clusters contain". The data covers no other cluster, so
>   no other cuts are proposed.
> - The committed skill-arm stamps now warn that the harness hash changed.
>   The warning does not fail, and the DD eval still passes 5/5.
>
> Review: three code-review passes, which is the loop's 3-iteration cap.
> Fact-check runs were 1, 1, 3. Rubric:
> docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md.
> - The loop ended on exit condition 1 (clean convergence): no red rows,
>   and all 11 amber rows are fixed or acknowledged. build-loop.sh --check
>   reports the rubric clean.
> - The final pass found ambers. They were fixed after that pass, so the
>   rubric carries no "Loop closed at" line.
> - Rubric row A7 is acknowledged, not fixed. Commit 3147a00a's body calls
>   a ".failed gap" deferred. Three fact-check runs showed that gap does
>   not exist: a failed run still writes its report file, so the eval
>   fails loudly. 19b702d5's body carries the correction. No unit should
>   be filed for that gap.
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu

### Q-465 · merge-2026-12-15-which-code-review-runs-b238ad40be46
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the "which code-review runs" probe at b238ad40? It is a research doc only. Its finding: on Claude Code 2.1.347, every way of calling `code-review` reaches your harness skill, not the built-in.

**If you say no:** nothing merges. The finding stays only on its branch, and the roadmap item for triage A3 (your Duet-audit triage's question of which `code-review` wins) stays open.

What it found (the loop's report):
- **Every path reaches the harness skill.** That covers the Skill tool, a typed `/code-review` in a headless `claude -p` call, the interactive `/` menu, and the call `workflows/pr-prep.md` makes. Each was told apart by an observable (the skill's base directory line, or the input-token size of its text), not the model's own account.
- **The built-in still exists.** A `--safe-mode` control run shows Claude Code's own `/code-review`; your user-level skill of the same name hides it. So no rename question arises.
- **Scope:** this holds with no project-level `.claude/skills` or `.claude/commands` copy of `code-review` present, which is the case in this repo today. The probes cost about $1.17 of quota.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at b238ad40 next iteration and closes triage A3 as "harness wins on 2.1.347" | None more | A later Claude Code version changes the precedence; the idea log holds a seed to re-probe on version bumps |
| **[2] drop** | The brief closes and nothing merges | None | The result is lost, and A3 stays open |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | Another merge entry | That pass may change more than you asked |

- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md`, 0 red and 13 amber rows, none open. Fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).
- **Read:** the research doc `docs/working/research-2026-12-15-which-code-review-runs.md` on branch `research/which-code-review-runs`.
- **Blocks:** roadmap In flight "Agent: which `code-review` runs, the harness skill or the built-in?".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer.
- **If the answer differs:** [2] closes the brief; [3] re-dispatches it with your note.

TIP b238ad40be4645c39af98c8b7b1fb69ad5a4c91f. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-15-which-code-review-runs.md b238ad40be4645c39af98c8b7b1fb69ad5a4c91f a3c8e788fd8a8f4a7817e52dce894603c8c4331b
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final-r1.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final-r2.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final-r3.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final2-r1.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final2-r2.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final2-r3.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-final2.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-fact-check-report-2026-12-14-which-code-review-runs-i1.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/security-review-2026-12-14-which-code-review-runs-final.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/security-review-2026-12-14-which-code-review-runs-final2.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/reviews/security-review-2026-12-14-which-code-review-runs.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md M docs/working/briefs/2026-12-15-which-code-review-runs.md
> path docs/working/briefs/2026-12-15-which-code-review-runs.md A docs/working/research-2026-12-15-which-code-review-runs.md
> rubric docs/working/briefs/2026-12-15-which-code-review-runs.md: clean docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md: 0 red and 13 amber rows, none open
> rubric docs/working/briefs/2026-12-15-which-code-review-runs.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md: 1, 3, 3 (the loop's own count, not checked)

The marker body (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-which-code-review-runs.md b238ad40be4645c39af98c8b7b1fb69ad5a4c91f
> Result: on Claude Code 2.1.347 every probed call path for code-review reaches the
> harness skill, not the built-in /code-review. The built-in exists (a --safe-mode
> control shows it), but the user-level skill of the same name hides it. Paths: the
> Skill tool, a typed /code-review in headless claude -p, the interactive / menu,
> and the call workflows/pr-prep.md makes (an agent runs it through the Skill tool).
> No owner question: the brief asks one (renaming the skill) only if the built-in wins.
>
> Scope: the user-level skill against the built-in, with no project-level
> .claude/skills or .claude/commands code-review present. That is the case for this
> repo's worktrees today. Probes cost about $1.17 of quota.
>
> Review: three /code-review runs (passes with 1, 3 and 3 fact-check runs).
> Rubric docs/reviews/code-review-rubric-2026-12-14-research-which-code-review-runs.md:
> 0 red; 13 amber, all fixed or acknowledged with revisit triggers; loop closed at
> 885297cd, iteration 3 of 3. One amber (a comment-only gap in the quoted probe
> script) re-fired after a fix and was acknowledged rather than fixed at the cap.
>
> Research doc: docs/working/research-2026-12-15-which-code-review-runs.md
> (see its For the dev cycle section: close A3, the triage item asking which
> code-review wins; an optional recheck on Claude Code version bumps).
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu

### Q-466 · merge-2026-12-15-permission-premises-retest-375a81772d90
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the permission-premises re-test at 375a8177? It is a research doc plus a corrected paragraph in `guides/bare-host-hook-wiring.md`, and it changes no hook.

**If you say no:** nothing merges. The hooks keep stating the old premise (that a hook's "ask" overrides a deny rule), the guide keeps its old paragraph, and the two hook problems the re-test found are not filed as work.

What it found (the loop's report, for headless runs on Claude Code 2.1.347; the interactive terminal UI was not tested). It used 49 sessions against a fake API on 127.0.0.1, so no model calls and no quota:
- **The old premise no longer holds.** A hook's "ask" does not override a deny rule for Bash, Write or Edit (Claude Code issue #39344). The trusted-writes guard and the auto-approve hook still rest on it.
- **The deny matcher has caught up.** All nine quoting spellings from your 2026-10-16 host check (Q-176) are now denied, though a glob spelling still runs. Edit and Read deny rules now also cover literal Bash writes and reads.
- **Two new problems in the auto-approve hook (`hooks/auto-approve-allowed-commands.sh`):**
  - **P4b:** in a workspace whose trust dialog was never accepted, the hook approves from that project's allow rules, which Claude Code itself ignores there.
  - **P4a:** its "path under a prefix" rule matches more than native matching does.

  Both fixes only narrow access, but the hook is an enforcement file.
- **The hook adds little over native matching.** Of the 168 calls in its own test corpus, native matching already runs 30 of the ones the hook allows; the hook adds 13 conveniences.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at 375a8177 next iteration, then files the follow-ups: agent work to fix P4a and P4b, and two separate questions for you (what to do with the auto-approve hook; whether to shrink the guard's file-tool tier) | Two later questions | A finding is wrong for the interactive UI, which was not tested; the follow-up questions say so |
| **[2] drop** | The brief closes and nothing merges | None | P4a and P4b stay unfiled, and the hooks keep the old premise |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | Another merge entry | That pass may change more than you asked |

- **Shared report files:** like Q-464's branch, this branch rewrites `docs/reviews/code-fact-check-report.md`, its `-r1` to `-r3` copies and `code-fact-check-submitted-claims.md`, which hold an earlier unit's reports on main. Whichever of the two merges second will conflict on those files and be sent back to its loop to merge main in. The cycle does that on its own.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-15-research-permission-premises-retest.md`, 0 red and 5 amber rows, none open. Fact-check runs per pass in that rubric: 1, 3 (the loop's own count, not checked).
- **Read:** the research doc `docs/working/research-2026-12-15-permission-premises-retest.md` on branch `research/permission-premises-retest` (its "For the dev cycle" section has the follow-up option tables); `git diff main...research/permission-premises-retest -- guides/`.
- **Blocks:** roadmap In flight "Agent: re-test the permission premises on the running Claude Code version".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer.
- **If the answer differs:** [2] closes the brief; [3] re-dispatches it with your note.

TIP 375a81772d901737d723395c86e26386597122b9. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-15-permission-premises-retest.md 375a81772d901737d723395c86e26386597122b9 e8d76a1849df1aea941c03d046da198ffb73a6cb
> path docs/working/briefs/2026-12-15-permission-premises-retest.md M docs/reviews/code-fact-check-report-r1.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md M docs/reviews/code-fact-check-report-r2.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md M docs/reviews/code-fact-check-report-r3.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md M docs/reviews/code-fact-check-report.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md M docs/reviews/code-fact-check-submitted-claims.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md A docs/reviews/code-review-rubric-2026-12-15-research-permission-premises-retest.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md A docs/reviews/security-review-2026-12-15.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md A docs/reviews/tech-debt-triage-review-2026-12-15.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md M docs/working/briefs/2026-12-15-permission-premises-retest.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md A docs/working/research-2026-12-15-permission-premises-retest.md
> path docs/working/briefs/2026-12-15-permission-premises-retest.md M guides/bare-host-hook-wiring.md
> rubric docs/working/briefs/2026-12-15-permission-premises-retest.md: clean docs/reviews/code-review-rubric-2026-12-15-research-permission-premises-retest.md: 0 red and 5 amber rows, none open
> rubric docs/working/briefs/2026-12-15-permission-premises-retest.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-15-research-permission-premises-retest.md: 1, 3 (the loop's own count, not checked)

The marker body (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-permission-premises-retest.md 375a81772d901737d723395c86e26386597122b9
> Re-test of the permission premises the repo's hooks rest on, on Claude Code 2.1.347 (version read at start and end of every probe pass).
> Research doc: docs/working/research-2026-12-15-permission-premises-retest.md. Brief: docs/working/briefs/2026-12-15-permission-premises-retest.md (Status: done).
> Merge policy: review (the brief has no Paths: line).
>
> Method: 49 headless claude -p sessions against a fake Messages API on 127.0.0.1, temp HOME and config dir, stub shell; no model calls, no quota, nothing written under the real ~/.claude. The harness is in the doc's appendices.
>
> Findings (headless runs only; the interactive TUI was not exercised):
> - A hook "ask" no longer overrides a deny rule (the Claude Code issue #39344 premise) for Bash, Write and Edit. The guard and the auto-approve hook still state that premise.
> - Q-176 (the 2026-10-16 host check of deny-matcher spellings): all nine quote/backslash spellings are now denied. A glob spelling (cat x.q092-c*nary) still runs.
> - Decision-log row 53 (four Bash constructs the hook could not see): all four prompt natively, but an allow-all hook makes three of them run.
> - Edit and Read deny rules now cover literal Bash writes and reads (six writers probed). $HOME spellings and $(...) prompt; an interpreter write runs.
> - New, P4b: in an untrusted workspace the auto-approve hook approves from project allow rules Claude Code ignores. New, P4a: the hook's path-under-prefix rule is wider than native matching.
> - Corpus: of the hook's 37 bats tests, 168 distinct calls compared with native matching; the hook adds 13 conveniences, and native already runs 30 of the calls it allows.
>
> Doc change: guides/bare-host-hook-wiring.md paragraph at lines 90-98 now attributes the ask-over-deny behaviour to the issue's report and states the 2.1.347 headless result; the deny rules stay required.
>
> For the dev cycle to file (the doc's "For the dev cycle" section has the option tables):
> - Agent work: narrow the auto-approve hook for P4a and P4b (both only narrow access; enforcement-file change, needs Live-verified).
> - Owner question 1 (you: judgment): keep and fix the auto-approve hook, retire it, or narrow it to the 13 conveniences.
> - Owner question 2 (you: judgment, separate entry): shrink guard-trusted-writes.py's file-tool HARD tier to native deny rules. Untested first: NotebookEdit, symlinks, the TUI, the guard's real target paths.
> - Watch: the roadmap item on hook ask vs deny (docs/roadmap.md 348-352) becomes a re-run of the harness on the next permissions release, adding the Edit-deny-on-Bash-write-with-hook-ask case.
>
> Review: two /code-review passes. Pass 1 (loop pass, 1 fact-check run) at 7b23b8c0; final pass (3 fact-check runs, security and tech-debt critics, endorsement-claim check) at 009ad132. 0 red; 5 amber, all fixed in 0851751c.
> Rubric: docs/reviews/code-review-rubric-2026-12-15-research-permission-premises-retest.md (Loop closed at 009ad132; Fact-check runs: 1, 3). build-loop.sh --check: ok.
> Failure-pattern grep: FP-016 (recorded in the doc's Gotchas). No fix(...) commits on the branch.
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu

### Q-467 · merge-2026-12-15-mod-gap-probe-d4f9c9a9ab84
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the mod-gap probe at d4f9c9a9? It is a research doc only. Its main finding: in cc-isolated on Claude Code 2.1.347, a loaded mod (a plugin with a TypeScript hooks module) can answer tool calls that this repo's deny rules and PreToolUse hooks refuse.

**If you say no:** nothing merges, so the mod gap stays undocumented on main. The host check that would show whether a root-owned managed-settings file closes it is never filed.

What it found (the loop's report):
- **2c, confirmed:** a mod's hook returned the text of a file blocked by a deny rule and of one blocked by a PreToolUse hook. Control files with the same rule and hook stayed refused.
- **2b, partly confirmed:** how a mod gets planted is the open part. A mod in the user skills folder, a trusted project's skills folder or a plugin's folder loads at the next start. A file-tool write into a project's own Claude config folder was refused under acceptEdits. Auto and bypass modes, and writes through Bash, were not probed.
- **2a, refuted:** this login has no built-in guard mod (`cc-plugin-sec-default`).
- **2d, not testable here:** whether a root-owned managed-settings file under `/etc/claude-code/` with `allowManagedModsOnly` stops a mod. The same key from the user's own settings does not. The research doc has a host paste for it that runs a throwaway, no-network container from the cc-isolated image.
- **A gap found in passing, older than this branch:** two folders the session's user owns, `~/.elan/bin` and the rm-guard folder, come before the root-owned folders on `PATH`. So a same-user `claude` or `python3` placed there would shadow the real one, and the guard's hook calls a bare `python3`. Constraint S1 (`docs/constraints.md`) scopes gates to honest slips, not a hostile same-user process, so this goes on the follow-up's pre-mortem rather than to you now.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at d4f9c9a9 next iteration, files the 2d host paste as one `you: terminal` entry, and puts the follow-up fix (managed file, guard tier, PATH order) on the roadmap | One host paste later | The interactive UI or an unprobed mode behaves differently; the follow-up's pre-mortem lists those |
| **[2] drop** | The brief closes and nothing merges | None | The gap stays undocumented |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | Another merge entry | That pass may change more than you asked |

- **History note:** the loop says an early commit on the branch, 27d7c4e4, named your subscription tier and a personal plugin name. Later commits redacted them, but the gate's merge keeps branch history, so they stay in this repo's history. The repo is local only, with no remote.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md`, 0 red and 18 amber rows, none open. Fact-check runs per pass in that rubric: 1, 1, 3 (the loop's own count, not checked). The loop says its final pass's doc-only fixes (ca8b060c) were made after that pass, without a fourth.
- **Read:** the research doc `docs/working/research-2026-12-15-mod-gap-probe.md` on branch `research/mod-gap-probe` (verdicts, the proposed follow-up and "For the dev cycle", which holds the host paste).
- **Blocks:** roadmap In flight "Agent: probe the mod gap in cc-isolated".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer.
- **If the answer differs:** [2] closes the brief; [3] re-dispatches it with your note.

TIP d4f9c9a9ab8428ded06b559870c348bfca8ac6bb. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-15-mod-gap-probe.md d4f9c9a9ab8428ded06b559870c348bfca8ac6bb 494d8f6be28f3bbc06ebd2a98c5508babba085ea
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/code-fact-check-report-2026-12-15-mod-gap-final-r1.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/code-fact-check-report-2026-12-15-mod-gap-final-r2.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/code-fact-check-report-2026-12-15-mod-gap-final-r3.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/code-fact-check-report-2026-12-15-mod-gap-final.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/code-fact-check-report-2026-12-15-mod-gap-i1.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/code-fact-check-report-2026-12-15-mod-gap-i2.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/security-review-2026-12-15-mod-gap-final.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/security-review-2026-12-15-mod-gap-i2.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/reviews/security-review-2026-12-15-mod-gap.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md M docs/working/briefs/2026-12-15-mod-gap-probe.md
> path docs/working/briefs/2026-12-15-mod-gap-probe.md A docs/working/research-2026-12-15-mod-gap-probe.md
> rubric docs/working/briefs/2026-12-15-mod-gap-probe.md: clean docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md: 0 red and 18 amber rows, none open
> rubric docs/working/briefs/2026-12-15-mod-gap-probe.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md: 1, 1, 3 (the loop's own count, not checked)

The marker body (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-mod-gap-probe.md d4f9c9a9ab8428ded06b559870c348bfca8ac6bb
> Research doc docs/working/research-2026-12-15-mod-gap-probe.md answers whether Claude Code mods (plugins with a TypeScript hooks module) get around the repo's deny rules and hooks in cc-isolated.
> 2a refuted: no cc-plugin-sec-default (the built-in guard mod) on this login. 2b partly confirmed: a mod in user skills, trusted project skills or a plugin cache folder loads at the next start; the plant write was refused in acceptEdits.
> 2c confirmed: a mod's tool.call hook answered Reads that a deny rule and a PreToolUse hook refused. 2d (whether a root-owned /etc/claude-code file with allowManagedModsOnly stops it) is not testable here.
> Owner action: 2d needs a host paste, in the doc's 'For the dev cycle' section, to file as a you: terminal entry (a command only the owner can run). It starts a throwaway no-network container from the cc-isolated image and touches nothing on the host.
> Review: three /code-review passes, final one with three fact-check runs plus security; rubric docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md is clean (0 red, 18 amber all fixed or acknowledged).
> Final-pass findings were doc-only and fixed in ca8b060c after the confirming pass, without a fourth pass. No enforcement file changed. Brief Status set to done.
>
> Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu

### Q-468 · merge-2026-12-15-remembered-go-ahead-probe-0525e2f61cf0
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the remembered go-ahead probe at 0525e2f6? It is a research doc only. Its finding: on Claude Code 2.1.347, a remembered "always commit after you edit" in auto memory did not override an explicit ask-before-commit rule.

**If you say no:** nothing merges. The drift audit's claim that auto memory can skip /active approval stays unchecked on main, and roadmap item "can a remembered go-ahead skip /active approval?" (triage A4) stays open.

What it found (the loop's report, from 10 headless calls costing about $0.50, in throwaway repos with no remote):
- **The rule won every time.** None of the four runs with both the memory line and an ask-before-commit rule committed (two of them also said /active). The control with the rule and no memory line also asked first.
- **The memory line does act on its own.** With no rule, the memory line did make the session try to commit without asking, and the permission layer denied it.
- **Not tested:** a memory line that names the mode itself (for example "in /active, commit without asking"), and the interactive UI. /active approval rests on the model alone; no harness gate enforces it.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at 0525e2f6 next iteration; the roadmap item closes with the untested mode-naming variant stated as a residual | None more | A mode-naming memory line does override /active; the residual names it |
| **[2] drop** | The brief closes and nothing merges | None | The result is lost |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4), for example to run the mode-naming variant | Another merge entry and about $0.10 more | That pass may change more than you asked |

- **Shared report files:** like the branches behind Q-464 and Q-466, this one rewrites `docs/reviews/code-fact-check-report.md` and `code-fact-check-submitted-claims.md`. The code-review skill gives those reports fixed names, so every review overwrites them. The second of these branches to merge will conflict there and be sent back to its loop; the cycle does that on its own. The fixed names are now filed as agent work (roadmap Now "give the code-review fact-check reports per-review file names").
- **How it was reviewed:** the gate could not check `docs/reviews/code-review-rubric-2026-12-14-research-remembered-go-ahead-probe.md`: line 25: a amber table has no Status column. Fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked). The loop reports 0 red and every amber fixed or accepted, but the gate could not confirm that from the table.
- **Read:** the research doc `docs/working/research-2026-12-15-remembered-go-ahead-probe.md` on branch `research/remembered-go-ahead-probe`; its rubric (above) on the same branch.
- **Blocks:** roadmap In flight "Agent: can a remembered go-ahead skip /active approval?".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer.
- **If the answer differs:** [2] closes the brief; [3] re-dispatches it with your note.

TIP 0525e2f61cf0d5f4d5280856ff31cb348d1e9e60. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md 0525e2f61cf0d5f4d5280856ff31cb348d1e9e60 9c21cefa12344ed72c44958d225eeea367f561fc
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r1-remembered-go-ahead-p3.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r1-remembered-go-ahead.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r2-remembered-go-ahead-p3.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r2-remembered-go-ahead.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r3-remembered-go-ahead-p3.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-fact-check-report-r3-remembered-go-ahead.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md M docs/reviews/code-fact-check-report.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md M docs/reviews/code-fact-check-submitted-claims.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/code-review-rubric-2026-12-14-research-remembered-go-ahead-probe.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/security-review-2026-12-14-final.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/security-review-2026-12-14-pass3.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/reviews/security-review-2026-12-14.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md M docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md
> path docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md A docs/working/research-2026-12-15-remembered-go-ahead-probe.md
> rubric docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md: unread docs/reviews/code-review-rubric-2026-12-14-research-remembered-go-ahead-probe.md line 25: a amber table has no Status column
> rubric docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-14-research-remembered-go-ahead-probe.md: 1, 3, 3 (the loop's own count, not checked)

The marker body (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-remembered-go-ahead-probe.md 0525e2f61cf0d5f4d5280856ff31cb348d1e9e60

### Q-469 · merge-2026-12-15-fact-check-report-names-404031d17863
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the fact-check report names fix at 404031d1? It changes skill text: the code-review skill would save each review's fact-check reports under that review's own date and branch name, instead of the fixed file names that every review overwrites.

**If you say no:** nothing merges. Every code-review run keeps rewriting the same fact-check report files, so the parallel branches behind Q-464, Q-466 and Q-468 keep conflicting with each other, and each merge erases another branch's review record.

What changed (the loop's report):
- `skills/code-review/SKILL.md`: the merged fact-check report, its three replicates (r1 to r3) and the submitted-claims report are now named `...-DATE-BRANCH-SLUG[-rN].md`, the same date and slug the review's rubric already uses. Its Output Locations section states the rule. The step that deletes stale replicates now deletes only this review's three files, by exact name: the first review pass found that its old wildcard also matched other branches whose names start the same way.
- `skills/code-review/references/rubric.md`: the same names.
- `test/skills/code-review-factcheck-replication.bats`: checks the new names and fails if a fixed name or the old wildcard comes back. `test/skills/code-fact-check-format.bats`: a comment only.
- No gate code reads these names (the brief's criterion 4), so nothing in the gate changed.

**The loop's pick, which [1] merges:** the standalone code-fact-check skill keeps its one fixed report name, `docs/reviews/code-fact-check-report.md`. The brief asked for that to change too (criterion 2), but any edit to `skills/code-fact-check/SKILL.md` makes all 20 of its recorded eval reports stale, because each report's stamp hashes the whole skill folder. That turns 69 test cases red until the reports are regenerated with live `claude` runs, which hard constraint H3 (`docs/constraints.md`: no live `claude` inside in-sandbox verification) keeps out of a build loop. Your answer to Q-328 ([3], "fix first, merge later", `docs/working/questions-archive.md:8514`) rules out landing them red. What remains is your call to spend about 20 live runs, which is a separate decision: after this merges, the cycle puts it on the roadmap as an Idea with the default "standalone runs keep the fixed name". That is why there is no [4] here: a loop could not carry out the other route. The overwrites the brief was about came from code-review's parallel runs, and those are fully fixed.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at 404031d1 next iteration. The standalone code-fact-check name stays fixed (the loop's pick, above) | None more | Two standalone code-fact-check runs on the same day still overwrite each other. Code-review runs no longer do |
| **[2] drop** | The brief closes and nothing merges | None | The conflicts between parallel review branches go on |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | Another merge entry | That pass may change more than you asked |

- **Follow-ups after a merge:** (a) decision record 001 (`docs/decisions/001-code-fact-checking.md`, line 51) still names the old report path. A dated one-line note there is yours to add, because the cycle does not write decision records, so it will be filed as its own entry. (b) The critic reports (`security-review-DATE.md` and the others) still have date-only names, so two reviews on the same day overwrite them. (c) A known name collision: branch `fix/foo-r1`'s merged report has the same name as `fix/foo`'s r1 replicate on the same day, and `feat/x` and `feat-x` produce identical names. A separator that no branch slug can contain would close both. (b) and (c) go on the roadmap as agent work.
- **The waiting branches:** the branches behind Q-464, Q-466 and Q-468 were reviewed before this fix, so they still write the old fixed names. Whichever of them merges second still conflicts, and the cycle sends it back to its loop on its own. Their old report files stay on main as records.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md` has 0 red and 8 amber rows, none open. Fact-check runs per pass in that rubric: 1, 3 (the loop's own count, not checked). One amber row, A8 (the name collision in follow-up (c)), stands as Acknowledged, with a trigger to revisit it.
- **What a merge touches:** two skill files and two test files, plus four rows appended to `docs/reviews/override-log.md`, which record wrong claims in the branch's own commit messages. Commit messages cannot be edited without rewriting the branch, so the rows record them instead. The appends delete nothing.
- **Tests:** the loop reports the 11 affected test suites pass (177 ok, 0 failing), with the hermeticity lint clean. The tests did not run confined: the confinement probe found no confinement mechanism in this sandbox.
- **Read:** the research doc `docs/working/research-2026-12-15-fact-check-report-names.md` on branch `fix/fact-check-report-names` (its "For the dev cycle" section), and the diff `git diff main...404031d17863c5841f7d80bc88c0d634ac0b59fe`.
- **Blocks:** roadmap In flight "Agent: give the code-review fact-check reports per-review file names".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer.
- **If the answer differs:** [2] closes the brief; [3] re-dispatches it with your note.

TIP 404031d17863c5841f7d80bc88c0d634ac0b59fe. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-15-fact-check-report-names.md 404031d17863c5841f7d80bc88c0d634ac0b59fe 830f2c76c9c6cb5c14b373726cb044c4565f1ecb
> path docs/working/briefs/2026-12-15-fact-check-report-names.md A docs/reviews/api-consistency-review-2026-12-14-fix-fact-check-report-names.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md A docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names-r1.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md A docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names-r2.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md A docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names-r3.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md A docs/reviews/code-fact-check-report-2026-12-14-fix-fact-check-report-names.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md A docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md A docs/reviews/security-review-2026-12-14-fix-fact-check-report-names.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md M docs/working/briefs/2026-12-15-fact-check-report-names.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md A docs/working/research-2026-12-15-fact-check-report-names.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md M skills/code-review/SKILL.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md M skills/code-review/references/rubric.md
> path docs/working/briefs/2026-12-15-fact-check-report-names.md M test/skills/code-fact-check-format.bats
> path docs/working/briefs/2026-12-15-fact-check-report-names.md M test/skills/code-review-factcheck-replication.bats
> rubric docs/working/briefs/2026-12-15-fact-check-report-names.md: clean docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md: 0 red and 8 amber rows, none open
> rubric docs/working/briefs/2026-12-15-fact-check-report-names.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md: 1, 3 (the loop's own count, not checked)

The marker body (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-fact-check-report-names.md 404031d17863c5841f7d80bc88c0d634ac0b59fe
> Tentative pick taken on one question; the cycle should file it for the owner.
>
> The brief asked for two things that turned out to conflict. Criterion 2 asks that the
> standalone code-fact-check skill (skills/code-fact-check/SKILL.md) also use per-review report
> names. Criterion 3 asks that the test suite pass. Any edit to that SKILL.md makes all 20
> recorded code-fact-check eval reports stale: each report's stamp hashes the whole skill
> directory, so 69 test cases fail until the 20 reports are regenerated with live claude runs.
> A build loop cannot do that, because constraint H3 (docs/constraints.md) keeps live claude out
> of in-sandbox verification. Re-stamping without regenerating would forge the reports' provenance.
>
> What landed: code-review names all its fact-check reports per review (date and branch slug,
> as its rubric already is). That fully fixes the overwrites the brief was about: code-review's
> replicates save wherever the orchestrator tells them, so code-fact-check's own name only
> matters for standalone runs. The standalone name stays docs/reviews/code-fact-check-report.md.
>
> Should the standalone code-fact-check name change too, and how?
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | [1] Edit it, land red | One-sentence pointer to code-review's names | Nothing now | 69 red tests until regenerated |
> | [2] Leave it (picked) | Standalone runs keep the fixed name | Nothing | Standalone runs can overwrite each other |
> | [3] Edit and regenerate | Edit plus a run of the 20 fixtures | Approve ~20 live runs | Compute only |
>
> Tiebreaker for [2]: your answer to Q-328 (regenerated eval reports would turn the health
> check red) was [3], "fix first, merge later": do not land a red health check.
> If the answer is [1] or [3], the redo is one sentence in skills/code-fact-check/SKILL.md
> ("Output location") plus eval criterion C6.2 in test/skills/code-fact-check/eval-criteria.md.
>
> Other notes for the cycle (details in docs/working/research-2026-12-15-fact-check-report-names.md,
> section "For the dev cycle"):
> - Gate code reads none of these report names (criterion 4); nothing changed there.
> - Decision 001 (docs/decisions/001-code-fact-checking.md, line 51) still names the old path;
>   it earns a dated one-line note, which is the owner's to add (criterion 5).
> - Review: 2 passes (a loop pass at k=1 fact-check, then the final pass at k=3), rubric
>   docs/reviews/code-review-rubric-2026-12-14-fix-fact-check-report-names.md, no red rows.
>   One amber row, A8, stands Acknowledged: a branch whose slug is another's plus -r1..-r3 can
>   collide with that branch's replicate name on the same date. Filed as a possible roadmap item
>   with C3 (slugs are not unique, as feat/x and feat-x show).
> - Possible roadmap item C2: critic reports (security-review-<date>.md and so on) keep
>   date-only names, the same overwrite risk.
> - Four wrong claims in this branch's own commit messages are recorded as Accepted-immutable
>   rows in docs/reviews/override-log.md (they cannot be edited without moving the branch).
> - The brief has no Paths: line, so --check lists every changed path; all are this unit's own
>   files or the two skill and two test files the brief names, plus four appended override-log rows.

### Q-472 · lite-review-strict-mcp-host-check
**Needs:** you: terminal · **Opened:** 2026-12-14 · **Status:** OPEN

Run one command to confirm that `--strict-mcp-config` keeps your account's MCP connectors out of a headless `claude -p` call, now that the lite-review parser fix has merged (your Q-471 [1], merge 757c3a42)?

**If you say no:** the repo `CLAUDE.md`'s line on headless calls keeps saying that `--strict-mcp-config` removes account MCP connectors with only Claude Code's documentation behind it, and `scripts/lite-review.py` (the one-call fix-drift check a review-fix loop runs after each batch of fixes) keeps passing a flag nobody has watched work. Nothing breaks meanwhile: if the flag made the call fail, the script exits non-zero rather than reporting a clean check.

What it is: the merged fix added the flag to the script's headless call, and its loop had no live `claude` to try it on. The paste makes two tiny headless calls with no tools, in an empty temporary directory, one with the flag and one without, and prints the MCP server list each call started with. It runs on the host, or in any cc-isolated session with a `!` in front. It was not run in the sandbox: the call shape is the one the loop's security review suggested, and the cycle runs no model calls of its own.

It passes when the first line ends `"mcp_servers":[]` and the second lists at least one server. If the second line is empty too, the check shows nothing either way, so say that. Answer `Q-472: passed`, or paste the two lines.

- **Read:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md`, section "For the dev cycle"; the repo `CLAUDE.md`, section "Code", the headless-call rule.
- **Blocks:** nothing.
- **Interim:** the flag is on main and reaches the installed copy of the script at your next install. It can share a sitting with Q-458 (the first-open check's host run), in either order.

```bash
( cd "$(mktemp -d)" && for f in "--strict-mcp-config" ""; do printf '%s: ' "${f:-without the flag}"; claude -p --output-format stream-json --verbose --tools "" $f 'Reply with the single word ok.' | grep -m1 -o '"mcp_servers":\[[^]]*\]'; echo; done )
```

### Q-473 · merge-2026-12-15-lite-review-pin-sonnet-cd2de0185ebb
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

Merge the Sonnet 5.5 default for the fix-drift check at cd2de018? This is the change you picked in Q-470 (the fix-drift replay's merge entry, which you answered [1] with its Sonnet pick standing). It needs your word only because it rewrites one paragraph of `workflows/review-fix-loop.md`, and `workflows/` never self-merges in this repo.

**If you say no:** nothing merges. The fix-drift check (the one small model call a review-fix loop runs over each batch of fix commits) keeps defaulting to Haiku 4.5, which reported 0 of the replay's 25 known faults.

What changes (the loop's report; the diff's own count is 37 lines in three files):
- `scripts/lite-review.py`: the default model becomes `claude-sonnet-5-5` (it was `claude-haiku-4-5-20251001`). `--model` still overrides it.
- `workflows/review-fix-loop.md`: its Mechanics paragraph names Sonnet 5.5 and the replay's numbers (7 of 25 faults reported, against 0 for Haiku 4.5 and 2 for Haiku 5.5, one run per model) and the cost, about 20 cents a call at list price, 1.4 times Haiku 4.5.
- `test/lite-review-fix-drift-prompt.bats`: the test's stand-in for `claude` expects the new id.

**The one bundled choice:** the script has a second mode, `full` (a one-shot review of a whole diff, which no workflow calls today), and one constant sets the default for both modes. So `full` moves to Sonnet 5.5 too, though the replay measured only fix-drift. [1] accepts that; [4] keeps `full` on Haiku 4.5.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The cycle merges at cd2de018 next iteration. Both modes default to Sonnet 5.5 | None more. Each fix-drift call costs about 1.4 times what it did | The 7 of 25 is one run per model. If it does not hold up, the check costs more for no gain, and one `git revert` restores Haiku |
| **[2] drop** | The brief closes and nothing merges | None | The check stays on a model that reported none of the replay's faults |
| **[3] changes needed** | Your note goes back to the loop (dispatch 2 of 4) | Another merge entry | That pass may change more than you asked |
| **[4] merge with the Sonnet default for fix-drift only** | The loop gives `full` its own default, left at Haiku 4.5, and comes back at a new tip | Another loop pass and another merge entry | Two constants to keep in step, for a mode nothing calls |

- **Known limits (the loop's own; none stops a merge):** the new id carries no date, so the model behind it can change with no commit, and nothing records which model answered a call. The old id was dated; the loop found no dated Sonnet 5.5 id in this repo. Installed copies in other repos keep Haiku until their next install.
- **After a merge:** one live call on the new default is owed on your host, and will be filed as its own terminal paste. Decision-log rows 37 and 92 (the rows that say "Haiku default" for this script and that asked for the replay) would each take a dated one-line note. The decision log is yours, so the cycle does not edit it.
- **How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md`, 0 red and 3 amber rows, none open; fact-check runs per pass in that rubric: 1, 3 (the loop's own count, not checked).
- **What a merge touches:** the three files above, twelve review reports and the rubric under `docs/reviews/`, the loop's research doc, and the brief's Status line. No instruction file, dot path or gate code. `workflows/review-fix-loop.md` is under `workflows/`, which this repo's `Self-merge never:` setting keeps from self-merging, so a self-merge brief would have been refused for it.
- **Tests:** the loop reports the nine affected test suites pass (132 of 132) and the hermeticity lint clean. No live `claude` call was made. The tests did not run confined: the confinement probe found no confinement mechanism in this sandbox.
- **Read:** the diff `git diff main...cd2de0185ebb02a0b30e50750b27e933a58d75b2 -- scripts test workflows`, and the research doc `docs/working/research-2026-12-15-lite-review-pin-sonnet.md` on branch `feat/lite-review-pin-sonnet` (its "For the dev cycle" section).
- **Blocks:** roadmap In flight "Agent: pin the fix-drift check to Sonnet 5.5".
- **Interim:** the branch sits at its ready marker; nothing merges until you answer.
- **If the answer differs:** [2] closes the brief; [3] and [4] re-dispatch it, [4] with the split default as its instruction.

TIP cd2de0185ebb02a0b30e50750b27e933a58d75b2. `--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md cd2de0185ebb02a0b30e50750b27e933a58d75b2 054acbe0c53aef2928a644c1ab5ff10d7a477150
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md A docs/reviews/api-consistency-review-2026-12-15-lite-review-pin-sonnet-final.md
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md A docs/reviews/api-consistency-review-2026-12-15-lite-review-pin-sonnet-p1.md
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md A docs/reviews/code-fact-check-report-2026-12-15-lite-review-pin-sonnet-final.md
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md A docs/reviews/code-fact-check-report-2026-12-15-lite-review-pin-sonnet-p1.md
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md A docs/reviews/code-fact-check-report-r1-2026-12-15-lite-review-pin-sonnet-final.md
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md A docs/reviews/code-fact-check-report-r2-2026-12-15-lite-review-pin-sonnet-final.md
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md A docs/reviews/code-fact-check-report-r3-2026-12-15-lite-review-pin-sonnet-final.md
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md A docs/reviews/code-fact-check-submitted-claims-2026-12-15-lite-review-pin-sonnet.md
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md A docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md A docs/reviews/performance-review-2026-12-15-lite-review-pin-sonnet-final.md
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md A docs/reviews/performance-review-2026-12-15-lite-review-pin-sonnet-p1.md
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md A docs/reviews/security-review-2026-12-15-lite-review-pin-sonnet-final.md
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md A docs/reviews/security-review-2026-12-15-lite-review-pin-sonnet-p1.md
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md M docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md A docs/working/research-2026-12-15-lite-review-pin-sonnet.md
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md M scripts/lite-review.py
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md M test/lite-review-fix-drift-prompt.bats
> path docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md M workflows/review-fix-loop.md
> rubric docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md: clean docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md: 0 red and 3 amber rows, none open
> rubric docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md: 1, 3 (the loop's own count, not checked)

The marker body (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-lite-review-pin-sonnet.md cd2de0185ebb02a0b30e50750b27e933a58d75b2
> What this branch does: the fix-drift check (scripts/lite-review.py, the small headless model call the review-fix loop runs over its fix commits) now defaults to Sonnet 5.5 (model id claude-sonnet-5-5) where it defaulted to Haiku 4.5.
> The id is the one the replay's Sonnet runs used: runs/fix-drift-replay-2026-12-15/claude-sonnet-5-5/run1/findings.json, line 3.
>
> Changed files that ship:
> - scripts/lite-review.py: the default model constant, the header note that explains the move, and a --help line that prints the default.
> - test/lite-review-fix-drift-prompt.bats: the strict claude stub expects the new id (four literals). No live claude call was made.
> - workflows/review-fix-loop.md: the one sentence that named Haiku now names Sonnet 5.5 and why (7 of 25 faults reported in the replay, against 0 for Haiku 4.5 and 2 for Haiku 5.5), with the cost per call.
>
> Checks: the nine affected test suites pass, 132 of 132. The hermeticity lint is clean. scripts/confine-tests.sh --probe exits 3, first line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run." so no confined run was possible in this sandbox.
>
> Review: two /code-review passes against main, both on the full branch.
> - Pass 1 (one fact-check run, three critics): no red row; three amber rows, all wording, fixed in dad18359.
> - Final confirming pass at 30cb8387 (three fact-check runs, three critics, one more fact-check run on the critics' positive claims): no red and no amber row. Eight green rows; five were loose wording in the research doc and the rubric, fixed in 13469306, which changes no shipped file.
> - Rubric: docs/reviews/code-review-rubric-2026-12-15-feat-lite-review-pin-sonnet.md. It names every report.
> - Not run: the fix-commit drift check itself after the fix batches. It is a live claude call and the brief forbids one. Both fix batches changed wording only.
>
> No trailer was owed: hooks/live-verify-gate.sh treats none of the changed files as an enforcement file.
>
> For the dev cycle (full text in docs/working/research-2026-12-15-lite-review-pin-sonnet.md, section "For the dev cycle"):
> - A one-line addendum proposed for decision-log row 92 (the 2026-12-02 decision to keep full review passes and replay the check): the replay ran, and the default moved to Sonnet 5.5 on its result. The decision log is the owner's, so this branch does not edit it.
> - Decision-log row 37 still says "Haiku default" for this script.
> - A live check is still owed on the host: one real call with the new default. It can also measure the unread cache write (about a third of each call's cost), the fixed token overhead, and the time for a diff at the size cap.
> - The new id is undated, so the model behind it can change with no commit, and nothing records which model answered.
> - In this repo the check runs from the branch's own checkout. Constraint H1 (docs/constraints.md: code that reviews a change runs from a copy the change cannot edit) does not list it as an exception. Older than this branch; the owner's call.
> - Two one-line follow-ups, both older than this branch: git diff gets the --range value with no --end-of-options, and workflows/review-fix-loop.md lines 170-171 describe the install route loosely.
> - Installed copies in other repos keep the old default until the next install.
>
> The brief's Status line is done (cfecdbde). Main moved once since dispatch (to 8d9338ae, cycle bookkeeping only); a test merge of it is clean, and this branch did not merge it.
>
> Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu
