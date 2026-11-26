# Research: a full review-fix loop for the Android egress profile change and one guide line

- **Goal**: Give two small units that merged on one-reviewer passes (65c65bc5, the Android egress profile's probe-result comment and its guide bullet; f96bdadd, one paragraph of `guides/validation-gates.md`) the review-fix loop they skipped, with every pass a `/code-review` run and every red and amber row fixed or routed.
- **Problem framing**: The two units' text is on main after one hand-briefed reviewer each, with no rubric, so nobody knows whether a skill pass would have found more. Considered and discarded: "the profile may allow a host it should not", which would be a firewall audit; the units changed no host line, so the question here is what their comments and guide lines claim, and whether those claims hold.
- **Project state**: this branch delivers the loop's rubric, its record and any fixes · loop 4 of five in the roadmap item "Agent: full review-fix loops for the changes that merged on one-reviewer passes" · not blocked (cite: docs/working/briefs/2026-11-26-egress-android-review-fix-loop.md)
- **Task status**: in-progress (research and plan written; pass 1 next)

Brief: `docs/working/briefs/2026-11-26-egress-android-review-fix-loop.md` at fdf0f7a4. Branch: `fix/egress-android-review-fix-loop`. Policy: review.

## What exists

The two units, as merge diffs outside `docs/` [observed, `git diff SHA^1 SHA -- . ':!docs'`]:

| Unit | Merge | Changed | What it says |
|---|---|---|---|
| `fix/egress-android-probe-results` | 65c65bc5 | `devcontainer-config/egress/android.txt` +8 −3 (comment lines 56 to 63 as they stand); `guides/cc-isolated-usage.md` +9 −7 (lines 1028 to 1036) | The "Fronting: NOT YET PROBED" comment above `plugins-artifacts.gradle.org` now records two results: a host test of 2026-11-07 (four foreign `Host` headers, all 403) and herald's check of 2026-11-20. The guide's "Not yet probed" bullet says the same. No host line changed. |
| `docs/validation-gates-literal-pathspecs` | f96bdadd | `guides/validation-gates.md` +1 −1 (one paragraph, line 33) | Gate 1a's "Who commits" paragraph gains two sentences on `GIT_LITERAL_PATHSPECS=0` on the commit helper's one `git add`. |

Since the merges [observed, `git diff SHA HEAD -- FILE`]: `android.txt` is unchanged. `guides/cc-isolated-usage.md` changed in other sections only (the pasted-examples units), not in lines 1005 to 1040. `guides/validation-gates.md`'s paragraph gained one more sentence (c28aa4b3, the `env -u` variables), placed before the unit's two sentences; that sentence had its own review loop (`docs/reviews/code-review-rubric-2026-11-25-guides-pasted-examples.md`), so here it is context.

How the profile is read [observed]:

- `devcontainer-config/init-firewall.sh:55-76`, `compose_domains`: `base` plus the profiles named in `/etc/cc-egress-profile`; each must be a readable `$EGRESS_DIR/NAME.txt`, else exit with "unknown egress profile"; then `grep -hvE '^[[:space:]]*(#|$)' FILES | sort -u`. So a `#` line or a blank line is dropped and every other line is an allowlist entry, `domain[:port[,port...]]`, validated later by `parse_entry`. A comment line cannot allow a host; a line that loses its `#` becomes one.
- `--print-domains` prints that composition; `test/cc-isolated-functions.bats:645-698` runs it against the real files under `devcontainer-config/egress/` (`CC_EGRESS_DIR="$CONFIG_SRC/egress"`). The case "an android project gets Google Maven, Maven Central, and Gradle on top of base" asserts `dl.google.com`, `repo.maven.apache.org` and `services.gradle.org`; it does not name `plugins.gradle.org` or `plugins-artifacts.gradle.org`.
- `devcontainer-config/cc-isolated.sh:157` lists `egress/*.txt` among the enforcement files it hashes for the bless; any byte change, a comment included, changes the hash, and the next release's install re-blesses.
- `hooks/live-verify-gate.sh:83`: `egress/` is in the `enforcement` pattern. A comment-only edit passes without a trailer (`test/hooks/live-verify-gate.bats`, "a comment-only edit to an egress list passes without a trailer"); a changed non-comment line needs `Live-verified:`.

The sources the unit's comment cites [observed that they exist; whether the comment matches them is the review's job]: `docs/working/questions-archive.md` Q-255 (line 8755), `docs/working/history-terminal-entries-2026-11-18.md` (Q-255 before its rewrite), `docs/human-author/answers-11-20-26.txt` (the owner's pasted output), decision 039 (`docs/decisions/039-pin-resolver-to-phase-a.md`), decision-log row 76.

## Invariants

- No host line of `android.txt` changes unless a pass marks one red and a probe result supports the change (brief, out of scope: "Adding hosts no probe result supports"). Guard: `git diff fdf0f7a4..HEAD -- devcontainer-config/egress/android.txt | rg '^[+-][^#+-]'` prints nothing, and the `--print-domains` cases pass.
- The comment grammar `compose_domains` depends on: every prose line in the profile starts with `#` [observed, `init-firewall.sh:76`]. A wrapped comment line that loses its `#` would be read as a domain and fail `parse_entry` at container start.
- `guides/validation-gates.md` describes `scripts/lib/si-commit.sh` as it is; the lib is not this loop's to change.
- Other loops running now own `guides/cross-project-board.md`, `guides/harness-feedback.md` and `guides/devcontainer-setup.md`; the cycle and the owner own the roadmap, the questions files, `docs/working/watching.md`, `docs/working/idea-log.md` and `docs/decisions/`.

## Prior art

- Loop 1 of the five, the board's (`fix/board-review-fix-loop`, its research doc and `docs/reviews/code-review-rubric-2026-11-26-fix-board-review-fix-loop.md`): the rubric's shape for code already on main (scope line, `Fact-check runs:` line, one paragraph per iteration, agents' reports returned as messages so the rubric is the saved record), and its measured cost of about 120k to 270k tokens an agent whatever the scope's size.
- `docs/reviews/code-review-rubric-2026-11-25-guides-pasted-examples.md`: a docs-only loop of three passes (one, three and one fact-check runs, two critics, performance skipped as copy-only): about 1.7M tokens.
- The unit's own record: `docs/working/research-2026-11-24-egress-android-probe-results.md` and `docs/working/research-2026-11-23-validation-gates-literal-pathspecs.md`.

## Gotchas

Failure-pattern grep: FP-081, FP-139, FP-140, FP-142 (see Prior failures section)

- Command: `grep -inE 'egress|android|fronting|stale-comment|comment-claims|guide-says|doc-drift|pathspec' docs/failure-patterns.md`.
- Subagents' shells start in another checkout (`/workspace`, which other sessions switch); every agent brief gives this worktree's absolute path and tells the agent to `cd` there in each command.
- `docs/reviews/override-log.md` is 387 KB. It was scanned by pattern for this scope (the three files, `fronting`, `plugins-artifacts`, `si-commit`, `LITERAL_PATHSPEC`, `Q-255`, `herald`, the guide's lines 950 to 1099), not read end to end: no row matched.
- The sandbox has no egress: no agent can test whether a host answers or fronts. A claim about what a host does is checked against the owner's recorded output, never re-run (brief AC6).
- The rubric keeps one file for the loop, named for 2026-11-26, even if a pass runs after midnight UTC (brief AC4: "one rubric file for this loop").

### Prior failures

- FP-081 (UDP egress not blocked by a socket patch), FP-139 (`base` carried telemetry hosts nobody opted into), FP-140 (allowlist not port-scoped), FP-142 (the share dir was node-writable, so the agent could replace an egress profile). All four are boundary bugs in the firewall or its files, none about a comment or guide line stating a result. What they imply here: a fix that touched a host line would be in the class these record (boundary too wide), which is why the plan refuses one without a probe result and a pre-mortem.

## Token estimate (brief AC7)

Stated before the first pass. Agent cost here is close to fixed per agent, not per changed line: the board's loop measured 118k to 266k an agent on 600 to 1,500-line scopes, and the docs-only loop of 2026-11-25 135k to 220k on about 200 lines. So a 50-line unit saves by needing fewer agents, not cheaper ones.

| Pass | Agents | Estimate |
|---|---|---|
| 1, `--loop-pass` over the two merge diffs | 1 fact-check, security (forced: the scope reads an enforcement file), api-consistency; performance skipped if the gate allows (copy-only) | 0.40M to 0.50M |
| 2, `--loop-pass` over pass 1's fixes (only if pass 1 is not clean) | 1 fact-check, security if the fixes touch `android.txt`, api-consistency only on evidence | 0.25M to 0.45M |
| Final confirming pass, no `--loop-pass`: the units' code as it stands with the fixes | 3 fact-check, security, api-consistency, one run on the critics' routed claims | 0.85M to 1.0M |

Expected: about 1.7M for three passes (1.5M to 1.95M), about 1.4M if pass 1 is clean and the final pass follows it directly. That is under the 2.2M the cycle estimates for a 390-line unit, by about a quarter, not by the unit's size ratio: the saving is the three or four critics a docs-and-comments scope does not select (performance, architecture, tech-debt, ui), while the three fact-check runs of the final pass cost what they cost anywhere. Not counted: this session's own reading and writing. Checkpoint rule: past 2.4M of agent tokens the loop stops dispatching and routes what is left.

## Design choices

No choice here has three or more viable options; one-line notes:

- **Pass order when pass 1 is not clean** (two options): (a) loop pass, fix, loop pass over the fixes, then the final confirming pass; (b) loop pass, fix, the final confirming pass, then a loop pass over its fixes (the board's order). Chosen: (a). It is the order `skills/code-review/SKILL.md` Step 1 states ("every earlier pass in the loop, including the first of 2-clean's two clean passes, takes the delta range"), and the only one that can end on two clean passes inside the cap of three, which the brief names as the normal end. (b) paid off on the board because its final pass read 1,500 lines at three runs; here pass 1 already reads all 50.
- **Pass 1's cut**: one pass over both units, not one per unit: together they are about 50 lines, far under the skill's 1,000-line split rule.
- **Critics**: the skill's gate decides after Stage 1. Security runs on every pass that reads the profile (brief AC3 and the skill's enforcement-file rule). Expected skips: performance (copy-only).
- **Where agents' reports go**: returned as messages and recorded in the rubric (the build loop's rule; prior art above), not saved as `docs/reviews/` files under shared names other loops also write.
- **Scope of the final pass**: given by the brief (AC3): the units' code as it stands together with this loop's fixes.

## Plan

Approach: the review comes first, since the loop's fixes are whatever its passes find. Each pass is a `/code-review` run by this session as orchestrator, with a frozen shared-context file (the diffs, the enclosing text, the claims that most need checking) that every agent of the pass reads by path. Findings are fixed in the units' own files, or routed in "For the dev cycle".

Steps:

1. Commit this doc (this commit).
2. Iteration 1: `/code-review --loop-pass`, scope the two merge diffs read against the tree at fdf0f7a4. Write the rubric (`docs/reviews/code-review-rubric-2026-11-26-fix-egress-android-review-fix-loop.md`).
3. Fix or route every red and amber row; a new test case first for any fix a test can cover; affected suites; the lite fix-drift check over the fix commits.
4. Iteration 2: `/code-review --loop-pass --range <rubric stamp>..HEAD` over the fixes (skipped if pass 1 was clean; then the final pass is iteration 2).
5. Iteration 3: the final confirming pass (no `--loop-pass`, three fact-check runs, the full panel the gate selects) over the units' code as it stands with the fixes. Fix or route what it finds; if it finds anything, say plainly that the loop ended at the cap.
6. Verification (brief AC8), the brief's status line, the marker.

Implementation order: `1 → 2 → 3 → 4 → 5 → 6`.

Size estimate: fixes of a few comment and guide lines; the rubric about 120 lines; this doc about 250. No file nears 500 lines by this work (`guides/cc-isolated-usage.md` is already over 1,000 and is not grown beyond a line or two).

Estimated context cost: the agents' cost is the token estimate above; this session about 400k across research, three syntheses and the record.

Actual context cost (post-implementation): __

### If a fix touches `android.txt`

- Comment-only: the commit carries `Live-verified: no` and its reason (brief AC5) although the gate would pass it without, and the pre-mortem below is filled in before the edit.
- A host line: not planned. It needs a red row and a probe result that supports it; without the result it is routed, with the one host probe named as a single paste in "For the dev cycle" (brief AC6), and a widening states its residual risk (constraint S1: a relaxation that states its residual risk is a valid design).

### Pre-mortem for the `android.txt` comment edit (plan change after pass 1, written before the edit)

Pass 1's ambers A1 to A4 and greens C1 to C4 are all in the profile's comment blocks, so step 3 edits an enforcement file, comment lines only. `CLAUDE.md` asks a plan that changes one for a pre-mortem that lists the bypass families.

Assume the edit merged and went wrong. Three stories:

1. A reflowed comment line lost its `#`. `compose_domains` keeps every line that is not a comment or blank, so the stray text became an allowlist entry; `parse_entry` refused it at container start and every `android` session failed to launch until the next release, or, had the stray line been shaped like a host name, the profile quietly allowed one more host.
2. The reworded block again said more than its record: the "refused" result was read as "this name cannot front", a maintainer skipped the cross-tenant probe, and a session steered by outside text used the name to reach another tenant of the same front end.
3. The edit changed the payload hash a second time before the first re-bless; the owner, shown two comment-only diffs in one bless, approved without reading, and a later real host change rode through on the same habit.

Bypass families within the project's threat model (constraint S1 in `docs/constraints.md`: gates defend against honest slips by a same-uid loop, concurrency between sessions and outside parties' text, not a deliberately hostile loop):

| Family | Covered? | By what |
|---|---|---|
| A comment line read as an entry (a lost `#`, a wrapped line starting with a host-shaped word) | covered | the new case "the android profile adds exactly its seven names to base, and no comment text" (fails on a mutant of line 57); `--print-domains` for base and android compared byte for byte with fdf0f7a4's before the commit; the changed-non-comment-line grep prints nothing |
| A host line changed along with the comments (an editing slip in the same hunk) | covered | the same three checks; `hooks/live-verify-gate.sh` would also demand a trailer for a non-comment change |
| The record overstates its evidence (story 2) | covered as far as wording can: each corrected fact is quoted from its source with a line number in the findings table; the limit of the 403 result is stated in the comment; the probe that would settle it is named in "For the dev cycle" | not mechanically checkable; the next two review passes read the new wording |
| Outside parties' text reaching the profile (a probed host's response body copied into the file) | covered | only status codes and the host names from the owner's own probe command are copied, never a response body; they sit on `#` lines |
| A second session or loop editing `android.txt` at the same time | covered | no other open brief names the file (`rg -l 'egress/android' docs/working/briefs/*.md` lists only this brief); git refuses a conflicting merge and the orchestrator's `--check` reports it |
| Re-bless fatigue (story 3) | covered by the existing mechanism | the install shows the payload diff once per release; this edit and the unit's own land in the same next release, so it is one re-bless, not a new host step (constraint S10) |
| The gate's logic sourced from what the loop can write (constraint H1) | not applicable to this edit | the edit adds no gate and no hook; the commit carries `Live-verified: no` with its reason although the gate's comment-only rule would pass it without |
| A hostile loop, branch or commit, or planted git config, hooks or refs | out of scope (S1), listed once | not designed against |

No family is uncovered, so the design does not change: comment lines only, the trailer on the commit, and the composition compared before and after.

### Test specification

No behavioural change is planned, so there is no failing test to write first. `test-strategy` was not run as a skill: a comment-and-guide scope has no untested code path of its own (no gaps surfaced; manual specification follows). If pass 1's critics name a coverage gap in the profile's composition test, it becomes a case here before any fix.

| Test case | Expected behavior | Level | Diagnostic expectation |
|---|---|---|---|
| The existing `--print-domains` cases in `test/cc-isolated-functions.bats` after any edit of `android.txt` | pass; the composed list is byte-identical to fdf0f7a4's | integration | `diff` of the two compositions |
| `test/hooks/live-verify-gate.bats` | pass (the gate's reading of a comment-only edit is unchanged) | integration | bats output |

### Failure modes considered

| Failure mode | Guard |
|---|---|
| A reworded comment line loses its `#` and becomes an allowlist entry (or a parse failure at container start) | `--print-domains` for `android` compared byte for byte with fdf0f7a4's before the commit |
| A fix "corrects" a recorded host result from memory instead of from the owner's pasted output | every corrected fact is quoted from its source file with a line number in this doc's findings table |
| A fix edits a file another running loop owns | the brief's out-of-scope list; `git diff --stat fdf0f7a4..HEAD` checked before the marker |
| A finding outside the two units' diffs is fixed here and grows the unit | routed in "For the dev cycle" unless a pass marks it red in the profile itself |

`/pre-mortem`: not triggered at plan time (no enforcement-file change is planned; under 500 lines; no trust boundary moved). It is triggered, and written into this doc before the edit, if step 3 changes `android.txt`. `/architecture-review`: not triggered (one module of text, no structure).

### Risks

- The final pass may find rows after the cap's last fix slot; then the last fixes have had no pass, and the marker says so.
- Fact-check verdicts on a recorded host result rest on the owner's pasted files; a verdict cannot be better than those records.

### Rollback

`git revert -m 1 <this branch's merge commit>` undoes the loop's fixes, rubric and record; nothing else needs undoing, since the branch changes text only (comments, guide lines, review records). A reverted `android.txt` comment changes the payload hash again, so the next release's `devcontainer-config/install.sh` re-blesses either way.

## Review rounds

The rubric is `docs/reviews/code-review-rubric-2026-11-26-fix-egress-android-review-fix-loop.md`; its iteration paragraphs carry each pass's agents, counts and tokens. What follows is what was done with the findings.

**Iteration 1 of 3** (395,765 agent tokens; estimate 0.40M to 0.50M). `/code-review --loop-pass` over the two merge diffs at a96d25dc: one fact-check agent, the security and api-consistency critics, performance skipped as copy-only. Nothing behavioural: the profile grants what it granted (17 names for base plus android, no comment text), and the guide's two sentences on the `git add` guard hold by execution. 0 red, 7 amber, 8 green, and one wrong claim in a merged commit message (an `Accepted-immutable` override row). All seven ambers are about the unit's record of the probe, not about the probe: the profile said "Fronting: refused." without the limit of a four-Host test, cited the archive entry by words it does not use and called a transcription the "full record", called the 2026-09-23 test "the same test", gave the date the release was recorded as the date of "the fix that added this name" and cited decision 039 for it, and the guide filed the result under a lead-in naming another test.

Fixed in efbaf62c (A1 to A6, C1 to C4, C6, C7), after the pre-mortem above and with the new composition case (c73e609d) in place first:

- `android.txt`, comment lines only. The fronting paragraph says "Refused for the four Hosts tried", states that a 403 is "not for every tenant of the name's front end" as Q-045 says of its own, notes the missing direct comparison, quotes the archive entry's own words and says what the working doc holds. The name's addition is its own sentence (2026-10-20, decision log #76). Herald's result on the resolver pin moved to the `ROTATION.` paragraph with the pin's two dates; herald's one fact about this name (200 to all 79 probes) is recorded beside the name.
- `guides/cc-isolated-usage.md`: the result joins the "Refuses (403) or ignores Host" bullet; the lead-in no longer names one test for every bullet; "A 403 here is a refusal for the Hosts tried".
- `guides/validation-gates.md`: where an inherited `GIT_LITERAL_PATHSPECS=1` comes from, and the sentence "the child's files do not steer them" narrowed (a child-written `.gitignore` decides what the add stages; run by the critic and again here).

Not fixed here, each with an override-log row: A7 and C5 (decision-log row 76, decision 039's state line and the firewall script's RESIDUAL comment: the cycle's and owner's files, or out of the brief's scope) are in "For the dev cycle"; C8 (two test counts in merged commit messages) is declined.

Checks after the fixes: `init-firewall.sh --print-domains` for base plus android byte-identical to the run before the edit (`cmp`); no non-comment line changed; every line of the profile is a comment, a blank or a bare name; `scripts/run-tests.sh` on `test/cc-isolated-functions.bats`, `test/hooks/live-verify-gate.bats`, `test/init-firewall-rules.bats`, `test/guide-index-sync.bats` and `test/cross-reference-integrity.bats`: 362 of 362 ok. Size re-check: 69 code lines against main (limit about 800). Lite fix-drift check over `c4ffb10d..efbaf62c`: no findings (its output, whole: `lite-review [fix-drift]: FINDINGS: NONE (12825 out-tokens)`). No early split: no red, and no Incorrect in the tree.

**Iteration 2 of 3** (407,220 agent tokens; 802,985 for the loop; estimate for this pass 0.25M to 0.45M). `/code-review --loop-pass` over `a96d25dc..a983ea9a` outside `docs/`: one fact-check agent, the security and api-consistency critics. A1 to A6 confirmed fixed. Not clean: 0 red, 4 amber (A8 to A11), 10 green (C9 to C18), again all wording: a citation that pointed one hop short of its number, the older ACCEPTED RISK sentence still saying "refused" with no limit, a guide parenthetical that named one of three things a child's files still shape, and a line-number slip in this loop's own records.

**Re-fire, flagged (divergence detection in `workflows/review-fix-loop.md`): A1's fourth limit came back as C9.** Pass 1's row named four limits of the 2026-11-07 test; efbaf62c stated three. The deeper read: the fourth (only a Host the name's own front end serves tests co-tenant routing) needs a fact no record in the repo holds, namely which front end the name sits on. The addresses in herald's paste (`104.16.72.101`, `104.16.73.101`, shared that day with `plugins.gradle.org` and `services.gradle.org`) are on record; whose range that is is not, and this session's belief that it is one CDN's shared edge is from memory, unverified in a sandbox with no egress. So the fix does not assert it: the profile now says "which of the four Hosts, if any, that front end serves is not on record, so it may say little about co-tenants", and the probe in "For the dev cycle" uses Hosts whose addresses herald's paste shows in neighbouring ranges, with a direct column.

Fixed in 2fdc37e8 (A8 to A11, C9, C10, C12 to C14, C16, C17): the ACCEPTED RISK sentence says which names answered 403 to the five Hosts and points to the fronting paragraph; that paragraph is labelled `DOMAIN FRONTING (host test 2026-11-07, Q-255).` after a separator line, as lean's is; herald's two results carry their limits (the pool did not move in the window; HEAD requests for the root path, no artifact download exercised); the count cites the pasted output. The guide's lead-in exception is "where a result names its own test", and the result is a clause of its bullet with "no direct comparison". `guides/validation-gates.md` names `.gitattributes` and nested repos beside `.gitignore`, says what follows from Gate 1e testing the worktree, and names `git_harden` as the exporter.

Not fixed here, each with an override-log row: C11 (an exact-set case per profile) and C15 (the lib header's line, with the structural half of C10) are in "For the dev cycle"; C18 (two unrecorded outputs behind this branch's own commit messages) is declined, with the lite check's output now quoted above.

Checks after the fixes: the composition for base plus android is byte-identical to the run before any edit (`cmp`); no non-comment line changed; every line of the profile is a comment, a blank or a bare name; `scripts/run-tests.sh` on `test/cc-isolated-functions.bats`, `test/hooks/live-verify-gate.bats`, `test/guide-index-sync.bats` and `test/cross-reference-integrity.bats`: 260 of 260 ok. Size re-check: 84 code lines against the merge base with main (limit about 800). Lite fix-drift check over `2b5bd342..2fdc37e8`: one finding, an unverified claim (the override row for C18 said the lite check's output "is now quoted in the research doc" before the quote was there); checked, true as reported, and fixed by adding the quote above in the next commit. No early split.

Facts added in 2fdc37e8, each read from its source in this session [observed]:

| Fact in the new text | Source |
|---|---|
| In the 2026-09-23 test the two Maven Central names and `services.gradle.org`, `plugins.gradle.org` answered 403 to every one of five Hosts | `docs/working/questions-archive.md:1275` (Q-045's table: "refuses", "403 for every target") and `:1279` ("Five targets were tried") |
| `dl.google.com`'s answers stayed in one /24 in herald's window | `docs/human-author/answers-11-20-26.txt:20-23` (four addresses, all `192.178.142.x`) and `:50` (4 distinct answers) |
| Each probe was a HEAD request for the root path | `docs/working/feedback/herald-probe.sh:25` (`curl -s -o /dev/null -I ... "https://$n/"`) |
| The proxy admitted no other connection to the name in the window | `docs/human-author/answers-11-20-26.txt:30-31` (40 + 39 = 79 admitted) against `:78` (79 probes) |
| Gate 1e runs `bats test/` in the worktree | `scripts/self-improvement.sh:1388-1389` |

Facts the fixes rest on, each read from its source in this session [observed]:

| Fact in the new text | Source |
|---|---|
| Four Hosts, each 403 Forbidden, 2026-11-07, on the host with a `Host:` override and no direct column | `docs/working/history-terminal-entries-2026-11-18.md:7` and `:15`; the owner's untracked `docs/human-author/answers-11-7-26.txt` lines 10 to 14 in the shared checkout (read-only; not citable until committed) |
| "the other half passed on 2026-11-07" | `docs/working/questions-archive.md:8763` |
| "not that it would for every tenant" | `docs/working/questions-archive.md:1279-1280` (inside Q-045, which starts at `:1237`) |
| 2026-09-23: five Hosts, a `direct=` column, `plugins.gradle.org` 403 for each | `docs/human-author/answers-9-23-26.txt:198-200` and `:228-232` |
| The pin and the name in one commit of 2026-10-20 | `git log`: 9ad2de46d "fix(egress): pin the resolver to phase A's answers; android lists plugins-artifacts" |
| Release recorded 2026-10-28, Q-214 | `docs/decisions/039-pin-resolver-to-phase-a.md:4`; `docs/working/questions-archive.md:4574` |
| Row 76 records the name | `docs/decisions/log.md:99` |
| Herald: 0 rejected addresses, 0 `FAIL sni=dl.google.com`, `:app:assembleDebug --refresh-dependencies`, BUILD SUCCESSFUL | `docs/human-author/answers-11-20-26.txt:7`, `:85-86`, `:91`, `:119` |
| 79 probes of the name, all 200 | `docs/human-author/answers-11-20-26.txt:78` (the only code line for the name) |
| The dev-cycle reader exports `GIT_LITERAL_PATHSPECS=1` | `scripts/lib/dev-cycle-read.sh:359` (`git_harden`); `scripts/lib/si-commit.sh:40` |

## Every finding and what was done

(filled in as the loop runs)

## Files read

Last verified: 2026-11-26
devcontainer-config/egress/android.txt
devcontainer-config/egress/*.txt
devcontainer-config/init-firewall.sh
devcontainer-config/cc-isolated.sh
guides/cc-isolated-usage.md
guides/validation-gates.md
hooks/live-verify-gate.sh
test/cc-isolated-functions.bats
test/hooks/live-verify-gate.bats
docs/working/research-2026-11-24-egress-android-probe-results.md
docs/working/research-2026-11-23-validation-gates-literal-pathspecs.md
docs/working/briefs/closed/2026-11-24-egress-android-probe-results.md
docs/working/questions-archive.md
docs/working/history-terminal-entries-2026-11-18.md
docs/decisions/log.md
docs/constraints.md
docs/failure-patterns.md
docs/reviews/override-log.md
docs/reviews/code-review-rubric-2026-11-25-guides-pasted-examples.md
skills/code-review/SKILL.md
skills/code-review/references/rubric.md
workflows/research-plan-implement.md
workflows/pr-prep.md
workflows/review-fix-loop.md
scripts/lib/rubric-check.sh

## For the dev cycle

(filled in at the end)
